import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_scanner/core/contracts/contracts.dart';
import 'package:mtg_scanner/core/db/app_database.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/core/fakes/fakes.dart';
import 'package:mtg_scanner/core/l10n/delegates.dart';
import 'package:mtg_scanner/features/ai/data/ai_exception.dart';
import 'package:mtg_scanner/features/ai/data/deck_idea_store.dart';
import 'package:mtg_scanner/features/ai/data/deck_idea_validator.dart';
import 'package:mtg_scanner/features/ai/data/openrouter_client.dart';
import 'package:mtg_scanner/features/ai/data/openrouter_connection_service.dart';
import 'package:mtg_scanner/features/ai/data/openrouter_deck_advisor.dart';
import 'package:mtg_scanner/features/ai/l10n/generated/ai_l10n.dart';

import '../../helpers/test_app.dart';
import 'ai_test_utils.dart';

void main() {
  late AppDatabase db;
  late FakeSecureStore secure;
  late FakeSettingsStore settings;

  setUp(() {
    db = createTestDatabase();
    addTearDown(db.close);
    secure = FakeSecureStore({SecureKeys.openRouterKey: 'sk-or-v1-test'});
    settings = FakeSettingsStore();
  });

  OpenRouterDeckAdvisor advisor(ScriptedAdapter http) {
    final client = OpenRouterClient(dio: scriptedDio(http));
    final catalog = testCatalog();
    final inventory = testInventory();
    return OpenRouterDeckAdvisor(
      connection: OpenRouterConnectionService(
        secureStore: secure,
        settings: settings,
        client: client,
        clock: () => DateTime(2026, 11, 29),
      ),
      client: client,
      inventory: inventory,
      validator: DeckIdeaValidator(
        catalog: catalog,
        completion: testCompletion(inventory: inventory, catalog: catalog),
        l10n: lookupAiL10n(kAppLocale),
      ),
      store: DeckIdeaStore(db),
      clock: () => DemoData.now,
    );
  }

  Matcher throwsAi(AiErrorKind kind) =>
      throwsA(isA<AiException>().having((e) => e.kind, 'kind', kind));

  test('flusso completo: modelli, chat con json_schema, validazione, '
      'cache', () async {
    final http = ScriptedAdapter([
      (200, fixtureJson('models.json')),
      (200, fixtureJson('chat_commander_structured.json')),
    ]);
    final ideas = await advisor(http).suggestIdeas(const DeckIdeaRequest());

    expect(ideas, hasLength(1));
    expect(ideas.single.id, isNotEmpty);
    expect(ideas.single.completion.ownedCount, 14);

    final chat = http.requests.last;
    expect(chat.path, '/chat/completions');
    expect(chat.headers['Authorization'], 'Bearer sk-or-v1-test');
    final body = requestBody(chat);
    expect(body['model'], 'anthropic/claude-haiku-5.5');
    expect((body['response_format'] as Map)['type'], 'json_schema');
    expect(body['provider'], {'require_parameters': true});
    expect(body['max_tokens'], 12000);
    // Inviati solo nomi e quantità (inventario di prova).
    final user = ((body['messages'] as List).last as Map)['content'] as String;
    expect(user, contains('10 Island'));
    expect(user, isNot(contains('Cyclonic Rift'))); // venduta

    final cached = await DeckIdeaStore(db).latestFor(const DeckIdeaRequest());
    expect(cached!.ideas.single.id, ideas.single.id);
    expect(cached.modelId, 'anthropic/claude-haiku-5.5');
    expect(await DeckIdeaStore(db).byId(ideas.single.id), ideas.single);
  });

  test('modello senza structured outputs: niente response_format', () async {
    settings = FakeSettingsStore({
      SettingsKeys.aiModelId: 'meta-llama/llama-3.1-70b-instruct',
    });
    final http = ScriptedAdapter([
      (200, fixtureJson('models.json')),
      (200, fixtureJson('chat_modern_fenced.json')),
    ]);
    final ideas = await advisor(http)
        .suggestIdeas(const DeckIdeaRequest(format: DeckFormat.modern));
    expect(ideas.single.title, 'Burn');
    final body = requestBody(http.requests.last);
    expect(body['model'], 'meta-llama/llama-3.1-70b-instruct');
    expect(body.containsKey('response_format'), isFalse);
    expect(body.containsKey('provider'), isFalse);
    // max_tokens limitato a quello del provider (8192 per questo modello).
    expect(body['max_tokens'], 8192);
  });

  test('response_format rifiutato (400) → nuovo tentativo senza', () async {
    final http = ScriptedAdapter([
      (200, fixtureJson('models.json')),
      (400, fixtureJson('error_400_response_format.json')),
      (200, fixtureJson('chat_commander_structured.json')),
    ]);
    final ideas = await advisor(http).suggestIdeas(const DeckIdeaRequest());
    expect(ideas, hasLength(1));
    expect(
      requestBody(http.requests[1]).containsKey('response_format'),
      isTrue,
    );
    expect(
      requestBody(http.requests[2]).containsKey('response_format'),
      isFalse,
    );
  });

  test('401: chiave revocata → cancellata e errore unauthorized', () async {
    final http = ScriptedAdapter([
      (200, fixtureJson('models.json')),
      (401, fixtureJson('error_401.json')),
    ]);
    final a = advisor(http);
    await expectLater(
      a.suggestIdeas(const DeckIdeaRequest()),
      throwsAi(AiErrorKind.unauthorized),
    );
    expect(await secure.read(SecureKeys.openRouterKey), isNull);
    expect((await a.connection.status()).connected, isFalse);
  });

  test('402 e 429 non toccano la chiave', () async {
    for (final (file, kind) in [
      ('error_402.json', AiErrorKind.noCredit),
      ('error_429.json', AiErrorKind.rateLimited),
    ]) {
      final http = ScriptedAdapter([
        (200, fixtureJson('models.json')),
        (int.parse(file.substring(6, 9)), fixtureJson(file)),
      ]);
      await expectLater(
        advisor(http).suggestIdeas(const DeckIdeaRequest()),
        throwsAi(kind),
      );
      expect(await secure.read(SecureKeys.openRouterKey), isNotNull);
    }
  });

  test(
    'risposta troncata → invalidResponse; nessuna idea valida → []',
    () async {
      var http = ScriptedAdapter([
        (200, fixtureJson('models.json')),
        (200, fixtureJson('chat_truncated.json')),
      ]);
      await expectLater(
        advisor(http).suggestIdeas(const DeckIdeaRequest()),
        throwsAi(AiErrorKind.invalidResponse),
      );
      // Solo nomi inventati: nessuna idea valida.
      http = ScriptedAdapter([
        (200, fixtureJson('models.json')),
        (
          200,
          {
            'choices': [
              {
                'finish_reason': 'stop',
                'message': {
                  'content':
                      '{"ideas":[{"title":"X","commander":"Comandante Finto",'
                      '"theme":"t","tip":"","cards":[{"name":"Carta Finta",'
                      '"quantity":99}]}]}',
                },
              },
            ],
          },
        ),
      ]);
      expect(
        await advisor(http).suggestIdeas(const DeckIdeaRequest()),
        isEmpty,
      );
      expect(
        await DeckIdeaStore(db).latestFor(const DeckIdeaRequest()),
        isNull,
      );
    },
  );

  test('senza chiave: notConnected, nessuna richiesta', () async {
    secure = FakeSecureStore();
    final http = ScriptedAdapter([]);
    await expectLater(
      advisor(http).suggestIdeas(const DeckIdeaRequest()),
      throwsAi(AiErrorKind.notConnected),
    );
    expect(http.requests, isEmpty);
  });
}
