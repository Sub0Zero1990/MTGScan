@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mtg_scanner/app.dart';
import 'package:mtg_scanner/core/router/routes.dart';

import '../../../fakes/fakes.dart';

void main() {
  Future<void> golden(WidgetTester tester, String location, String name) async {
    usePhoneSurface(tester);
    await pumpTestApp(tester, initialLocation: location);
    await expectLater(
      find.byType(MtgScannerApp),
      matchesGoldenFile('goldens/$name.png'),
    );
  }

  testWidgets('Inventario (p. 5)', (tester) async {
    await golden(tester, AppRoutes.inventory, 'inventory');
  });

  testWidgets('Inventario: selezione multipla', (tester) async {
    usePhoneSurface(tester);
    await pumpTestApp(tester, initialLocation: AppRoutes.inventory);
    await tester.longPress(find.byKey(const ValueKey('inventory-row-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('inventory-row-4')));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MtgScannerApp),
      matchesGoldenFile('goldens/inventory_selection.png'),
    );
  });

  testWidgets('Inventario: solo le carte da confermare', (tester) async {
    usePhoneSurface(tester);
    await pumpTestApp(tester, initialLocation: AppRoutes.inventory);
    await tester.tap(find.byKey(const ValueKey('inventory-pending-filter')));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MtgScannerApp),
      matchesGoldenFile('goldens/inventory_pending.png'),
    );
  });

  testWidgets('Inventario: barra da confermare a 320 dp', (tester) async {
    usePhoneSurface(tester, size: const Size(320, 640));
    await pumpTestApp(tester, initialLocation: AppRoutes.inventory);
    await tester.tap(find.byKey(const ValueKey('inventory-pending-filter')));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MtgScannerApp),
      matchesGoldenFile('goldens/inventory_pending_320.png'),
    );
  });

  testWidgets('Inventario: swipe (conferma e rimuovi)', (tester) async {
    usePhoneSurface(tester);
    await pumpTestApp(tester, initialLocation: AppRoutes.inventory);
    // Una carta da confermare scorsa a destra e una a sinistra, a metà.
    final pending = find.byKey(const ValueKey('swipe-13'));
    await tester.scrollUntilVisible(
      pending,
      200,
      scrollable: find.descendant(
        of: find.byType(ListView),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.pumpAndSettle();
    final right = await tester.startGesture(tester.getCenter(pending));
    await right.moveBy(const Offset(20, 0));
    await right.moveBy(const Offset(130, 0));
    final remove = find.byKey(const ValueKey('swipe-14'));
    final left = await tester.startGesture(tester.getCenter(remove));
    await left.moveBy(const Offset(-20, 0));
    await left.moveBy(const Offset(-130, 0));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(
      find.byType(MtgScannerApp),
      matchesGoldenFile('goldens/inventory_swipe.png'),
    );
    await right.up();
    await left.up();
  });

  testWidgets('Dettaglio carta', (tester) async {
    await golden(tester, AppRoutes.inventoryItem(1), 'inventory_item');
  });

  testWidgets('Posizioni', (tester) async {
    await golden(tester, AppRoutes.settingsLocations, 'locations');
  });

  testWidgets('Posizioni come selettore', (tester) async {
    await golden(tester, AppRoutes.settingsLocationsPicker, 'locations_picker');
  });

  testWidgets('Backup', (tester) async {
    await golden(tester, AppRoutes.settingsBackup, 'backup');
  });
}
