import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mtg_scanner/core/contracts/contracts.dart';
import 'package:mtg_scanner/core/di/providers.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/core/router/routes.dart';
import 'package:mtg_scanner/features/decks/presentation/deck_detail_screen.dart';
import 'package:mtg_scanner/features/decks/presentation/decks_screen.dart';

import '../../fakes/fakes.dart';
import 'decks_test_helpers.dart';

void main() {
  late SharedTexts shared;

  Future<ProviderContainer> pumpDetail(
    WidgetTester tester, {
    int deckId = 1,
  }) async {
    usePhoneSurface(tester);
    shared = SharedTexts();
    await pumpTestApp(
      tester,
      initialLocation: AppRoutes.deck(deckId),
      overrides: MockupScenario().overrides(shared: shared),
    );
    return ProviderScope.containerOf(
      tester.element(find.byType(DeckDetailScreen)),
    );
  }

  testWidgets('intestazione, tab, costo per marketplace e mancanti', (
    tester,
  ) async {
    await pumpDetail(tester);
    expect(find.text('Commander · Bracket 3 · Legale'), findsOneWidget);
    expect(find.text('Atraxa Superfriends'), findsOneWidget);
    expect(find.text('Bracket 3 (stimato)'), findsOneWidget);
    expect(find.text('Mancanti 8'), findsOneWidget);
    expect(find.text('Protette 92'), findsOneWidget);
    expect(find.text('Upgrade'), findsOneWidget);
    expect(find.text('Completarlo costa'), findsOneWidget);
    expect(find.text('Cardmarket · conviene'), findsOneWidget);
    expect(find.text('35,25 €'), findsOneWidget);
    expect(find.text('CardTrader'), findsOneWidget);
    expect(find.text('Liliana, Dreadhorde General'), findsOneWidget);
    expect(find.text('War of the Spark'), findsWidgets);
    expect(find.text('11,80 €'), findsOneWidget);
    expect(find.text('Esporta wantlist'), findsOneWidget);
  });

  testWidgets('Esporta wantlist condivide la lista delle mancanti', (
    tester,
  ) async {
    await pumpDetail(tester);
    await tester.tap(find.byKey(const ValueKey('deck-export-wantlist')));
    await tester.pumpAndSettle();
    final (text, subject) = shared.items.single;
    expect(subject, 'Wantlist – Atraxa Superfriends');
    final lines = text.trim().split('\n');
    expect(lines, hasLength(8));
    expect(lines.first, '1 Liliana, Dreadhorde General');
    expect(lines, contains('1 Spare B'));
  });

  testWidgets('mazzo completo: niente da esportare', (tester) async {
    await pumpDetail(tester, deckId: 3);
    expect(find.text('Hai tutte le carte del mazzo.'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('deck-export-wantlist')));
    await tester.pumpAndSettle();
    expect(shared.items, isEmpty);
    expect(
      find.text('Non manca nessuna carta: niente da esportare.'),
      findsOneWidget,
    );
  });

  testWidgets('tab Protette e Upgrade', (tester) async {
    await pumpDetail(tester);
    await tester.tap(find.text('Protette 92'));
    await tester.pumpAndSettle();
    expect(find.text("Atraxa, Praetors' Voice"), findsOneWidget);
    expect(find.text('Commander Masters · Da vendere · trattenuta'), findsOne);

    await tester.tap(find.text('Upgrade'));
    await tester.pumpAndSettle();
    expect(
      find.text('Carte che hai già e non sono nel mazzo, nei suoi colori.'),
      findsOneWidget,
    );
    // Rhystic Study (Game Changer, blu) e Smothering Tithe (bianca) sono
    // nell'identità di Atraxa; Lightning Bolt (rosso) no.
    expect(find.text('Rhystic Study'), findsOneWidget);
    expect(find.text('Smothering Tithe'), findsOneWidget);
    expect(find.text('Lightning Bolt'), findsNothing);
    expect(find.textContaining('Game Changer · bracket 4'), findsNothing);
    expect(find.textContaining('Game Changer'), findsWidgets);
  });

  testWidgets('apertura: le copie "Da tenere" richieste entrano nel mazzo', (
    tester,
  ) async {
    final c = await pumpDetail(tester);
    final inventory = c.read(inventoryRepositoryProvider);
    final counterspell = (await inventory.getItems()).firstWhere(
      (i) => i.cardPrint.oracleName == 'Counterspell',
    );
    expect(counterspell.status, ItemStatus.inDeck);
    expect(counterspell.deckId, 1);
    // Le copie "Da vendere" restano tali (le protegge il piano annunci).
    final signet = (await inventory.getItems()).firstWhere(
      (i) => i.cardPrint.oracleName == 'Arcane Signet',
    );
    expect(signet.status, ItemStatus.toSell);
  });

  testWidgets('foglio del bracket stimato con motivi e legalità', (
    tester,
  ) async {
    await pumpDetail(tester);
    await tester.tap(find.byKey(const ValueKey('deck-analysis')));
    await tester.pumpAndSettle();
    expect(find.text('Bracket 3 (stimato)'), findsWidgets);
    expect(
      find.text('2 Game Changer: Cyclonic Rift, Toxic Deluge'),
      findsOneWidget,
    );
    expect(find.textContaining('Stima automatica'), findsOneWidget);
    expect(find.text('Legalità · Commander'), findsOneWidget);
    expect(find.text('Nessun problema trovato.'), findsOneWidget);
  });

  testWidgets('menu: protezione ed eliminazione del mazzo', (tester) async {
    final c = await pumpDetail(tester, deckId: 2);
    final decks = c.read(deckRepositoryProvider);
    await tester.tap(find.byKey(const ValueKey('deck-menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('deck-menu-protect')));
    await tester.pumpAndSettle();
    expect((await decks.getDeck(2))!.protectCards, isFalse);

    await tester.tap(find.byKey(const ValueKey('deck-menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('deck-menu-delete')));
    await tester.pumpAndSettle();
    expect(find.text('Eliminare Mono-Red Burn?'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('deck-delete-confirm')));
    await tester.pumpAndSettle();
    expect(await decks.getDeck(2), isNull);
    expect(find.byType(DecksScreen), findsOneWidget);
    // Le copie del mazzo eliminato tornano "Da tenere".
    final guide = (await c.read(inventoryRepositoryProvider).getItems())
        .firstWhere((i) => i.cardPrint.oracleName == 'Goblin Guide');
    expect(guide.status, ItemStatus.toKeep);
    expect(guide.deckId, isNull);
  });

  testWidgets('mazzo inesistente', (tester) async {
    await pumpDetail(tester, deckId: 42);
    expect(find.text('Mazzo non trovato.'), findsOneWidget);
  });

  testWidgets('con i servizi fake di WP0 la schermata funziona', (
    tester,
  ) async {
    usePhoneSurface(tester);
    await pumpTestApp(
      tester,
      initialLocation: AppRoutes.deck(DemoData.atraxaDeckId),
    );
    expect(find.text('Atraxa Superfriends'), findsOneWidget);
    expect(find.text('Mancanti 6'), findsOneWidget);
    // Il fake del completamento non è di WP-F: basta che non esploda.
    expect(tester.takeException(), isNull);
    expect(find.byType(DeckDetailScreen), findsOneWidget);
    expect(
      ProviderScope.containerOf(tester.element(find.byType(DeckDetailScreen)))
          .read(deckCompletionServiceProvider),
      isA<DeckCompletionService>(),
    );
  });
}
