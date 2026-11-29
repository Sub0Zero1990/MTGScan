import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mtg_scanner/app.dart';
import 'package:mtg_scanner/core/di/providers.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/core/router/app_router.dart';
import 'package:mtg_scanner/core/router/app_shell.dart';
import 'package:mtg_scanner/core/router/routes.dart';
import 'package:mtg_scanner/features/ai/presentation/deck_idea_detail_screen.dart';
import 'package:mtg_scanner/features/ai/presentation/deck_ideas_screen.dart';
import 'package:mtg_scanner/features/ai/presentation/openrouter_connect_screen.dart';
import 'package:mtg_scanner/features/catalog/presentation/card_search_screen.dart';
import 'package:mtg_scanner/features/decks/presentation/deck_detail_screen.dart';
import 'package:mtg_scanner/features/decks/presentation/deck_import_screen.dart';
import 'package:mtg_scanner/features/decks/presentation/decks_screen.dart';
import 'package:mtg_scanner/features/home/presentation/home_screen.dart';
import 'package:mtg_scanner/features/inventory/presentation/backup_screen.dart';
import 'package:mtg_scanner/features/inventory/presentation/inventory_item_screen.dart';
import 'package:mtg_scanner/features/inventory/presentation/inventory_screen.dart';
import 'package:mtg_scanner/features/inventory/presentation/locations_screen.dart';
import 'package:mtg_scanner/features/marketplace/presentation/bulk_lot_screen.dart';
import 'package:mtg_scanner/features/marketplace/presentation/cardtrader_connect_screen.dart';
import 'package:mtg_scanner/features/marketplace/presentation/listings_screen.dart';
import 'package:mtg_scanner/features/marketplace/presentation/publish_preview_screen.dart';
import 'package:mtg_scanner/features/pricing/presentation/fee_settings_screen.dart';
import 'package:mtg_scanner/features/pricing/presentation/price_screen.dart';
import 'package:mtg_scanner/features/scanner/presentation/confirm_card_screen.dart';
import 'package:mtg_scanner/features/scanner/presentation/scanner_screen.dart';
import 'package:mtg_scanner/features/settings/presentation/settings_screen.dart';

import '../fakes/fakes.dart';

GoRouter _router(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(MtgScannerApp)))
        .read(appRouterProvider);

T _top<T extends Widget>(WidgetTester tester) =>
    tester.widget<T>(find.byType(T).last);

