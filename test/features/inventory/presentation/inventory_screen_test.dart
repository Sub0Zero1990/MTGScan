import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mtg_scanner/core/di/providers.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/core/router/routes.dart';
import 'package:mtg_scanner/core/theme/app_theme.dart';
import 'package:mtg_scanner/core/widgets/widgets.dart';
import 'package:mtg_scanner/features/inventory/data/drift_inventory_repository.dart';
import 'package:mtg_scanner/features/inventory/presentation/inventory_item_screen.dart';
import 'package:mtg_scanner/features/inventory/presentation/inventory_screen.dart';

import '../../../fakes/fakes.dart';

void main() {
  List<String> rowTitles(WidgetTester tester) => [
    for (final w in tester.widgetList<AppListRow>(find.byType(AppListRow)))
      w.title,
  ];

  testWidgets('titolo con totale, righe con dettagli, prezzo e badge', (
    tester,
  ) async {
    usePhoneSurface(tester);
    await pumpTestApp(tester, initialLocation: AppRoutes.inventory);
    expect(find.text('Inventario'), findsWidgets);
    // Demo: tutte le copie possedute tranne la venduta.
    expect(find.text('46 carte'), findsOneWidget);
    expect(find.text('Rhystic Study'), findsOneWidget);
    expect(find.text('WOT · EN · NM · Binder 2, p. 14'), findsOneWidget);
    expect(find.text('38,50 €'), findsOneWidget);
    expect(find.text('CMM · EN · NM · Atraxa Superfriends'), findsWidgets);
    expect(find.text('CLB · IT · NM · Scatola blu'), findsOneWidget);
    // Smothering Tithe EX: trend corretto per condizione (24,90 × 90%).
    expect(find.text('22,41 €'), findsOneWidget);
    expect(rowTitles(tester).first, 'Rhystic Study');
    expect(rowTitles(tester), isNot(contains('Sol Ring')));
  });

  testWidgets('filtri a chip per stato', (tester) async {
    usePhoneSurface(tester);
    await pumpTestApp(tester, initialLocation: AppRoutes.inventory);
    await tester.tap(find.byKey(const ValueKey('inventory-tab-toKeep')));
    await tester.pumpAndSettle();
    expect(rowTitles(tester), ['Lightning Greaves']);

    await tester.tap(find.byKey(const ValueKey('inventory-tab-toSell')));
    await tester.pumpAndSettle();
    expect(rowTitles(tester), [
      'Rhystic Study',
      'Smothering Tithe',
      'Lightning Bolt',
      'Beast Within',
    ]);

    await tester.tap(find.byKey(const ValueKey('inventory-tab-inDeck')));
    await tester.pumpAndSettle();
    expect(rowTitles(tester), hasLength(6));
    expect(find.text('Da vendere'), findsOneWidget); // solo il chip
  });

  testWidgets('ricerca testuale (nome stampato, posizione)', (tester) async {
    usePhoneSurface(tester);
    await pumpTestApp(tester, initialLocation: AppRoutes.inventory);
    await tester.enterText(
      find.byKey(const ValueKey('inventory-search')),
      'fulmine',
    );
    await tester.pumpAndSettle();
    expect(rowTitles(tester), ['Lightning Bolt']);
    expect(find.text('×3'), findsNothing); // suffisso nello stesso Text.rich

    await tester.enterText(
      find.byKey(const ValueKey('inventory-search')),
      'binder 2',
    );
    await tester.pumpAndSettle();
    expect(rowTitles(tester), ['Rhystic Study', 'Smothering Tithe']);

    await tester.enterText(
      find.byKey(const ValueKey('inventory-search')),
      'zzz',
    );
    await tester.pumpAndSettle();
    expect(find.text('Nessuna carta trovata'), findsOneWidget);
  });

  testWidgets('inventario vuoto', (tester) async {
    usePhoneSurface(tester);
    await pumpLocalized(
      tester,
      const InventoryScreen(),
      overrides: [
        inventoryRepositoryProvider.overrideWithValue(
          FakeInventoryRepository.empty(),
        ),
      ],
    );
    expect(find.text('0 carte'), findsOneWidget);
    expect(find.textContaining("L'inventario è vuoto"), findsOneWidget);
  });

  testWidgets('la lista si aggiorna quando cambia l\'inventario', (
    tester,
  ) async {
    final inventory = FakeInventoryRepository.empty(clock: () => DemoData.now);
    usePhoneSurface(tester);
    await pumpLocalized(
      tester,
      const InventoryScreen(),
      overrides: [inventoryRepositoryProvider.overrideWithValue(inventory)],
    );
    await tester.runAsync(
      () => inventory.addItem(
        InventoryItemDraft(
          cardPrint: DemoData.solRing,
          language: CardLanguage.en,
          status: ItemStatus.toKeep,
          quantity: 2,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(rowTitles(tester), ['Sol Ring']);
    expect(find.text('2 carte'), findsOneWidget);
  });

  testWidgets('tocco su una riga apre il dettaglio', (tester) async {
    usePhoneSurface(tester);
    await pumpTestApp(tester, initialLocation: AppRoutes.inventory);
    await tester.tap(find.text('Rhystic Study'));
    await tester.pumpAndSettle();
    final screen = tester.widget<InventoryItemScreen>(
      find.byType(InventoryItemScreen),
    );
    expect(screen.itemId, 1);
    final router = GoRouter.of(
      tester.element(find.byType(InventoryItemScreen)),
    );
    expect(router.state.uri.path, AppRoutes.inventoryItem(1));
  });

  testWidgets('con il repository Drift reale', (tester) async {
    usePhoneSurface(tester);
    final db = createTestDatabase();
    final repo = DriftInventoryRepository(db, clock: () => DemoData.now);
    await tester.runAsync(() async {
      final box = await repo.addLocation(
        'Scatola blu',
        kind: StorageLocationKind.box,
      );
      await repo.addItem(
        InventoryItemDraft(
          cardPrint: DemoData.lightningBoltIt,
          language: CardLanguage.it,
          locationId: box.id,
          quantity: 3,
          status: ItemStatus.toSell,
        ),
      );
    });
    await pumpLocalized(
      tester,
      const InventoryScreen(),
      overrides: [inventoryRepositoryProvider.overrideWithValue(repo)],
    );
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();
    expect(rowTitles(tester), ['Lightning Bolt']);
    expect(find.text('CLB · IT · NM · Scatola blu'), findsOneWidget);
    expect(find.text('3 carte'), findsOneWidget);
    // Smonta la UI (cancella gli stream Drift) prima di chiudere il DB.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(db.close);
  });

  for (final width in [kPhoneSize.width, 360.0]) {
    testWidgets('i quattro filtri stanno nella larghezza del telefono '
        '(${width.toInt()} px), senza scorrimento orizzontale', (tester) async {
      tester.view
        ..physicalSize = Size(width, kPhoneSize.height)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await pumpTestApp(tester, initialLocation: AppRoutes.inventory);
      for (final tab in ['all', 'toSell', 'toKeep', 'inDeck']) {
        final rect = tester.getRect(find.byKey(ValueKey('inventory-tab-$tab')));
        expect(rect.left, greaterThanOrEqualTo(AppSpacing.screen - 0.5));
        expect(
          rect.right,
          lessThanOrEqualTo(width - AppSpacing.screen + 0.5),
          reason: 'chip $tab tagliato',
        );
      }
      expect(tester.takeException(), isNull);
    });
  }
}
