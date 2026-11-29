import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mtg_scanner/app.dart';
import 'package:mtg_scanner/core/di/providers.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/core/router/app_router.dart';
import 'package:mtg_scanner/core/router/routes.dart';
import 'package:mtg_scanner/features/inventory/presentation/inventory_item_screen.dart';
import 'package:mtg_scanner/features/inventory/presentation/locations_screen.dart';
import 'package:mtg_scanner/features/pricing/presentation/price_screen.dart';

import '../../../fakes/fakes.dart';

GoRouter _router(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(MtgScannerApp)))
        .read(appRouterProvider);

void main() {
  late FakeInventoryRepository inventory;

  setUp(() => inventory = FakeInventoryRepository(clock: () => DemoData.now));

  /// Apre il dettaglio sopra l'Inventario (così "Salva" può tornare
  /// indietro).
  Future<void> open(WidgetTester tester, int id) async {
    usePhoneSurface(tester);
    await pumpTestApp(
      tester,
      initialLocation: AppRoutes.inventory,
      overrides: [inventoryRepositoryProvider.overrideWithValue(inventory)],
    );
    _router(tester).push<void>(AppRoutes.inventoryItem(id)).ignore();
    await tester.pumpAndSettle();
    expect(find.byType(InventoryItemScreen), findsOneWidget);
  }

  Future<void> save(WidgetTester tester) async {
    await tester.tap(find.byKey(const ValueKey('item-save')));
    await tester.pumpAndSettle();
  }

  testWidgets('mostra i dati della riga', (tester) async {
    await open(tester, 1);
    expect(find.text('Dettaglio carta'), findsOneWidget);
    expect(find.text('Rhystic Study'), findsOneWidget);
    expect(find.text('WOT · Enchanting Tales · n. 25'), findsOneWidget);
    expect(find.text('38,50 €'), findsOneWidget);
    expect(find.text('Trend di mercato'), findsOneWidget);
    expect(find.text('Inglese'), findsOneWidget);
    expect(find.text('Binder 2'), findsOneWidget);
    expect(find.text('14'), findsOneWidget); // pagina
    expect(find.text('Near Mint'), findsOneWidget);
  });

  testWidgets('modifica quantità, condizione, foil, note e salva', (
    tester,
  ) async {
    await open(tester, 1);
    final qty = find.byKey(const ValueKey('item-quantity'));
    await tester.tap(
      find.descendant(of: qty, matching: find.byIcon(Icons.add)),
    );
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(
      find.descendant(of: qty, matching: find.byIcon(Icons.add)),
    );
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('condition-EX')));
    await tester.tap(find.byKey(const ValueKey('item-foil')));
    await tester.enterText(
      find.byKey(const ValueKey('item-notes')),
      'angolo rovinato',
    );
    await tester.pump();
    final page = find.byKey(const ValueKey('item-page'));
    await tester.ensureVisible(page);
    await tester.tap(
      find.descendant(of: page, matching: find.byIcon(Icons.add)),
    );
    await tester.pump();
    await save(tester);

    final item = (await inventory.getItem(1))!;
    expect(item.quantity, 3);
    expect(item.condition, Condition.excellent);
    expect(item.foil, isTrue);
    expect(item.notes, 'angolo rovinato');
    expect(item.page, 15);
    expect(find.byType(InventoryItemScreen), findsNothing);
    expect(find.text('Modifiche salvate'), findsOneWidget);
  });

  testWidgets('cambio di stato con merge: la riga modificata sopravvive', (
    tester,
  ) async {
    // Una copia "Da tenere" identica alla riga 1 (stesso binder e pagina).
    final keep = await inventory.addItem(
      InventoryItemDraft(
        cardPrint: DemoData.rhysticStudy,
        language: CardLanguage.en,
        locationId: DemoData.binder2.id,
        page: 14,
        status: ItemStatus.toKeep,
      ),
    );
    await open(tester, 1);
    await tester.tap(find.text('Da tenere').last);
    await tester.pump();
    await save(tester);
    expect(await inventory.getItem(keep.id), isNull);
    final merged = (await inventory.getItem(1))!;
    expect(merged.status, ItemStatus.toKeep);
    expect(merged.quantity, 2);
  });

  testWidgets('"In mazzo" chiede il mazzo', (tester) async {
    await open(tester, 1);
    await tester.tap(find.text('In mazzo').last);
    await tester.pumpAndSettle();
    expect(find.text('In quale mazzo?'), findsOneWidget);
    await tester.tap(find.text('Mono-Red Burn'));
    await tester.pumpAndSettle();
    expect(find.text('Mono-Red Burn'), findsOneWidget); // accanto a "Stato"
    await save(tester);
    final item = (await inventory.getItem(1))!;
    expect(item.status, ItemStatus.inDeck);
    expect(item.deckId, DemoData.burnDeckId);
  });

  testWidgets('lingua dal foglio di scelta', (tester) async {
    await open(tester, 1);
    await tester.tap(find.byKey(const ValueKey('item-language')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Italiano'));
    await tester.pumpAndSettle();
    await save(tester);
    expect((await inventory.getItem(1))!.language, CardLanguage.it);
  });

  testWidgets('posizione dal selettore Posizioni', (tester) async {
    await open(tester, 1);
    await tester.tap(find.byKey(const ValueKey('item-location')));
    await tester.pumpAndSettle();
    final picker = tester.widget<LocationsScreen>(find.byType(LocationsScreen));
    expect(picker.selectMode, isTrue);
    await tester.tap(find.text('Scatola blu'));
    await tester.pumpAndSettle();
    expect(find.byType(InventoryItemScreen), findsOneWidget);
    // Una scatola non ha pagine.
    expect(find.byKey(const ValueKey('item-page')), findsNothing);
    await save(tester);
    final item = (await inventory.getItem(1))!;
    expect(item.location, DemoData.blueBox);
    expect(item.page, isNull);
  });

  testWidgets('elimina con conferma', (tester) async {
    await open(tester, 1);
    await tester.tap(find.byKey(const ValueKey('item-delete')));
    await tester.pumpAndSettle();
    expect(
      find.text("Eliminare questa carta dall'inventario?"),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('confirm-delete')));
    await tester.pumpAndSettle();
    expect(await inventory.getItem(1), isNull);
    expect(find.byType(InventoryItemScreen), findsNothing);
    expect(find.text('Carta eliminata'), findsOneWidget);
  });

  testWidgets('il prezzo apre la schermata Prezzo', (tester) async {
    await open(tester, 1);
    await tester.tap(find.byKey(const ValueKey('item-price')));
    await tester.pumpAndSettle();
    expect(tester.widget<PriceScreen>(find.byType(PriceScreen)).itemId, 1);
  });

  testWidgets('riga inesistente', (tester) async {
    await open(tester, 999);
    expect(
      find.text("Questa carta non è più nell'inventario."),
      findsOneWidget,
    );
  });
}
