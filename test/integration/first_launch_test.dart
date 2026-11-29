import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_scanner/core/router/app_router.dart';
import 'package:mtg_scanner/core/router/routes.dart';
import 'package:mtg_scanner/features/home/presentation/home_screen.dart';

import '../helpers/integration.dart';

/// Primo avvio dell'app reale (decisione 4: database vuoto, nessun dato
/// demo): ogni schermata principale si apre senza eccezioni e senza
/// chiamare CardTrader né OpenRouter (nessun account collegato).
void main() {
  testWidgets('primo avvio con DB vuoto: tutte le schermate principali', (
    tester,
  ) async {
    final env = IntegrationEnv();
    await env.pumpApp(tester, initialLocation: AppRoutes.home);
    final router = ProviderScope.containerOf(
      tester.element(find.byType(HomeScreen)),
    ).read(appRouterProvider);

    expect(find.text('Ciao'), findsOneWidget);
    expect(find.text('0,00 €'), findsOneWidget);
    expect(find.text('Tutto in ordine: niente da fare.'), findsOneWidget);
    expect(
      find.text(
        'La collezione è vuota. Tocca Scansiona per aggiungere le prime '
        'carte.',
      ),
      findsOneWidget,
    );

    for (final route in [
      AppRoutes.inventory,
      AppRoutes.listings,
      AppRoutes.decks,
      AppRoutes.settings,
      AppRoutes.settingsFees,
      AppRoutes.settingsLocations,
      AppRoutes.settingsBackup,
      AppRoutes.settingsCardTrader,
      AppRoutes.aiConnect,
      AppRoutes.home,
    ]) {
      router.go(route);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: route);
    }

    expect(env.cardTrader.requests, isEmpty);
    expect(env.openRouter.requests, isEmpty);
    await env.dispose(tester);
  });
}
