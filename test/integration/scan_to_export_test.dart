import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mtg_scanner/core/di/providers.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/core/fakes/fakes.dart';
import 'package:mtg_scanner/core/router/routes.dart';
import 'package:mtg_scanner/features/home/presentation/home_screen.dart';
import 'package:mtg_scanner/features/marketplace/data/cardmarket_csv_exporter.dart';
import 'package:mtg_scanner/features/scanner/presentation/confirm_card_screen.dart';

import '../helpers/integration.dart';

/// Flusso 1 (WP-H): scansione a raffica (recognizer finto) → "Da fare" in
/// Home → Conferma carta → inventario → piano annunci → export CSV per
/// Cardmarket, tutto sul grafo reale (Drift in memoria, nessuna rete).
void main() {
  testWidgets('scansione → conferma → inventario → annuncio → export', (
    tester,
  ) async {
    final env = IntegrationEnv();
    final recognizer = FakeCardRecognizer();
    addTearDown(recognizer.dispose);
    await env.pumpApp(
      tester,
      initialLocation: AppRoutes.home,
      extra: [cardRecognizerProvider.overrideWith((ref) => recognizer)],
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(HomeScreen)),
    );
    final inventory = container.read(inventoryRepositoryProvider);

    // App reale: database vuoto, niente dati demo.
    expect(find.text('Ciao'), findsOneWidget);
    expect(find.text('Tutto in ordine: niente da fare.'), findsOneWidget);
    expect(await inventory.getItems(), isEmpty);

    // Scan → Raffica: due carte riconosciute finiscono "da confermare".
    await tester.tap(find.byKey(const ValueKey('nav-scan')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Raffica'));
    await tester.pumpAndSettle();
    for (final card in [DemoData.rhysticStudy, DemoData.smotheringTithe]) {
      recognizer.emit(FakeCardRecognizer.recognitionFor(card));
      await tester.pumpAndSettle();
    }
    expect(find.text('Rivedi 2 carte'), findsOneWidget);
    final pending = await inventory.getItems(
      const InventoryFilter(statuses: {ItemStatus.pendingConfirm}),
    );
    expect(pending.map((i) => i.cardPrint.oracleName).toSet(), {
      'Rhystic Study',
      'Smothering Tithe',
    });

    // Chiudo lo scanner: la Home le mostra nel "Da fare" (fonte reale).
    await tester.tap(find.byKey(const ValueKey('scan-close')));
    await tester.pumpAndSettle();
    expect(find.text('2 carte da confermare'), findsOneWidget);
    expect(find.text("Dall'ultima scansione a raffica"), findsOneWidget);

    // Il to-do apre Conferma carta con tutte le pendingConfirm.
    await tester.tap(find.text('2 carte da confermare'));
    await tester.pumpAndSettle();
    expect(find.byType(ConfirmCardScreen), findsOneWidget);
    expect(find.text('1 di 2'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('confirm-save')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('confirm-save')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('confirm-done')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('confirm-close')));
    await tester.pumpAndSettle();

    // Inventario: due righe "Da vendere"; il to-do è sparito.
    final toSell = await inventory.getItems(
      const InventoryFilter(statuses: {ItemStatus.toSell}),
    );
    expect(toSell, hasLength(2));
    expect(find.text('2 carte da confermare'), findsNothing);
    // Home: card gialla e contatore "Da vendere" contano le stesse carte.
    expect(find.text('2 carte con prezzo suggerito'), findsOneWidget);
    expect(
      tester
          .widget<Text>(
            find
                .descendant(
                  of: find.byKey(const ValueKey('home-stat-toSell')),
                  matching: find.byType(Text),
                )
                .first,
          )
          .data,
      '2',
    );

    // Annunci: piano reale con i prezzi (Scryfall offline → prezzo della
    // stampa salvata), poi export per Cardmarket.
    await tester.tap(find.byKey(const ValueKey('nav-listings')));
    await tester.pumpAndSettle();
    expect(find.text('2 carte pronte'), findsOneWidget);
    expect(find.text('Rhystic Study'), findsOneWidget);
    expect(find.text('Smothering Tithe'), findsOneWidget);
    await tester.tap(find.text('Esporta file per Cardmarket'));
    await tester.pumpAndSettle();
    expect(find.text('File per Cardmarket pronto.'), findsOneWidget);
    final file = env.sharer.shared.single;
    expect(file.rowCount, 2);
    final lines = file.content.trim().split('\n');
    expect(lines.first, startsWith(CardmarketCsvExporter.columns.first));
    expect(lines.skip(1).map((l) => l.split(';').first).toSet(), {
      '${DemoData.rhysticStudy.cardmarketId}',
      '${DemoData.smotheringTithe.cardmarketId}',
    });
    // L'export viene registrato come annuncio Cardmarket per ogni riga.
    final listings = container.read(listingRepositoryProvider);
    for (final item in toSell) {
      final saved = await listings.listingsForItem(item.id);
      expect(saved.single.marketplace, Marketplace.cardmarket);
    }

    // Nessun token CardTrader: nessuna chiamata a CardTrader; le altre
    // richieste sono finite sugli adapter finti (nessuna rete vera).
    expect(env.cardTrader.requests, isEmpty);
    await env.dispose(tester);
  });
}
