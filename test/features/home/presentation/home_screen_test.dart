import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mtg_scanner/app.dart';
import 'package:mtg_scanner/core/contracts/contracts.dart';
import 'package:mtg_scanner/core/di/providers.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/core/router/app_router.dart';
import 'package:mtg_scanner/core/router/routes.dart';
import 'package:mtg_scanner/features/home/application/home_controllers.dart';
import 'package:mtg_scanner/features/settings/presentation/settings_screen.dart';

import '../../../fakes/fakes.dart';

GoRouter _router(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(MtgScannerApp)))
        .read(appRouterProvider);

ProviderContainer _container(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(MtgScannerApp)));

String _text(WidgetTester tester, Key key) =>
    tester.widget<Text>(find.byKey(key)).data!;

/// Piano calcolato fuori dal FakeAsync dei widget test.
Future<SellPlan> _plan(WidgetTester tester, PricingStrategy strategy) async =>
    (await tester.runAsync(
      () =>
          _container(tester)
              .read(listingPlannerProvider)
              .watchPlan(strategy)
              .first,
    ))!;

void main() {
  testWidgets('saluto, card "Pronte da vendere" dal piano annunci, contatori', (
    tester,
  ) async {
    usePhoneSurface(tester);
    await pumpTestApp(tester, initialLocation: AppRoutes.home);
    expect(find.text('Ciao Davide'), findsOneWidget);
    expect(find.text('La tua collezione'), findsOneWidget);

    final plan = await _plan(tester, PricingStrategy.market);
    // Card gialla: solo le copie singole (il lotto bulk è a parte).
    expect(
      _text(tester, const ValueKey('home-ready-total')),
      plan.singlesTotal.format(),
    );
    expect(
      find.text('${plan.singlesCount} carte con prezzo suggerito'),
      findsOneWidget,
    );
    expect(plan.bulkCount, greaterThan(0));
    expect(
      _text(tester, const ValueKey('home-bulk-count')),
      'Lotto bulk: ${plan.bulkCount} carte',
    );

    String stat(ItemStatus s) => tester
        .widget<Text>(
          find
              .descendant(
                of: find.byKey(ValueKey('home-stat-${s.name}')),
                matching: find.byType(Text),
              )
              .first,
        )
        .data!;
    // Decisione del product owner: "Da vendere" conta la stessa cosa della
    // card gialla (copie singole pronte, senza bulk e al netto delle copie
    // trattenute per i mazzi). Demo: 1 da tenere, 9 in mazzo (Goblin Guide
    // ×4 incluso).
    expect(stat(ItemStatus.toSell), '${plan.singlesCount}');
    expect(stat(ItemStatus.toKeep), '1');
    expect(stat(ItemStatus.inDeck), '9');
  });

  testWidgets('la card segue la strategia di prezzo scelta', (tester) async {
    usePhoneSurface(tester);
    final settings = FakeSettingsStore({
      SettingsKeys.userName: 'Davide',
      SettingsKeys.defaultPricingStrategy: PricingStrategy.max.name,
    });
    await pumpTestApp(
      tester,
      initialLocation: AppRoutes.home,
      overrides: [settingsStoreProvider.overrideWithValue(settings)],
    );
    final market = await _plan(tester, PricingStrategy.market);
    final max = await _plan(tester, PricingStrategy.max);
    expect(max.singlesTotal > market.singlesTotal, isTrue);
    expect(
      _text(tester, const ValueKey('home-ready-total')),
      max.singlesTotal.format(),
    );

    await tester.runAsync(
      () => settings.setString(
        SettingsKeys.defaultPricingStrategy,
        PricingStrategy.market.name,
      ),
    );
    await tester.pumpAndSettle();
    expect(
      _text(tester, const ValueKey('home-ready-total')),
      market.singlesTotal.format(),
    );
    expect(parseStrategy('boh'), PricingStrategy.market);
  });

  testWidgets('"Da fare" da todoItemsProvider e navigazione', (tester) async {
    usePhoneSurface(tester);
    await pumpTestApp(tester, initialLocation: AppRoutes.home);
    expect(find.text('Da fare'), findsOneWidget);
    expect(find.text('12 carte da confermare'), findsOneWidget);
    expect(find.text('Sol Ring venduta su CardTrader'), findsOneWidget);
    expect(find.text('Rimuovila da Cardmarket'), findsOneWidget);
    expect(find.text('Atraxa Superfriends'), findsOneWidget);

    // Vendita → tab Annunci (go).
    await tester.tap(find.text('Sol Ring venduta su CardTrader'));
    await tester.pumpAndSettle();
    expect(_router(tester).state.uri.path, AppRoutes.listings);

    await tester.tap(find.byKey(const ValueKey('nav-home')));
    await tester.pumpAndSettle();
    // Mazzo → dettaglio sopra la Home (push), indietro torna alla Home.
    await tester.tap(find.text('Atraxa Superfriends'));
    await tester.pumpAndSettle();
    expect(
      _router(tester).state.uri.path,
      AppRoutes.deck(DemoData.atraxaDeckId),
    );
    _router(tester).pop();
    await tester.pumpAndSettle();
    expect(_router(tester).state.uri.path, AppRoutes.home);

    // Conferma → schermata a tutto schermo.
    await tester.tap(find.text('12 carte da confermare'));
    await tester.pumpAndSettle();
    expect(_router(tester).state.uri.path, AppRoutes.confirmPath);
  });

  testWidgets('"Da fare" vuoto', (tester) async {
    usePhoneSurface(tester);
    await pumpTestApp(
      tester,
      initialLocation: AppRoutes.home,
      overrides: [todoItemsProvider.overrideWithValue(const AsyncData([]))],
    );
    expect(find.text('Tutto in ordine: niente da fare.'), findsOneWidget);
  });

  testWidgets('"Rivedi e pubblica" apre Annunci, l\'icona le Impostazioni', (
    tester,
  ) async {
    usePhoneSurface(tester);
    await pumpTestApp(tester, initialLocation: AppRoutes.home);
    await tester.tap(find.byKey(const ValueKey('home-settings')));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsScreen), findsOneWidget);
    _router(tester).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('home-review-publish')));
    await tester.pumpAndSettle();
    expect(_router(tester).state.uri.path, AppRoutes.listings);
  });

  testWidgets('contatori reattivi all\'inventario', (tester) async {
    usePhoneSurface(tester);
    final inventory = FakeInventoryRepository.empty(clock: () => DemoData.now);
    await pumpTestApp(
      tester,
      initialLocation: AppRoutes.home,
      overrides: [inventoryRepositoryProvider.overrideWithValue(inventory)],
    );
    expect(find.textContaining('La collezione è vuota'), findsOneWidget);
    await tester.runAsync(
      () => inventory.addItem(
        InventoryItemDraft(
          cardPrint: DemoData.rhysticStudy,
          language: CardLanguage.en,
          status: ItemStatus.toSell,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('La collezione è vuota'), findsNothing);
    expect(_text(tester, const ValueKey('home-ready-total')), '38,50 €');
    expect(find.text('1 carta con prezzo suggerito'), findsOneWidget);
  });

  testWidgets('saluto senza nome', (tester) async {
    usePhoneSurface(tester);
    await pumpTestApp(
      tester,
      initialLocation: AppRoutes.home,
      overrides: [settingsStoreProvider.overrideWithValue(FakeSettingsStore())],
    );
    expect(find.text('Ciao'), findsOneWidget);
  });
}
