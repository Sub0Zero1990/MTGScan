import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mtg_scanner/core/contracts/contracts.dart';
import 'package:mtg_scanner/core/di/providers.dart';
import 'package:mtg_scanner/core/router/routes.dart';
import 'package:mtg_scanner/core/widgets/widgets.dart';
import 'package:mtg_scanner/features/pricing/data/cardmarket_price_guide_client.dart';
import 'package:mtg_scanner/features/pricing/data/pricing_settings.dart';

import '../fakes/fakes.dart';
import '../features/pricing/support.dart';

void main() {
  testWidgets('hub: account, nome del saluto, price guide e rete mobile', (
    tester,
  ) async {
    usePhoneSurface(tester);
    final settings = FakeSettingsStore({SettingsKeys.userName: 'Davide'});
    await pumpTestApp(
      tester,
      initialLocation: AppRoutes.settings,
      overrides: [settingsStoreProvider.overrideWithValue(settings)],
    );
    expect(find.text('Impostazioni'), findsOneWidget);
    expect(find.text('CardTrader'), findsOneWidget);
    expect(find.text('Davide'), findsOneWidget);

    // Freccia indietro allineata a sinistra anche dentro la ListView.
    final back = tester.getCenter(
      find.descendant(
        of: find.byType(DetailBackRow),
        matching: find.byType(IconButton),
      ),
    );
    expect(back.dx, lessThan(100));

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('settings-mobile-data')),
      200,
    );
    expect(find.text('Listino prezzi Cardmarket'), findsOneWidget);
    expect(find.text('Mai scaricato'), findsOneWidget);
    expect(find.text('Aggiorna ora'), findsOneWidget);

    // Default: solo Wi-Fi.
    final switchFinder = find.byKey(
      const ValueKey('settings-mobile-data-switch'),
    );
    expect(tester.widget<Switch>(switchFinder).value, isFalse);
    await tester.tap(switchFinder);
    await tester.pumpAndSettle();
    expect(
      await settings.getString(PricingSettingsKeys.priceGuideOnMobileData),
      'true',
    );
    expect(tester.widget<Switch>(switchFinder).value, isTrue);
  });

  testWidgets('data dell\'ultimo aggiornamento del listino', (tester) async {
    usePhoneSurface(tester);
    final settings = FakeSettingsStore();
    await PricingSettings(settings).savePriceGuideMeta(
      PriceGuideMeta(
        lastSuccess: DateTime(2026, 11, 20, 7, 5),
        lastAttempt: DateTime(2026, 11, 20, 7, 5),
      ),
    );
    await pumpTestApp(
      tester,
      initialLocation: AppRoutes.settings,
      overrides: [settingsStoreProvider.overrideWithValue(settings)],
    );
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('settings-mobile-data')),
      200,
    );
    expect(find.text('Aggiornato il 20/11/2026 07:05'), findsOneWidget);
  });

  testWidgets('nome del saluto: modifica e cancellazione', (tester) async {
    usePhoneSurface(tester);
    final settings = FakeSettingsStore();
    await pumpTestApp(
      tester,
      initialLocation: AppRoutes.settings,
      overrides: [settingsStoreProvider.overrideWithValue(settings)],
    );
    expect(find.text('Per il saluto in Home'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('settings-user-name')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('settings-user-name-field')),
      '  Giulia ',
    );
    await tester.tap(find.byKey(const ValueKey('settings-user-name-save')));
    await tester.pumpAndSettle();
    expect(await settings.getString(SettingsKeys.userName), 'Giulia');
    expect(find.text('Giulia'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('settings-user-name')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('settings-user-name-field')),
      '',
    );
    await tester.tap(find.byKey(const ValueKey('settings-user-name-save')));
    await tester.pumpAndSettle();
    expect((await settings.getString(SettingsKeys.userName)) != null, isFalse);
  });

  testWidgets('"Aggiorna ora" scarica il listino anche su rete mobile', (
    tester,
  ) async {
    usePhoneSurface(tester);
    final body = readPriceGuideFixture();
    final http = FakeHttpAdapter(
      (_) => chunkedBody(
        body,
        headers: {
          'content-type': ['application/json'],
        },
      ),
    );
    await pumpTestApp(
      tester,
      initialLocation: AppRoutes.settings,
      overrides: [
        cardmarketPriceGuideClientProvider.overrideWithValue(
          CardmarketPriceGuideClient(
            Dio()
              ..httpClientAdapter = http
              ..transformer = SyncTransformer(),
          ),
        ),
      ],
    );
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('settings-mobile-data')),
      200,
    );
    await tester.tap(
      find.byKey(const ValueKey('settings-price-guide-refresh')),
    );
    await tester.pumpAndSettle();
    expect(http.requests, hasLength(1));
    expect(find.text('Listino prezzi aggiornato'), findsOneWidget);
    expect(find.textContaining('Aggiornato il '), findsOneWidget);
  });
}
