import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_scanner/core/contracts/contracts.dart';
import 'package:mtg_scanner/core/db/app_database.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/core/fakes/fakes.dart';
import 'package:mtg_scanner/core/l10n/delegates.dart';
import 'package:mtg_scanner/features/ai/data/ai_exception.dart';
import 'package:mtg_scanner/features/ai/data/deck_idea_parser.dart';
import 'package:mtg_scanner/features/ai/data/deck_idea_store.dart';
import 'package:mtg_scanner/features/ai/data/deck_idea_validator.dart';
import 'package:mtg_scanner/features/ai/data/openrouter_client.dart';
import 'package:mtg_scanner/features/ai/data/openrouter_connection_service.dart';
import 'package:mtg_scanner/features/ai/data/openrouter_deck_advisor.dart';
import 'package:mtg_scanner/features/ai/data/openrouter_oauth.dart';
import 'package:mtg_scanner/features/ai/l10n/generated/ai_l10n.dart';

import '../../helpers/test_app.dart';
import 'ai_test_utils.dart';

/// Il primo `resolveNames` non trova nulla (catalogo offline / cache vuota),
/// `suggestNames` restituisce prima un nome vicino ma diverso.
class _OfflineFirstCatalog extends FakeCatalogRepository {
  _OfflineFirstCatalog(List<CardPrint> prints, this._suggestions)
    : super(prints: prints);

  final Map<String, List<String>> _suggestions;
  int _resolveCalls = 0;

  @override
  Future<Map<String, CardPrint>> resolveNames(Iterable<String> names) async {
    if (_resolveCalls++ == 0) return const {};
    return super.resolveNames(names);
  }

  @override
  Future<List<String>> suggestNames(String query, {int limit = 10}) async =>
      _suggestions[query] ?? await super.suggestNames(query, limit: limit);
}

CardPrint _card(String name, {String type = 'Sorcery', String colors = 'U'}) =>
    CardPrint(
      scryfallId: 'test-${name.toLowerCase().replaceAll(' ', '-')}',
      oracleName: name,
      setCode: 'tst',
      setName: 'Test',
      collectorNumber: '1',
      rarity: Rarity.common,
      colorIdentity: MtgColor.parseSymbols(colors),
      typeLine: type,
      priceEur: const Money(10),
      legalities: const {'commander': 'legal', 'modern': 'legal'},
    );