void main() {
  /// Ogni route → classe della schermata e verifica dei parametri.
  final cases = <String, void Function(WidgetTester)>{
    AppRoutes.home: (t) => _top<HomeScreen>(t),
    AppRoutes.inventory: (t) => _top<InventoryScreen>(t),
    AppRoutes.inventoryItem(7): (t) =>
        expect(_top<InventoryItemScreen>(t).itemId, 7),
    AppRoutes.listings: (t) => _top<ListingsScreen>(t),
    AppRoutes.listingsBulk: (t) => _top<BulkLotScreen>(t),
    AppRoutes.listingsPublish(PricingStrategy.quick): (t) =>
        expect(_top<PublishPreviewScreen>(t).strategy, PricingStrategy.quick),
    '/listings/publish?strategy=boh': (t) =>
        expect(_top<PublishPreviewScreen>(t).strategy, PricingStrategy.market),
    AppRoutes.decks: (t) => _top<DecksScreen>(t),
    AppRoutes.deck(3): (t) => expect(_top<DeckDetailScreen>(t).deckId, 3),
    AppRoutes.deckImportPath: (t) =>
        expect(_top<DeckImportScreen>(t).initialText, isNull),
    AppRoutes.deckImport('1 Sol Ring\n4 Fire // Ice & co'): (t) => expect(
      _top<DeckImportScreen>(t).initialText,
      '1 Sol Ring\n4 Fire // Ice & co',
    ),
    AppRoutes.scan(ScanMode.lot): (t) =>
        expect(_top<ScannerScreen>(t).initialMode, ScanMode.lot),
    AppRoutes.scanPath: (t) =>
        expect(_top<ScannerScreen>(t).initialMode, ScanMode.single),
    AppRoutes.confirm(): (t) {
      final s = _top<ConfirmCardScreen>(t);
      expect(s.itemIds, isNull);
      expect(s.initialIndex, 0);
    },
    AppRoutes.confirm(itemIds: [13, 14], index: 1): (t) {
      final s = _top<ConfirmCardScreen>(t);
      expect(s.itemIds, [13, 14]);
      expect(s.initialIndex, 1);
    },
    AppRoutes.catalogSearch(query: 'Urza’s Saga & co', select: true): (t) {
      final s = _top<CardSearchScreen>(t);
      expect(s.initialQuery, 'Urza’s Saga & co');
      expect(s.selectMode, isTrue);
    },
    AppRoutes.catalogSearch(): (t) =>
        expect(_top<CardSearchScreen>(t).selectMode, isFalse),
    AppRoutes.price(5): (t) => expect(_top<PriceScreen>(t).itemId, 5),
    AppRoutes.aiIdeas: (t) => _top<DeckIdeasScreen>(t),
    AppRoutes.aiIdea('demo idea/1'): (t) =>
        expect(_top<DeckIdeaDetailScreen>(t).ideaId, 'demo idea/1'),
    AppRoutes.aiConnect: (t) => _top<OpenRouterConnectScreen>(t),
    AppRoutes.settings: (t) => _top<SettingsScreen>(t),
    AppRoutes.settingsCardTrader: (t) => _top<CardTraderConnectScreen>(t),
    AppRoutes.settingsFees: (t) => _top<FeeSettingsScreen>(t),
    AppRoutes.settingsLocations: (t) =>
        expect(_top<LocationsScreen>(t).selectMode, isFalse),
    AppRoutes.settingsLocationsPicker: (t) =>
        expect(_top<LocationsScreen>(t).selectMode, isTrue),
    AppRoutes.settingsBackup: (t) => _top<BackupScreen>(t),
  };

  for (final MapEntry(key: location, value: check) in cases.entries) {
    testWidgets('route $location', (tester) async {
      await pumpTestApp(tester, initialLocation: location);
      expect(tester.takeException(), isNull);
      check(tester);
      final isTab = {
        AppRoutes.home,
        AppRoutes.inventory,
        AppRoutes.listings,
        AppRoutes.decks,
      }.contains(Uri.parse(location).path);
      // Le schermate non-tab si aprono sopra la shell, senza barra.
      expect(
        find.byType(AppBottomNav).hitTestable(),
        isTab ? findsOneWidget : findsNothing,
        reason: location,
      );
    });
  }

  testWidgets('push da un tab e ritorno con il risultato (selettori)', (
    tester,
  ) async {
    await pumpTestApp(tester, initialLocation: AppRoutes.inventory);
    final router = _router(tester);
    final result = router.push<StorageLocation>(
      AppRoutes.settingsLocationsPicker,
    );
    await tester.pumpAndSettle();
    expect(find.byType(LocationsScreen), findsOneWidget);
    router.pop(DemoData.binder2);
    await tester.pumpAndSettle();
    expect(await result, DemoData.binder2);
    expect(router.state.uri.path, AppRoutes.inventory);
    expect(find.byType(AppBottomNav), findsOneWidget);

    final card = router.push<CardPrint>(AppRoutes.catalogSearch(select: true));
    await tester.pumpAndSettle();
    router.pop(DemoData.rhysticStudy);
    await tester.pumpAndSettle();
    expect(await card, DemoData.rhysticStudy);
  });

  testWidgets('i tab conservano il proprio stack (StatefulShellRoute)', (
    tester,
  ) async {
    await pumpTestApp(tester);
    final router = _router(tester);
    router.go(AppRoutes.deck(DemoData.atraxaDeckId));
    await tester.pumpAndSettle();
    expect(find.byType(DeckDetailScreen), findsOneWidget);
    router.pop();
    await tester.pumpAndSettle();
    expect(router.state.uri.path, AppRoutes.decks);
    await tester.tap(find.byKey(const ValueKey('nav-home')));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, AppRoutes.home);
    await tester.tap(find.byKey(const ValueKey('nav-decks')));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, AppRoutes.decks);
  });

  test('più router nello stesso processo: navigator key distinte', () {
    final a = buildAppRouter();
    final b = buildAppRouter();
    addTearDown(a.dispose);
    addTearDown(b.dispose);
    expect(
      identical(a.routerDelegate.navigatorKey, b.routerDelegate.navigatorKey),
      isFalse,
    );
  });

  testWidgets('Impostazioni: lo stato CardTrader si aggiorna al ritorno', (
    tester,
  ) async {
    final ct = FakeCardTraderClient(connected: false);
    await pumpTestApp(
      tester,
      initialLocation: AppRoutes.settings,
      overrides: [cardTraderClientProvider.overrideWithValue(ct)],
    );
    expect(find.text('Non collegato'), findsNWidgets(1));
    await tester.tap(find.text('CardTrader'));
    await tester.pumpAndSettle();
    expect(find.byType(CardTraderConnectScreen), findsOneWidget);
    await ct.connect('token');
    _router(tester).pop();
    await tester.pumpAndSettle();
    expect(find.byType(SettingsScreen), findsOneWidget);
    // CardTrader e OpenRouter (fake: collegato) ora risultano collegati.
    expect(find.text('Non collegato'), findsNothing);
  });
}
