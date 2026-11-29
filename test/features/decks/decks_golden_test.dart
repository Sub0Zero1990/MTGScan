@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_scanner/app.dart';
import 'package:mtg_scanner/core/router/routes.dart';

import '../../fakes/fakes.dart';
import 'decks_test_helpers.dart';

void main() {
  testWidgets('Mazzi (mockup p. 8)', (tester) async {
    usePhoneSurface(tester);
    await pumpTestApp(
      tester,
      initialLocation: AppRoutes.decks,
      overrides: MockupScenario().overrides(),
    );
    await expectLater(
      find.byType(MtgScannerApp),
      matchesGoldenFile('goldens/decks.png'),
    );
  });

  testWidgets('Dettaglio mazzo (mockup p. 9)', (tester) async {
    usePhoneSurface(tester);
    await pumpTestApp(
      tester,
      initialLocation: AppRoutes.deck(1),
      overrides: MockupScenario().overrides(),
    );
    await expectLater(
      find.byType(MtgScannerApp),
      matchesGoldenFile('goldens/deck_detail.png'),
    );
  });
}
