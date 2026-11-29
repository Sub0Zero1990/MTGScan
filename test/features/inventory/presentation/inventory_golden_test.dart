@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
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
