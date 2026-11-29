@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mtg_scanner/core/di/providers.dart';
import 'package:mtg_scanner/core/router/routes.dart';
import 'package:mtg_scanner/features/marketplace/presentation/cardtrader_connect_screen.dart';

import '../../fakes/fakes.dart';
import 'marketplace_test_app.dart';

void main() {
  Future<void> app(WidgetTester tester, String location) async {
    usePhoneSurface(tester);
    await pumpTestApp(
      tester,
      initialLocation: location,
      overrides: marketplaceOverrides(),
    );
  }

  testWidgets('Annunci (mockup p. 6)', (tester) async {
    await app(tester, AppRoutes.listings);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/listings.png'),
    );
  });

  testWidgets('Lotto bulk', (tester) async {
    await app(tester, AppRoutes.listingsBulk);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/bulk_lot.png'),
    );
  });

  testWidgets('Anteprima pubblicazione', (tester) async {
    await app(tester, AppRoutes.listingsPublish());
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/publish_preview.png'),
    );
  });

  testWidgets('Collega CardTrader: inserimento token', (tester) async {
    usePhoneSurface(tester);
    await pumpLocalized(
      tester,
      const CardTraderConnectScreen(),
      overrides: [
        cardTraderClientProvider.overrideWith(
          (ref) => FakeCardTraderClient(connected: false),
        ),
      ],
    );
    await expectLater(
      find.byType(CardTraderConnectScreen),
      matchesGoldenFile('goldens/cardtrader_connect.png'),
    );
  });

  testWidgets('Collega CardTrader: collegato', (tester) async {
    usePhoneSurface(tester);
    await pumpLocalized(
      tester,
      const CardTraderConnectScreen(),
      overrides: [
        cardTraderClientProvider.overrideWith((ref) => FakeCardTraderClient()),
      ],
    );
    await expectLater(
      find.byType(CardTraderConnectScreen),
      matchesGoldenFile('goldens/cardtrader_connected.png'),
    );
  });
}