void main() {
  final l10n = lookupAiL10n(kAppLocale);

  DeckIdeaValidator validator(FakeCatalogRepository catalog) =>
      DeckIdeaValidator(
        catalog: catalog,
        completion: testCompletion(catalog: catalog),
        l10n: l10n,
      );

  group('client: mappa degli errori di OpenRouter', () {
    test('403 in chat (moderazione / guardrail) non è "chiave revocata"', () {
      expect(aiExceptionForStatus(403, 'flagged').kind, AiErrorKind.forbidden);
      // Nello scambio OAuth 403 resta "codice non valido".
      expect(
        aiExceptionForStatus(403, 'x', authExchange: true).kind,
        AiErrorKind.authFailed,
      );
    });

    test('503 (nessun provider adatto) → modello non disponibile', () {
      expect(
        aiExceptionForStatus(503, 'no provider').kind,
        AiErrorKind.modelUnavailable,
      );
      expect(aiExceptionForStatus(502, 'down').kind, AiErrorKind.server);
    });
  });

  group('advisor', () {
    late AppDatabase db;
    late FakeSecureStore secure;

    setUp(() {
      db = createTestDatabase();
      addTearDown(db.close);
      secure = FakeSecureStore({SecureKeys.openRouterKey: 'sk-or-v1-test'});
    });

    OpenRouterDeckAdvisor advisor(ScriptedAdapter http) {
      final client = OpenRouterClient(dio: scriptedDio(http));
      final catalog = testCatalog();
      final inventory = testInventory();
      return OpenRouterDeckAdvisor(
        connection: OpenRouterConnectionService(
          secureStore: secure,
          settings: FakeSettingsStore(),
          client: client,
          clock: () => DateTime(2026, 11, 29),
        ),
        client: client,
        inventory: inventory,
        validator: DeckIdeaValidator(
          catalog: catalog,
          completion: testCompletion(inventory: inventory, catalog: catalog),
          l10n: l10n,
        ),
        store: DeckIdeaStore(db),
        clock: () => DemoData.now,
      );
    }

    test('403 (moderazione) non cancella la chiave', () async {
      final http = ScriptedAdapter([
        (200, fixtureJson('models.json')),
        (
          403,
          {
            'error': {
              'code': 403,
              'message':
                  'Your chosen model requires moderation and your '
                  'input was flagged',
            },
          },
        ),
      ]);
      await expectLater(
        advisor(http).suggestIdeas(const DeckIdeaRequest()),
        throwsA(
          isA<AiException>().having(
            (e) => e.kind,
            'kind',
            AiErrorKind.forbidden,
          ),
        ),
      );
      expect(await secure.read(SecureKeys.openRouterKey), 'sk-or-v1-test');
    });

    test('503 con response_format (require_parameters) → nuovo tentativo '
        'senza', () async {
      final http = ScriptedAdapter([
        (200, fixtureJson('models.json')),
        (
          503,
          {
            'error': {
              'code': 503,
              'message':
                  'No available model provider that meets your '
                  'routing requirements',
            },
          },
        ),
        (200, fixtureJson('chat_commander_structured.json')),
      ]);
      final ideas = await advisor(http).suggestIdeas(const DeckIdeaRequest());
      expect(ideas, hasLength(1));
      expect(
        requestBody(http.requests[2]).containsKey('response_format'),
        isFalse,
      );
    });
  });

  group('server loopback', () {
    setUp(() {
      final saved = HttpOverrides.current;
      HttpOverrides.global = null;
      addTearDown(() => HttpOverrides.global = saved);
    });

    test('callback con errore prima che qualcuno attenda il codice: nessun '
        'errore asincrono non gestito', () async {
      final server = await LoopbackCallbackServer.start(expectedState: 'S');
      addTearDown(server.close);
      final http = HttpClient()..findProxy = (_) => 'DIRECT';
      addTearDown(() => http.close(force: true));
      final req = await http.getUrl(
        Uri.parse('http://127.0.0.1:${server.port}/callback?error=x'),
      );
      req.followRedirects = false;
      await (await req.close()).drain<void>();
      await pumpEventQueue();
      // Il connect() lo legge solo dopo la chiusura del browser.
      await expectLater(server.code, throwsA(isA<AiException>()));
    });
  });

  group('validatore', () {
    test('correzione dei nomi: il suggerimento identico vince su un vicino '
        'diverso', () async {
      final ponder = _card('Ponder');
      final wonder = _card('Wonder', type: 'Creature — Incarnation');
      final commander = _card(
        'Talrand, Sky Summoner',
        type: 'Legendary Creature — Merfolk Wizard',
      );
      final catalog = _OfflineFirstCatalog(
        [...DemoData.prints, ...testBasics, ponder, wonder, commander],
        {
          'Ponder': ['Wonder', 'Ponder'],
        },
      );
      final ideas = await validator(catalog).validate([
        const RawDeckIdea(
          title: 'Talrand',
          commander: 'Talrand, Sky Summoner',
          theme: 'Magie',
          tip: null,
          cards: [RawCard('Ponder', 1), RawCard('Island', 98)],
        ),
      ], const DeckIdeaRequest());
      final names = ideas.single.cards.map((e) => e.cardName);
      expect(names, contains('Ponder'));
      expect(names, isNot(contains('Wonder')));
    });

    test('comandante leggendario ma non creatura (planeswalker senza "can '
        'be your commander") → idea scartata', () async {
      RawDeckIdea idea(String commander) => RawDeckIdea(
        title: commander,
        commander: commander,
        theme: 'x',
        tip: null,
        cards: const [RawCard('Sol Ring', 1), RawCard('Swamp', 98)],
      );
      expect(
        await validator(testCatalog()).validate([
          idea('Liliana, Dreadhorde General'),
        ], const DeckIdeaRequest()),
        isEmpty,
      );
      // In Brawl i planeswalker possono essere comandanti.
      expect(
        await validator(testCatalog()).validate([
          idea('Liliana, Dreadhorde General'),
        ], const DeckIdeaRequest(format: DeckFormat.brawl)),
        isNotEmpty,
      );
    });

    test('lista troppo corta: non si riempie un terzo del mazzo di terre '
        'base', () async {
      // 40 carte valide su 60: sotto l'80% l'idea è scartata.
      final short = await validator(testCatalog()).validate([
        const RawDeckIdea(
          title: 'Burn',
          commander: null,
          theme: 'x',
          tip: null,
          cards: [RawCard('Lightning Bolt', 4), RawCard('Mountain', 36)],
        ),
      ], const DeckIdeaRequest(format: DeckFormat.modern));
      expect(short, isEmpty);
      // 50 su 60: completata con 10 terre base.
      final almost = await validator(testCatalog()).validate([
        const RawDeckIdea(
          title: 'Burn',
          commander: null,
          theme: 'x',
          tip: null,
          cards: [RawCard('Lightning Bolt', 4), RawCard('Mountain', 46)],
        ),
      ], const DeckIdeaRequest(format: DeckFormat.modern));
      final q = {for (final e in almost.single.cards) e.cardName: e.quantity};
      expect(q['Mountain'], 56);
    });
  });
}
