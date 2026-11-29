import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mtg_scanner/core/contracts/contracts.dart';
import 'package:mtg_scanner/core/di/providers.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/core/router/routes.dart';
import 'package:mtg_scanner/core/theme/app_theme.dart';
import 'package:mtg_scanner/features/ai/data/ai_exception.dart';
import 'package:mtg_scanner/features/ai/presentation/deck_idea_detail_screen.dart';
import 'package:mtg_scanner/features/ai/presentation/deck_ideas_screen.dart';
import 'package:mtg_scanner/features/ai/presentation/openrouter_connect_screen.dart';
import 'package:mtg_scanner/features/decks/presentation/deck_detail_screen.dart';

import '../../fakes/fakes.dart';

class _MockAdvisor extends Mock implements AiDeckAdvisor {}

class _FailingConnection extends FakeAiConnectionService {
  _FailingConnection(this.error) : super(connected: false);

  final Object error;
  int attempts = 0;

  @override
  Future<void> connect() async {
    attempts++;
    throw error;
  }
}

class _FailingDecks extends FakeDeckRepository {
  _FailingDecks() : super(clock: () => DemoData.now);

  @override
  Future<Deck> createDeck(DeckDraft draft, List<DeckEntryDraft> entries) =>
      Future.error(StateError('db'));
}

