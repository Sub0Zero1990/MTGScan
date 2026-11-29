import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mtg_scanner/app.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/core/router/app_router.dart';
import 'package:mtg_scanner/core/router/app_shell.dart';
import 'package:mtg_scanner/core/router/routes.dart';
import 'package:mtg_scanner/features/scanner/presentation/scanner_screen.dart';

import '../fakes/fakes.dart';

GoRouter _router(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(MtgScannerApp)))
        .read(appRouterProvider);

String _path(WidgetTester tester) => _router(tester).state.uri.path;

void main() {
  testWidgets('si avvia sui fake in Home con la barra a 5 voci', (
    tester,
  ) async {
    await pumpTestApp(tester);
    expect(_path(tester), AppRoutes.home);
    expect(find.byType(AppBottomNav), findsOneWidget);
    for (final label in ['Home', 'Inventario', 'Annunci', 'Mazzi']) {
      expect(
        find.descendant(
          of: find.byType(AppBottomNav),
          matching: find.text(label),
        ),
        findsOneWidget,
      );
    }
    expect(find.byKey(const ValueKey('nav-scan')), findsOneWidget);
  });

  testWidgets('la navigazione tra i tab funziona', (tester) async {
    await pumpTestApp(tester);
    const expected = {
      'nav-inventory': AppRoutes.inventory,
      'nav-listings': AppRoutes.listings,
      'nav-decks': AppRoutes.decks,
      'nav-home': AppRoutes.home,
    };
    for (final MapEntry(key: key, value: path) in expected.entries) {
      await tester.tap(find.byKey(ValueKey(key)));
      await tester.pumpAndSettle();
      expect(_path(tester), path, reason: key);
      final nav = tester.widget<AppBottomNav>(find.byType(AppBottomNav));
      expect(nav.currentTab.name, key.substring(4));
    }
  });

  testWidgets('il pulsante Scan apre lo scanner a tutto schermo', (
    tester,
  ) async {
    await pumpTestApp(tester);
    await tester.tap(find.byKey(const ValueKey('nav-scan')));
    await tester.pumpAndSettle();
    expect(_path(tester), AppRoutes.scanPath);
    expect(find.byType(ScannerScreen), findsOneWidget);
    expect(find.byType(AppBottomNav), findsNothing);
    _router(tester).pop();
    await tester.pumpAndSettle();
    expect(_path(tester), AppRoutes.home);
  });

  testWidgets('tutte le route costruiscono una schermata', (tester) async {
    await pumpTestApp(tester);
    final locations = [
      AppRoutes.home,
      AppRoutes.inventory,
      AppRoutes.inventoryItem(1),
      AppRoutes.listings,
      AppRoutes.listingsBulk,
      AppRoutes.listingsPublish(PricingStrategy.quick),
      AppRoutes.decks,
      AppRoutes.deck(DemoData.atraxaDeckId),
      AppRoutes.deckImport('1 Sol Ring'),
      AppRoutes.scan(ScanMode.burst),
      AppRoutes.confirm(itemIds: [13, 14], index: 1),
      AppRoutes.catalogSearch(query: 'Rhystic', select: true),
      AppRoutes.price(1),
      AppRoutes.aiIdeas,
      AppRoutes.aiIdea('demo-idea-tatyova'),
      AppRoutes.aiConnect,
      AppRoutes.settings,
      AppRoutes.settingsCardTrader,
      AppRoutes.settingsFees,
      AppRoutes.settingsLocations,
      AppRoutes.settingsBackup,
    ];
    for (final location in locations) {
      _router(tester).go(location);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: location);
      expect(
        _path(tester),
        Uri.parse(location).path,
        reason: 'route non trovata: $location',
      );
    }
  });

  test('helper delle route', () {
    expect(AppRoutes.scan(), '/scan?mode=single');
    expect(AppRoutes.confirm(), '/confirm');
    expect(
      AppRoutes.confirm(itemIds: [1, 2], index: 1),
      '/confirm?ids=1,2&index=1',
    );
    expect(
      AppRoutes.catalogSearch(query: 'Sol Ring'),
      '/catalog/search?q=Sol+Ring',
    );
    expect(AppRoutes.deck(3), '/decks/3');
    expect(AppRoutes.price(7), '/price/7');
    expect(AppRoutes.listingsPublish(), '/listings/publish?strategy=market');
  });
}
