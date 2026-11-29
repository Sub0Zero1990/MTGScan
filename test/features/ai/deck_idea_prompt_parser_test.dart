import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/core/fakes/fakes.dart';
import 'package:mtg_scanner/features/ai/data/ai_exception.dart';
import 'package:mtg_scanner/features/ai/data/deck_idea_parser.dart';
import 'package:mtg_scanner/features/ai/data/deck_idea_prompt.dart';

import 'ai_test_utils.dart';

void main() {
  group('riepilogo e prompt: solo nomi e quantità', () {
    test('la collezione demo diventa righe "quantità nome"', () async {
      final summary = await CollectionSummary.fromInventory(
        FakeInventoryRepository(clock: () => DemoData.now),
      );
      expect(summary.lines, isNotEmpty);
      for (final line in summary.lines) {
        expect(line.toString(), matches(RegExp(r'^\d+ \S.*$')));
      }
    });

    test('nessun altro dato lascia il telefono', () async {
      final inventory = FakeInventoryRepository(
        items: [
          item(
            DemoData.lightningBoltIt,
            quantity: 3,
            status: ItemStatus.toSell,
            location: DemoData.binder2,
            page: 14,
            language: CardLanguage.it,
            condition: Condition.lightPlayed,
            askingPrice: const Money(1234),
            foil: true,
          ),
          item(DemoData.rhysticStudy, location: DemoData.blueBox),
          item(DemoData.rhysticStudyJ22, status: ItemStatus.inDeck),
          item(DemoData.cyclonicRift, status: ItemStatus.sold),
        ],
        locations: DemoData.locations,
      );
      final summary = await CollectionSummary.fromInventory(inventory);
      expect(summary.lines, const [
        CollectionLine('Lightning Bolt', 3),
        CollectionLine('Rhystic Study', 2),
      ]);
      final messages = buildDeckIdeaMessages(const DeckIdeaRequest(), summary);
      final all = messages.map((m) => m['content']).join('\n');
      expect(all, contains('3 Lightning Bolt\n2 Rhystic Study'));
      for (final leaked in [
        DemoData.lightningBoltIt.printedName!, // nome stampato IT
        DemoData.lightningBoltIt.setCode,
        DemoData.lightningBoltIt.scryfallId,
        DemoData.rhysticStudy.setName,
        'Binder',
        'Scatola',
        '12,34',
        'Cyclonic Rift', // venduta
        DemoData.userName,
        'LP',
        'foil',
      ]) {
        expect(all, isNot(contains(leaked)), reason: leaked);
      }
      // Le sole righe dopo l'intestazione sono "quantità nome".
      final collection = messages.last['content']!.split('):\n').last;
      expect(collection.split('\n'), ['3 Lightning Bolt', '2 Rhystic Study']);
    });

    test('formato, budget e domanda dell\'utente', () async {
      const summary = CollectionSummary([CollectionLine('Sol Ring', 1)]);
      final messages = buildDeckIdeaMessages(
        const DeckIdeaRequest(
          format: DeckFormat.modern,
          maxCostToComplete: Money(3000),
          prompt: '  draghi sotto i 20 €  ',
          count: 3,
        ),
        summary,
      );
      expect(messages.map((m) => m['role']), ['system', 'user']);
      final system = messages.first['content']!;
      final user = messages.last['content']!;
      expect(system, contains('legal in Modern'));
      expect(system, contains('exactly 60 cards'));
      expect(system, contains('At most 4 copies'));
      expect(system, contains('Italian'));
      expect(user, contains('Suggest 4 different Modern decks')); // +1 budget
      expect(user, contains('30,00 €'));
      expect(user, contains('draghi sotto i 20 €'));
      expect(user, endsWith('1 Sol Ring'));

      final commander = buildDeckIdeaMessages(const DeckIdeaRequest(), summary);
      expect(commander.first['content'], contains('exactly 100 cards'));
      expect(commander.first['content'], contains('Singleton'));
      expect(commander.last['content'], isNot(contains('Budget')));
    });

    test('limite di righe: le più numerose', () async {
      final inventory = FakeInventoryRepository(
        items: [
          item(DemoData.solRing, quantity: 5),
          item(DemoData.shock, quantity: 2),
          item(DemoData.counterspell),
        ],
        locations: const [],
      );
      final s = await CollectionSummary.fromInventory(inventory, maxLines: 2);
      expect(s.truncated, isTrue);
      expect(s.lines.map((l) => l.name), ['Sol Ring', 'Shock']);
      expect(
        buildDeckIdeaMessages(const DeckIdeaRequest(), s).last['content'],
        contains('only the most numerous cards'),
      );
    });

    test('response_format con schema strict', () {
      final schema = kDeckIdeasResponseFormat['json_schema']! as Map;
      expect(kDeckIdeasResponseFormat['type'], 'json_schema');
      expect(schema['strict'], isTrue);
      final idea =
          (((schema['schema'] as Map)['properties'] as Map)['ideas']
                  as Map)['items']
              as Map;
      expect(idea['required'], ['title', 'commander', 'theme', 'tip', 'cards']);
      // Nessun numero di possesso o costo richiesto all'IA.
      expect((idea['properties'] as Map).keys, isNot(contains('cost')));
    });
  });

  group('parsing tollerante della risposta', () {
    test('structured output', () {
      final ideas = parseDeckIdeasResponse(
        chatContent('chat_commander_structured.json'),
      );
      expect(ideas, hasLength(3));
      final atraxa = ideas[1];
      expect(atraxa.commander, "Atraxa, Praetors' Voice");
      expect(atraxa.theme, 'Proliferare e controllo');
      expect(atraxa.cards, contains(const RawCard('Sol Ring', 2)));
    });

    test('blocco ```json con prosa, virgole finali e carte come stringhe', () {
      final ideas = parseDeckIdeasResponse(
        chatContent('chat_modern_fenced.json'),
      );
      expect(ideas, hasLength(1));
      expect(ideas.single.title, 'Burn');
      expect(ideas.single.commander, isNull);
      expect(ideas.single.cards, [
        const RawCard('Lightning Bolt', 4),
        const RawCard('Goblin Guide', 4),
        const RawCard('Monastery Swiftspear (M19) 123', 4),
        const RawCard('Lava Spike', 4),
        const RawCard('Shock', 6),
        const RawCard('Mountain', 40),
      ]);
    });

    test('JSON troncato o assente → invalidResponse', () {
      for (final content in [
        chatContent('chat_truncated.json'),
        'Non posso aiutarti.',
        '',
        '{"foo": 1}',
      ]) {
        expect(
          () => parseDeckIdeasResponse(content),
          throwsA(
            isA<AiException>().having(
              (e) => e.kind,
              'kind',
              AiErrorKind.invalidResponse,
            ),
          ),
          reason: content,
        );
      }
    });

    test('lista al primo livello, chiavi alternative, voci scartate', () {
      final ideas = parseDeckIdeasResponse('''
[
  {"name": "Mono rosso", "decklist": [
    {"card": "Shock", "qty": "3"},
    {"card": "Lava Spike", "count": 0},
    {"quantity": 2},
    7
  ]},
  {"title": "Vuota", "cards": []},
  "rumore"
]''');
      expect(ideas, hasLength(1));
      expect(ideas.single.title, 'Mono rosso');
      expect(ideas.single.cards, [const RawCard('Shock', 3)]);
    });

    test('parentesi dentro le stringhe non confondono l\'estrazione', () {
      final ideas = parseDeckIdeasResponse(
        'Risposta: {"ideas":[{"title":"Tema {strano] \\"x\\"",'
        '"cards":[{"name":"Sol Ring","quantity":1}]}]} fine',
      );
      expect(ideas.single.title, 'Tema {strano] "x"');
    });
  });
}