void main() {
  setUpAll(() => registerFallbackValue(const DeckIdeaRequest()));

  Future<void> openIdeas(
    WidgetTester tester, {
    List<Override> overrides = const [],
  }) async {
    usePhoneSurface(tester);
    await pumpTestApp(
      tester,
      initialLocation: AppRoutes.aiIdeas,
      overrides: overrides,
    );
  }

  group('Idee di mazzo', () {
    testWidgets('come il mockup: stato, sottotitolo, filtri, card', (
      tester,
    ) async {
      await openIdeas(tester);
      final total = DemoData.inventory
          .where((i) => i.status != ItemStatus.sold)
          .fold(0, (s, i) => s + i.quantity);
      expect(find.text('OpenRouter collegato'), findsOneWidget);
      expect(find.text('Idee di mazzo'), findsOneWidget);
      expect(
        find.text('Mazzi che puoi quasi costruire con le tue $total carte.'),
        findsOneWidget,
      );
      for (final chip in ['Commander', 'Modern', 'Fino a 30 €']) {
        expect(find.text(chip), findsOneWidget);
      }
      expect(find.text('Tatyova, Benthic Druid'), findsOneWidget);
      expect(find.text('Terre e pescate'), findsOneWidget);
      expect(find.text('68 di 100 già tue'), findsOneWidget);
      expect(find.text('Completarlo 24,60 €'), findsOneWidget);
      expect(find.text('Chiedi: draghi sotto i 20 €'), findsOneWidget);

      // "9 sono negli annunci:" evidenziato in giallo.
      final note = tester.widget<RichText>(
        find.byWidgetPredicate(
          (w) =>
              w is RichText &&
              w.text.toPlainText().startsWith('Hai già 68 carte.'),
        ),
      );
      final spans = <TextSpan>[];
      note.text.visitChildren((s) {
        if (s is TextSpan && s.text != null) spans.add(s);
        return true;
      });
      final highlighted = spans.singleWhere(
        (s) => s.style?.color == AppColors.accent,
      );
      expect(highlighted.text, '9 sono negli annunci:');
    });

    testWidgets('filtri: Modern senza idee, budget fino a 30 €', (
      tester,
    ) async {
      await openIdeas(tester);
      await tester.tap(find.text('Fino a 30 €'));
      await tester.pumpAndSettle();
      expect(find.text('Teysa Karlov'), findsNothing); // 31,20 €
      expect(find.text('Zada, Hedron Grinder'), findsOneWidget);

      await tester.tap(find.text('Modern'));
      await tester.pumpAndSettle();
      expect(find.text('Nessuna idea adatta'), findsOneWidget);
    });

    testWidgets('"Chiedi": la domanda va all\'advisor e si può togliere', (
      tester,
    ) async {
      final advisor = _MockAdvisor();
      when(() => advisor.suggestIdeas(any())).thenAnswer((inv) async {
        final r = inv.positionalArguments.single as DeckIdeaRequest;
        return [
          FakeAiDeckAdvisor.demoIdeas[r.prompt == null ? 0 : 2].copyWith(
            id: r.prompt == null ? 'a' : 'b',
          ),
        ];
      });
      await openIdeas(
        tester,
        overrides: [aiDeckAdvisorProvider.overrideWithValue(advisor)],
      );
      expect(find.text('Tatyova, Benthic Druid'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'draghi sotto i 20 €');
      await tester.tap(find.byKey(const Key('ai-ask-send')));
      await tester.pumpAndSettle();
      final request =
          verify(() => advisor.suggestIdeas(captureAny())).captured.last
              as DeckIdeaRequest;
      expect(request.prompt, 'draghi sotto i 20 €');
      expect(request.format, DeckFormat.commander);
      expect(find.text('Idee per: draghi sotto i 20 €'), findsOneWidget);
      expect(find.text('Teysa Karlov'), findsOneWidget);

      await tester.tap(find.byTooltip('Torna alle idee'));
      await tester.pumpAndSettle();
      expect(find.text('Tatyova, Benthic Druid'), findsOneWidget);
    });

    testWidgets('errore dell\'IA in italiano con Riprova', (tester) async {
      final advisor = _MockAdvisor();
      var calls = 0;
      when(() => advisor.suggestIdeas(any())).thenAnswer((_) async {
        if (calls++ == 0) throw const AiException(AiErrorKind.noCredit);
        return FakeAiDeckAdvisor.demoIdeas;
      });
      await openIdeas(
        tester,
        overrides: [aiDeckAdvisorProvider.overrideWithValue(advisor)],
      );
      expect(
        find.text(
          'Il credito OpenRouter è esaurito. Ricaricalo su openrouter.ai e '
          'riprova.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Riprova'));
      await tester.pumpAndSettle();
      expect(find.text('Tatyova, Benthic Druid'), findsOneWidget);
    });

    testWidgets('non collegato: apre Collega OpenRouter; "Non ora" torna '
        'all\'invito a collegarsi', (tester) async {
      final advisor = _MockAdvisor();
      await openIdeas(
        tester,
        overrides: [
          aiConnectionServiceProvider.overrideWith(
            (ref) => FakeAiConnectionService(connected: false),
          ),
          aiDeckAdvisorProvider.overrideWithValue(advisor),
        ],
      );
      expect(find.byType(OpenRouterConnectScreen), findsOneWidget);
      await tester.tap(find.text('Non ora'));
      await tester.pumpAndSettle();
      expect(find.byType(DeckIdeasScreen), findsOneWidget);
      expect(find.text('OpenRouter non collegato'), findsOneWidget);
      expect(find.text('Collega con OpenRouter'), findsOneWidget);
      verifyNever(() => advisor.suggestIdeas(any()));

      // Collegandosi dall'invito si torna alle idee, che si caricano.
      when(() => advisor.suggestIdeas(any()))
          .thenAnswer((_) async => FakeAiDeckAdvisor.demoIdeas);
      await tester.tap(find.text('Collega con OpenRouter'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Collega con OpenRouter'));
      await tester.pumpAndSettle();
      expect(find.byType(DeckIdeasScreen), findsOneWidget);
      expect(find.text('OpenRouter collegato'), findsOneWidget);
      expect(find.text('Tatyova, Benthic Druid'), findsOneWidget);
    });

    testWidgets('tocco su una card: dettaglio e "Salva come mazzo"', (
      tester,
    ) async {
      const cards = [
        DeckEntryDraft(
          cardName: 'Krenko, Mob Boss',
          section: DeckSection.commander,
        ),
        DeckEntryDraft(cardName: 'Lava Spike'),
        DeckEntryDraft(cardName: 'Shock'),
      ];
      final advisor = _MockAdvisor();
      when(() => advisor.suggestIdeas(any())).thenAnswer(
        (_) async => [
          const DeckIdea(
            id: '42',
            title: 'Krenko, Mob Boss',
            commanderName: 'Krenko, Mob Boss',
            colors: [MtgColor.red],
            theme: 'Goblin',
            note: 'Hai già 1 carta. Prova Shock.',
            cards: cards,
            completion: DeckCompletion(requiredCount: 3, ownedCount: 1),
          ),
        ],
      );
      final decks = FakeDeckRepository(clock: () => DemoData.now);
      await openIdeas(
        tester,
        overrides: [
          aiDeckAdvisorProvider.overrideWithValue(advisor),
          deckRepositoryProvider.overrideWithValue(decks),
        ],
      );
      await tester.tap(find.text('Goblin'));
      await tester.pumpAndSettle();
      expect(find.byType(DeckIdeaDetailScreen), findsOneWidget);
      expect(find.text('Lista completa · 3'), findsOneWidget);
      expect(find.text('Comandante'), findsOneWidget);
      expect(find.text('Per completarlo'), findsOneWidget);

      final before = (await decks.getDecks()).length;
      await tester.scrollUntilVisible(find.text('Salva come mazzo'), 100);
      await tester.tap(find.text('Salva come mazzo'));
      await tester.pumpAndSettle();
      final saved = await decks.getDecks();
      expect(saved, hasLength(before + 1));
      final deck = saved.firstWhere((d) => d.source == DeckSource.ai);
      expect(deck.name, 'Krenko, Mob Boss');
      expect(deck.commanderNames, ['Krenko, Mob Boss']);
      expect(
        (await decks.getEntries(deck.id)).map((e) => e.cardName),
        containsAll(['Lava Spike', 'Shock']),
      );
      expect(find.byType(DeckDetailScreen), findsOneWidget);
    });

    testWidgets('"Salva come mazzo" fallito: messaggio, si resta sul '
        'dettaglio', (tester) async {
      final advisor = _MockAdvisor();
      when(() => advisor.suggestIdeas(any())).thenAnswer(
        (_) async => [
          const DeckIdea(
            id: '43',
            title: 'Krenko, Mob Boss',
            commanderName: 'Krenko, Mob Boss',
            theme: 'Goblin',
            cards: [DeckEntryDraft(cardName: 'Shock')],
            completion: DeckCompletion(requiredCount: 1, ownedCount: 1),
          ),
        ],
      );
      await openIdeas(
        tester,
        overrides: [
          aiDeckAdvisorProvider.overrideWithValue(advisor),
          deckRepositoryProvider.overrideWithValue(_FailingDecks()),
        ],
      );
      await tester.tap(find.text('Goblin'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Salva come mazzo'));
      await tester.pumpAndSettle();
      expect(
        find.text('Non sono riuscito a salvare il mazzo. Riprova.'),
        findsOneWidget,
      );
      expect(find.byType(DeckIdeaDetailScreen), findsOneWidget);
    });

    testWidgets('403 (moderazione): messaggio dedicato, resta collegato', (
      tester,
    ) async {
      final advisor = _MockAdvisor();
      when(() => advisor.suggestIdeas(any()))
          .thenThrow(const AiException(AiErrorKind.forbidden));
      await openIdeas(
        tester,
        overrides: [aiDeckAdvisorProvider.overrideWithValue(advisor)],
      );
      expect(find.textContaining('OpenRouter ha bloccato'), findsOneWidget);
      expect(find.text('OpenRouter collegato'), findsOneWidget);
    });

    testWidgets('dettaglio di un\'idea inesistente', (tester) async {
      usePhoneSurface(tester);
      await pumpTestApp(tester, initialLocation: AppRoutes.aiIdea('999'));
      expect(find.text('Questa idea non è più disponibile.'), findsOneWidget);
    });
  });

  group('Collega OpenRouter', () {
    Future<FakeAiConnectionService> openConnect(
      WidgetTester tester, {
      FakeAiConnectionService? service,
    }) async {
      final s = service ?? FakeAiConnectionService(connected: false);
      usePhoneSurface(tester);
      await pumpTestApp(
        tester,
        initialLocation: AppRoutes.aiConnect,
        overrides: [aiConnectionServiceProvider.overrideWithValue(s)],
      );
      return s;
    }

    testWidgets('come il mockup: passi, modello, privacy, pulsanti', (
      tester,
    ) async {
      await openConnect(tester);
      expect(find.text('Collega OpenRouter'), findsOneWidget);
      expect(
        find.textContaining('paghi solo quello che consumi'),
        findsOneWidget,
      );
      expect(find.text('Tocca Collega: si apre OpenRouter.'), findsOneWidget);
      expect(find.text('Accedi e autorizza MTG Scanner.'), findsOneWidget);
      expect(find.text('Torni qui con l\'IA già collegata.'), findsOneWidget);
      for (final n in ['1', '2', '3']) {
        expect(find.text(n), findsOneWidget);
      }
      expect(find.text('Modello'), findsOneWidget);
      expect(find.text('Consigliato'), findsOneWidget);
      expect(
        find.textContaining('Inviamo solo nomi e quantità delle carte.'),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.lock_outline), findsOneWidget);
      expect(find.text('Collega con OpenRouter'), findsOneWidget);
      expect(find.text('Non ora'), findsOneWidget);
    });

    testWidgets('Collega → collegato e si va alle idee', (tester) async {
      final service = await openConnect(tester);
      await tester.tap(find.text('Collega con OpenRouter'));
      await tester.pumpAndSettle();
      expect((await service.status()).connected, isTrue);
      expect(find.byType(DeckIdeasScreen), findsOneWidget);
    });

    testWidgets('errore di collegamento: messaggio; annullato: silenzio', (
      tester,
    ) async {
      final failing = _FailingConnection(
        const AiException(AiErrorKind.network),
      );
      await openConnect(tester, service: failing);
      await tester.tap(find.text('Collega con OpenRouter'));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Non riesco a raggiungere OpenRouter. Controlla la connessione e '
          'riprova.',
        ),
        findsOneWidget,
      );
      expect(find.byType(OpenRouterConnectScreen), findsOneWidget);
    });

    testWidgets('annullato dall\'utente: nessun messaggio', (tester) async {
      final failing = _FailingConnection(
        const AiException(AiErrorKind.cancelled),
      );
      await openConnect(tester, service: failing);
      await tester.tap(find.text('Collega con OpenRouter'));
      await tester.pumpAndSettle();
      expect(failing.attempts, 1);
      expect(find.byType(SnackBar), findsNothing);
      expect(find.byType(OpenRouterConnectScreen), findsOneWidget);
    });

    testWidgets('scelta del modello dal foglio', (tester) async {
      final service = await openConnect(tester);
      await tester.tap(find.byKey(const Key('ai-model-row')));
      await tester.pumpAndSettle();
      expect(find.text('Scegli il modello'), findsOneWidget);
      expect(find.text('Veloce ed economico'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'veloce');
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('ai-model-demo/recommended')),
        findsNothing,
      );
      await tester.tap(find.text('Veloce ed economico'));
      await tester.pumpAndSettle();
      expect((await service.status()).modelId, 'demo/fast');
      expect(find.text('Veloce ed economico'), findsOneWidget); // nella riga

      await tester.tap(find.byKey(const Key('ai-model-row')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('ai-model-demo/recommended')));
      await tester.pumpAndSettle();
      expect((await service.status()).modelId, isNull);
      expect(find.text('Consigliato'), findsOneWidget);
    });

    testWidgets('già collegato: scollega e revoca', (tester) async {
      final service = await openConnect(
        tester,
        service: FakeAiConnectionService(),
      );
      expect(find.text('OpenRouter collegato'), findsOneWidget);
      expect(find.text('Revoca la chiave su OpenRouter'), findsOneWidget);
      expect(find.text('Vai alle idee di mazzo'), findsOneWidget);
      await tester.tap(find.text('Scollega OpenRouter'));
      await tester.pumpAndSettle();
      expect((await service.status()).connected, isFalse);
      expect(
        find.text(
          'OpenRouter scollegato. La chiave è stata cancellata dal telefono.',
        ),
        findsOneWidget,
      );
      expect(find.text('Collega con OpenRouter'), findsOneWidget);
    });
  });
}
