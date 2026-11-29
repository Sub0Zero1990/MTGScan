import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mtg_scanner/core/di/providers.dart';
import 'package:mtg_scanner/core/router/routes.dart';
import 'package:mtg_scanner/features/ai/presentation/deck_ideas_screen.dart';
import 'package:mtg_scanner/features/decks/presentation/deck_detail_screen.dart';
import 'package:mtg_scanner/features/decks/presentation/deck_import_screen.dart';
import 'package:mtg_scanner/features/decks/presentation/decks_screen.dart';

import '../../fakes/fakes.dart';
import 'decks_test_helpers.dart';

void main() {
  Future<void> pumpDecks(WidgetTester tester, {int ideas = 3}) async {
    usePhoneSurface(tester);
    await pumpTestApp(
      tester,
      initialLocation: AppRoutes.decks,
      overrides: MockupScenario().overrides(ideas: ideas),
    );
  }

  testWidgets('Mazzi: intestazione, banner, info protezione e card', (
    tester,
  ) async {
    await pumpDecks(tester);
    expect(find.byType(DecksScreen), findsOneWidget);
    expect(find.text('Mazzi'), findsWidgets);
    expect(find.text('3 da Moxfield'), findsOneWidget);
    expect(find.text('Incolla link o lista Moxfield'), findsOneWidget);
    expect(find.text('Idee di mazzo'), findsOneWidget);
    expect(find.text('3 mazzi che puoi quasi costruire'), findsOneWidget);
    expect(
      find.textContaining('dei tuoi mazzi restano fuori dagli annunci'),
      findsOneWidget,
    );

    expect(find.text('Atraxa Superfriends'), findsOneWidget);
    expect(find.text('Commander · Bracket 3'), findsOneWidget);
    expect(find.text('92 di 100 in collezione'), findsOneWidget);
    expect(find.text('8 mancanti · 35,25 €'), findsOneWidget);

    expect(find.text('Mono-Red Burn'), findsOneWidget);
    expect(find.text('Modern · Legale'), findsOneWidget);
    expect(find.text('56 di 60 in collezione'), findsOneWidget);
    expect(find.text('4 mancanti · 6,40 €'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Completo'),
      100,
      scrollable: find
          .descendant(
            of: find.byType(DecksScreen),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.text('Krenko Goblins'), findsOneWidget);
    expect(find.text('Commander · Bracket 2'), findsOneWidget);
    expect(find.text('100 di 100 in collezione'), findsOneWidget);
  });

  testWidgets('Mazzi: senza idee salvate il banner invita a scoprirle', (
    tester,
  ) async {
    await pumpDecks(tester, ideas: 0);
    expect(find.text('Scopri cosa costruire con le tue carte'), findsOneWidget);
  });

  testWidgets('Mazzi vuoto: messaggio e conteggio', (tester) async {
    usePhoneSurface(tester);
    await pumpTestApp(
      tester,
      initialLocation: AppRoutes.decks,
      overrides: [
        deckRepositoryProvider.overrideWith(
          (ref) => FakeDeckRepository(decks: const [], entries: const []),
        ),
        ...realDeckOverrides(),
      ],
    );
    expect(find.text('Nessun mazzo'), findsOneWidget);
    expect(
      find.text('Nessun mazzo: incolla una lista per iniziare.'),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('decks-protected-info')), findsNothing);
  });

  testWidgets('tocco su una card → dettaglio; banner → Idee di mazzo', (
    tester,
  ) async {
    await pumpDecks(tester);
    await tester.tap(find.text('Mono-Red Burn'));
    await tester.pumpAndSettle();
    expect(find.byType(DeckDetailScreen), findsOneWidget);
    expect(
      tester.widget<DeckDetailScreen>(find.byType(DeckDetailScreen)).deckId,
      2,
    );

    await tester.tap(find.byIcon(Icons.arrow_back_ios_new));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('decks-ideas-banner')));
    await tester.pumpAndSettle();
    expect(find.byType(DeckIdeasScreen), findsOneWidget);
  });

  testWidgets('Importa con il campo pieno apre l\'import con il testo', (
    tester,
  ) async {
    await pumpDecks(tester);
    await tester.enterText(
      find.byKey(const ValueKey('decks-import-field')),
      'https://www.moxfield.com/decks/abc',
    );
    await tester.tap(find.byKey(const ValueKey('decks-import-button')));
    await tester.pumpAndSettle();
    final screen = tester.widget<DeckImportScreen>(
      find.byType(DeckImportScreen),
    );
    expect(screen.initialText, 'https://www.moxfield.com/decks/abc');
  });

  testWidgets('Importa con il campo vuoto apre il foglio per incollare la '
      'lista su più righe', (tester) async {
    await pumpDecks(tester);
    await tester.tap(find.byKey(const ValueKey('decks-import-button')));
    await tester.pumpAndSettle();
    expect(find.text('Incolla la lista'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('decks-paste-field')),
      '1 Sol Ring\n1 Arcane Signet',
    );
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('decks-paste-confirm')));
    await tester.pumpAndSettle();
    final screen = tester.widget<DeckImportScreen>(
      find.byType(DeckImportScreen),
    );
    expect(screen.initialText, '1 Sol Ring\n1 Arcane Signet');
  });
}
