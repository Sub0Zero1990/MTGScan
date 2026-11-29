import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mtg_scanner/core/contracts/contracts.dart';
import 'package:mtg_scanner/core/di/providers.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/core/fakes/fakes.dart';
import 'package:mtg_scanner/features/ai/application/deck_ideas_controller.dart';
import 'package:mtg_scanner/features/ai/data/deck_idea_store.dart';

import '../../helpers/test_app.dart';
import 'ai_test_utils.dart';

class _MockAdvisor extends Mock implements AiDeckAdvisor {}

DeckIdea _idea(String title, {List<DeckEntryDraft> cards = const []}) =>
    DeckIdea(
      id: '',
      title: title,
      theme: 'tema',
      note: 'Hai già 1 carta. Consiglio.',
      cards: cards,
      completion: const DeckCompletion(requiredCount: 60, ownedCount: 1),
    );

void main() {
  setUpAll(() => registerFallbackValue(const DeckIdeaRequest()));

  group('DeckIdeaStore', () {
    test('salva, rilegge l\'ultima risposta per richiesta, per id', () async {
      final db = createTestDatabase();
      addTearDown(db.close);
      final store = DeckIdeaStore(db);
      const req = DeckIdeaRequest(prompt: '  draghi   rossi ');
      final first = await store.save(
        req,
        [_idea('A'), _idea('B')],
        modelId: 'm',
        createdAt: DateTime.utc(2026, 11, 1),
      );
      expect(first.map((i) => i.id), ['1', '2']);
      await store.save(
        req,
        [_idea('C')],
        modelId: 'm2',
        createdAt: DateTime.utc(2026, 11, 2),
      );
      await store.save(
        const DeckIdeaRequest(),
        [_idea('D')],
        modelId: 'm',
        createdAt: DateTime.utc(2026, 11, 3),
      );

      // Stessa domanda con spazi diversi = stessa richiesta.
      final latest = await store.latestFor(
        const DeckIdeaRequest(prompt: 'draghi rossi'),
      );
      expect(latest!.ideas.map((i) => i.title), ['C']);
      expect(latest.modelId, 'm2');
      expect(
        latest.createdAt.isAtSameMomentAs(DateTime.utc(2026, 11, 2)),
        isTrue,
      );
      expect(
        await store.latestFor(
          const DeckIdeaRequest(),
          now: DateTime.utc(2026, 11, 20),
          maxAge: const Duration(days: 7),
        ),
        isNull,
      );
      expect((await store.byId('2'))!.title, 'B');
      expect(await store.byId('99'), isNull);
      expect(await store.byId('demo-idea'), isNull);
    });

    test('tiene al massimo maxRows righe', () async {
      final db = createTestDatabase();
      addTearDown(db.close);
      final store = DeckIdeaStore(db, maxRows: 3);
      for (var i = 0; i < 5; i++) {
        await store.save(
          const DeckIdeaRequest(),
          [_idea('I$i')],
          modelId: null,
          createdAt: DateTime.utc(2026, 11, 1 + i),
        );
      }
      expect(await store.byId('2'), isNull);
      expect((await store.byId('3'))!.title, 'I2');
      expect((await store.byId('5'))!.title, 'I4');
    });
  });

  group('DeckIdeasController', () {
    late _MockAdvisor advisor;

    setUp(() {
      advisor = _MockAdvisor();
      when(() => advisor.suggestIdeas(any()))
          .thenAnswer((_) async => [_idea('Nuova').copyWith(id: 'x1')]);
    });

    test(
      'senza cache chiede all\'IA e registra le idee per il dettaglio',
      () async {
        final c = createTestContainer(
          overrides: [aiDeckAdvisorProvider.overrideWithValue(advisor)],
        );
        final sub = c.listen(deckIdeasControllerProvider, (_, _) {});
        addTearDown(sub.close);
        await c.read(deckIdeasControllerProvider.notifier).start();
        expect(
          c.read(deckIdeasControllerProvider).ideas.value!.single.title,
          'Nuova',
        );
        expect(c.read(deckIdeaRegistryProvider)['x1']!.title, 'Nuova');
        expect((await c.read(deckIdeaProvider('x1').future))!.title, 'Nuova');
      },
    );

    test('cache prima dell\'IA, con completamento ricalcolato; la domanda '
        'libera e "Nuove idee" chiamano sempre l\'IA', () async {
      final c = createTestContainer(
        overrides: [
          aiDeckAdvisorProvider.overrideWithValue(advisor),
          catalogRepositoryProvider.overrideWithValue(testCatalog()),
          inventoryRepositoryProvider.overrideWithValue(testInventory()),
        ],
      );
      final sub = c.listen(deckIdeasControllerProvider, (_, _) {});
      addTearDown(sub.close);
      await c
          .read(deckIdeaStoreProvider)
          .save(
            const DeckIdeaRequest(),
            [
              _idea(
                'In cache',
                cards: const [DeckEntryDraft(cardName: 'Island', quantity: 30)],
              ),
            ],
            modelId: 'm',
            createdAt: DemoData.now,
          );
      final controller = c.read(deckIdeasControllerProvider.notifier);
      await controller.start();
      final cached = c.read(deckIdeasControllerProvider).ideas.value!.single;
      expect(cached.title, 'In cache');
      // Ricalcolato sull'inventario di prova: 10 Island possedute.
      expect(cached.completion.ownedCount, 10);
      expect(cached.completion.requiredCount, 30);
      expect(cached.note, 'Hai già 10 carte. Consiglio.');
      verifyNever(() => advisor.suggestIdeas(any()));

      await controller.ask('draghi sotto i 20 €');
      final asked =
          verify(() => advisor.suggestIdeas(captureAny())).captured.single
              as DeckIdeaRequest;
      expect(asked.prompt, 'draghi sotto i 20 €');
      expect(
        c.read(deckIdeasControllerProvider).question,
        'draghi sotto i 20 €',
      );

      await controller.clearQuestion();
      expect(c.read(deckIdeasControllerProvider).question, isNull);
      expect(
        c.read(deckIdeasControllerProvider).ideas.value!.single.title,
        'In cache',
      );

      await controller.refresh();
      verify(() => advisor.suggestIdeas(any())).called(1);
    });

    test(
      'filtri: formato e budget nella richiesta; errori come AsyncError',
      () async {
        when(() => advisor.suggestIdeas(any())).thenThrow(StateError('boom'));
        final c = createTestContainer(
          overrides: [aiDeckAdvisorProvider.overrideWithValue(advisor)],
        );
        final sub = c.listen(deckIdeasControllerProvider, (_, _) {});
        addTearDown(sub.close);
        final controller = c.read(deckIdeasControllerProvider.notifier);
        await controller.setFormat(DeckFormat.modern);
        await controller.toggleBudget();
        final state = c.read(deckIdeasControllerProvider);
        expect(state.ideas, isA<AsyncError<List<DeckIdea>>>());
        expect(state.request.format, DeckFormat.modern);
        expect(state.request.maxCostToComplete, kAiBudgetFilter);
        final last =
            verify(() => advisor.suggestIdeas(captureAny())).captured.last
                as DeckIdeaRequest;
        expect(last.maxCostToComplete, const Money(3000));
      },
    );
  });
}
