import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/core/fakes/fakes.dart';
import 'package:mtg_scanner/core/l10n/delegates.dart';
import 'package:mtg_scanner/features/ai/data/deck_idea_parser.dart';
import 'package:mtg_scanner/features/ai/data/deck_idea_validator.dart';
import 'package:mtg_scanner/features/ai/l10n/generated/ai_l10n.dart';

import 'ai_test_utils.dart';

/// Catalogo "troppo generoso": risolve qualunque nome sconosciuto in Sol Ring
/// (come un fuzzy match aggressivo).
class _GreedyCatalog extends FakeCatalogRepository {
  _GreedyCatalog() : super(prints: [...DemoData.prints, ...testBasics]);

  @override
  Future<Map<String, CardPrint>> resolveNames(Iterable<String> names) async {
    final exact = await super.resolveNames(names);
    return {for (final n in names) n: exact[n] ?? DemoData.solRing};
  }
}

void main() {
  final l10n = lookupAiL10n(kAppLocale);

  DeckIdeaValidator validator({FakeCatalogRepository? catalog}) {
    final c = catalog ?? testCatalog();
    return DeckIdeaValidator(
      catalog: c,
      completion: testCompletion(catalog: c),
      l10n: l10n,
    );
  }

  Money cardmarketCost(Map<String, int> missing) => Money(
    missing.entries.fold(
      0,
      (s, e) => s + printNamed(e.key).priceEur!.cents * e.value,
    ),
  );

  group('nomi', () {
    test('pulizia dei suffissi delle liste', () {
      expect(
        cleanAiCardName('  4x Lightning Bolt (M10) 146 *F* '),
        'Lightning Bolt',
      );
      expect(cleanAiCardName('Sol Ring (C21)'), 'Sol Ring');
      expect(
        cleanAiCardName("Atraxa, Praetors' Voice"),
        "Atraxa, Praetors' Voice",
      );
    });

    test('refusi accettati, nomi diversi no', () {
      expect(isNearMissName('Smothering Tythe', 'Smothering Tithe'), isTrue);
      expect(isNearMissName('Urzas Saga', "Urza's Saga"), isTrue);
      expect(
        isNearMissName(
          'Delver of Secrets',
          'Delver of Secrets // Insectile Aberration',
        ),
        isTrue,
      );
      expect(isNearMissName('Sol Rng', 'Sol Ring'), isTrue); // 1 refuso
      expect(isNearMissName('Shok', 'Shock'), isFalse); // corto: esatto
      expect(isNearMissName("Dragon's Fury Engine", 'Sol Ring'), isFalse);
      expect(isNearMissName('Goblin Imaginario 1', 'Goblin Guide'), isFalse);
    });

    test('isBasicLand', () {
      expect(isBasicLand('Island'), isTrue);
      expect(isBasicLand('Snow-Covered Forest'), isTrue);
      expect(isBasicLand('Arid Mesa', typeLine: 'Land'), isFalse);
      expect(isBasicLand('X', typeLine: 'Basic Snow Land — Swamp'), isTrue);
    });
  });

  group('idee Commander dalla fixture', () {
    late List<DeckIdea> ideas;

    setUp(() async {
      final raw = parseDeckIdeasResponse(
        chatContent('chat_commander_structured.json'),
      );
      ideas = await validator().validate(raw, const DeckIdeaRequest());
    });

    test('restano solo le idee valide: comandante inventato e liste di '
        'nomi inventati scartati', () {
      expect(ideas.map((i) => i.title), ["Atraxa, Praetors' Voice"]);
    });

    test('lista validata: refusi corretti, inventate e fuori identità '
        'tolte, singleton, comandante una volta, 100 carte', () {
      final idea = ideas.single;
      expect(idea.commanderName, "Atraxa, Praetors' Voice");
      expect(idea.format, DeckFormat.commander);
      expect(idea.colors, [
        MtgColor.white,
        MtgColor.blue,
        MtgColor.black,
        MtgColor.green,
      ]);
      expect(idea.theme, 'Proliferare e controllo');
      final byName = {for (final e in idea.cards) e.cardName: e};
      expect(byName["Atraxa, Praetors' Voice"]!.section, DeckSection.commander);
      expect(
        idea.cards.where((e) => e.cardName == "Atraxa, Praetors' Voice"),
        hasLength(1),
      );
      expect(byName.keys, contains('Smothering Tithe'));
      expect(byName.keys, isNot(contains('Smothering Tythe')));
      expect(byName.keys, isNot(contains("Dragon's Fury Engine")));
      expect(byName.keys, isNot(contains('Lightning Bolt')));
      expect(byName['Sol Ring']!.quantity, 1);
      expect(byName['Island']!.quantity, 30);
      expect(byName['Swamp']!.quantity, 14); // eccesso tagliato dal fondo
      expect(idea.cards.fold(0, (s, e) => s + e.quantity), 100);
      expect(
        byName['Rhystic Study']!.scryfallId,
        DemoData.rhysticStudy.scryfallId,
      );
    });

    test('possesso, annunci e costo calcolati in locale (non dall\'IA)', () {
      final c = ideas.single.completion;
      expect(c.requiredCount, 100);
      // Atraxa 1 + Rhystic 1 + Tithe 1 + Sol Ring 1 + Island 10; la
      // Cyclonic Rift venduta non conta.
      expect(c.ownedCount, 14);
      expect(c.ownedButListed, 2); // Rhystic e Tithe sono in vendita
      expect(c.missingCount, 86);
      expect(
        c.costByMarketplace[Marketplace.cardmarket],
        cardmarketCost({
          'Cyclonic Rift': 1,
          'Toxic Deluge': 1,
          'Beast Within': 1,
          'Deepglow Skate': 1,
          'Evolution Sage': 1,
          'Counterspell': 1,
          'Arcane Signet': 1,
          'Island': 20,
          'Forest': 30,
          'Plains': 15,
          'Swamp': 14,
        }),
      );
      expect(c.cheapestMarketplace, Marketplace.cardmarket);
      expect(
        ideas.single.note,
        'Hai già 14 carte. 2 sono negli annunci: conviene tenerle.',
      );
    });

    test('filtro budget applicato al costo calcolato', () async {
      final raw = parseDeckIdeasResponse(
        chatContent('chat_commander_structured.json'),
      );
      final cost = ideas.single.completion.cheapestCost!;
      final within = await validator().validate(
        raw,
        DeckIdeaRequest(maxCostToComplete: cost),
      );
      expect(within, hasLength(1));
      final over = await validator().validate(
        raw,
        DeckIdeaRequest(maxCostToComplete: cost - const Money(1)),
      );
      expect(over, isEmpty);
    });
  });

  test('Modern da blocco ```json: 4 copie al massimo, 60 carte, senza '
      'comandante, colori dalle carte', () async {
    final raw = parseDeckIdeasResponse(chatContent('chat_modern_fenced.json'));
    final ideas = await validator().validate(
      raw,
      const DeckIdeaRequest(format: DeckFormat.modern),
    );
    final idea = ideas.single;
    expect(idea.title, 'Burn');
    expect(idea.commanderName, isNull);
    expect(idea.colors, [MtgColor.red]);
    final q = {for (final e in idea.cards) e.cardName: e.quantity};
    expect(q, {
      'Lightning Bolt': 4,
      'Goblin Guide': 4,
      'Monastery Swiftspear': 4,
      'Lava Spike': 4,
      'Shock': 4,
      'Mountain': 40,
    });
    expect(idea.completion.requiredCount, 60);
    // Nessuna copia in vendita: la nota usa il suggerimento dell'IA.
    expect(idea.note, startsWith('Hai già '));
    expect(idea.note, endsWith('Aggiungi altri Lava Spike.'));
  });

  test('un match fuzzy troppo largo del catalogo non fa passare nomi '
      'inventati', () async {
    final raw = [
      RawDeckIdea(
        title: 'Burn',
        commander: null,
        theme: 'x',
        tip: null,
        cards: [
          const RawCard('Mountain', 40),
          const RawCard('Shock', 4),
          for (var i = 0; i < 16; i++) RawCard('Carta Inventata $i', 1),
        ],
      ),
    ];
    final ideas = await validator(catalog: _GreedyCatalog())
        .validate(raw, const DeckIdeaRequest(format: DeckFormat.modern));
    final q = {for (final e in ideas.single.cards) e.cardName: e.quantity};
    expect(q.keys, isNot(contains('Sol Ring')));
    expect(q['Mountain'], 56); // completata con terre base
    expect(q['Shock'], 4);
  });

  test('carte bandite o non legali nel formato scartate', () async {
    final banned = printNamed('Shock')
        .copyWith(legalities: const {'modern': 'banned'});
    final catalog = FakeCatalogRepository(
      prints: [
        ...DemoData.prints.where((p) => p.oracleName != 'Shock'),
        banned,
        ...testBasics,
      ],
    );
    final ideas = await validator(catalog: catalog).validate([
      const RawDeckIdea(
        title: 'Burn',
        commander: null,
        theme: 'x',
        tip: null,
        cards: [RawCard('Shock', 4), RawCard('Mountain', 56)],
      ),
    ], const DeckIdeaRequest(format: DeckFormat.modern));
    expect(ideas.single.cards.map((e) => e.cardName), ['Mountain']);
  });

  test('ordinamento per carte possedute e limite count', () async {
    RawDeckIdea burn(String title, int bolts) => RawDeckIdea(
      title: title,
      commander: null,
      theme: 't',
      tip: null,
      cards: [
        RawCard('Lightning Bolt', bolts),
        RawCard('Mountain', 60 - bolts),
      ],
    );
    final inventory = FakeInventoryRepository(
      items: [item(DemoData.lightningBoltIt, quantity: 4)],
      locations: const [],
    );
    final v = DeckIdeaValidator(
      catalog: testCatalog(),
      completion: testCompletion(inventory: inventory),
      l10n: l10n,
    );
    final ideas = await v.validate([
      burn('A', 1),
      burn('B', 4),
      burn('C', 2),
    ], const DeckIdeaRequest(format: DeckFormat.modern, count: 2));
    expect(ideas.map((i) => i.title), ['B', 'C']);
  });

  test('nota ricalcolata con l\'inventario aggiornato', () {
    const old = DeckCompletion(requiredCount: 100, ownedCount: 10);
    final idea = DeckIdea(
      id: '1',
      title: 't',
      theme: 't',
      note: composeIdeaNote(l10n, old, tip: 'Prova Sol Ring'),
      completion: old,
    );
    expect(idea.note, 'Hai già 10 carte. Prova Sol Ring.');
    final listed = withFreshCompletion(
      l10n,
      idea,
      const DeckCompletion(
        requiredCount: 100,
        ownedCount: 12,
        ownedButListed: 1,
      ),
    );
    expect(
      listed.note,
      'Hai già 12 carte. 1 è negli annunci: conviene tenerla.',
    );
    final plain = withFreshCompletion(
      l10n,
      idea,
      const DeckCompletion(requiredCount: 100, ownedCount: 1),
    );
    expect(plain.note, 'Hai già 1 carta. Prova Sol Ring.');
    final custom = withFreshCompletion(
      l10n,
      idea.copyWith(note: 'Nota libera'),
      const DeckCompletion(requiredCount: 100, ownedCount: 1),
    );
    expect(custom.note, 'Nota libera');
    expect(custom.completion.ownedCount, 1);
  });
}
