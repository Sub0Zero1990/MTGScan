@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_scanner/app.dart';
import 'package:mtg_scanner/core/di/providers.dart';
import 'package:mtg_scanner/core/router/routes.dart';

import '../../../fakes/fakes.dart';

void main() {
  testWidgets('Home (p. 1) con i dati demo', (tester) async {
    usePhoneSurface(tester);
    await pumpTestApp(tester, initialLocation: AppRoutes.home);
    await expectLater(
      find.byType(MtgScannerApp),
      matchesGoldenFile('goldens/home.png'),
    );
  });

  testWidgets('Home con collezione vuota', (tester) async {
    usePhoneSurface(tester);
    await pumpTestApp(
      tester,
      initialLocation: AppRoutes.home,
      overrides: [
        inventoryRepositoryProvider.overrideWith(
          (ref) => FakeInventoryRepository.empty(),
        ),
        salesRepositoryProvider.overrideWith(
          (ref) => FakeSalesRepository(sales: const []),
        ),
        deckRepositoryProvider.overrideWith(
          (ref) => FakeDeckRepository(decks: const [], entries: const []),
        ),
        settingsStoreProvider.overrideWith((ref) => FakeSettingsStore()),
      ],
    );
    await expectLater(
      find.byType(MtgScannerApp),
      matchesGoldenFile('goldens/home_empty.png'),
    );
  });
}
