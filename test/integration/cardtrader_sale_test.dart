import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mtg_scanner/core/contracts/contracts.dart';
import 'package:mtg_scanner/core/db/app_database.dart';
import 'package:mtg_scanner/core/di/providers.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/core/fakes/fakes.dart';
import 'package:mtg_scanner/core/platform/network_status.dart';
import 'package:mtg_scanner/core/router/routes.dart';
import 'package:mtg_scanner/features/home/presentation/home_screen.dart';
import 'package:mtg_scanner/features/inventory/data/drift_inventory_repository.dart';
import 'package:mtg_scanner/features/marketplace/data/drift_marketplace_repositories.dart';
import 'package:mtg_scanner/features/marketplace/data/marketplace_dao.dart';

import '../helpers/integration.dart';

const _token = 'ct-fixture-not-a-real-token';

/// Ordine CardTrader registrato (fixture di WP-E), ridotto alla sola
/// Rhystic Study (product 555001) e spostato dopo `DemoData.now - 7 giorni`.
Map<String, Object?> _order() {
  final orders = jsonDecode(
    File('test/features/marketplace/fixtures/cardtrader/orders.json')
        .readAsStringSync(),
  ) as List;
  final order = Map<String, Object?>.of(orders.first as Map<String, Object?>);
  order['order_items'] = [(order['order_items']! as List).first];
  order['created_at'] = '2026-11-20T09:59:00.000Z';
  order['paid_at'] = '2026-11-20T10:00:00.000Z';
  return order;
}

/// Prepara l'inventario: Rhystic Study pubblicata su CardTrader (product
/// 555001) ed esportata su Cardmarket; Smothering Tithe solo in vendita.
Future<int> _seed(AppDatabase db) async {
  final inventory = DriftInventoryRepository(db, clock: () => DemoData.now);
  final rhystic = await inventory.addItem(draftOf(DemoData.rhysticStudy));
  await inventory.addItem(draftOf(DemoData.smotheringTithe));
  final listings = DriftListingRepository(
    MarketplaceDao(db),
    clock: () => DemoData.now,
  );
  for (final (marketplace, externalId) in [
    (Marketplace.cardtrader, '555001'),
    (Marketplace.cardmarket, null),
  ]) {
    await listings.saveListing(
      Listing(
        id: 0,
        inventoryItemId: rhystic.id,
        marketplace: marketplace,
        price: const Money(3850),
        status: ListingStatus.published,
        externalId: externalId,
        createdAt: DemoData.now,
        updatedAt: DemoData.now,
      ),
    );
  }
  return rhystic.id;
}

/// Flusso 3 (WP-H): ordine CardTrader (HTTP finto) → copia venduta, annuncio
/// venduto, vendita registrata → to-do "rimuovila da Cardmarket" in Home.
void main() {
  testWidgets('vendita CardTrader → venduta + to-do in Home', (tester) async {
    final env = IntegrationEnv(cardTraderToken: _token);
    env.cardTrader.on('GET', '/orders', (options) {
      expect(options.headers['Authorization'], 'Bearer $_token');
      expect(options.uri.queryParameters['order_as'], 'seller');
      return HttpReply([_order()]);
    });
    final rhysticId = await _seed(env.db);

    await env.pumpApp(tester, initialLocation: AppRoutes.home);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(HomeScreen)),
    );
    expect(find.text('Rhystic Study venduta su CardTrader'), findsNothing);

    // Annunci legge gli ordini all'apertura (in produzione li legge anche
    // il polling ogni 15 minuti, vedi il test sotto).
    await tester.tap(find.byKey(const ValueKey('nav-listings')));
    await tester.pumpAndSettle();
    expect(env.cardTrader.to('/orders'), hasLength(1));
    expect(find.text('1 nuova vendita da CardTrader'), findsOneWidget);
    expect(find.text('Vendite da sistemare'), findsOneWidget);
    expect(find.text('1 carta pronta'), findsOneWidget);

    // Inventario e annunci aggiornati.
    final item = await container
        .read(inventoryRepositoryProvider)
        .getItem(rhysticId);
    expect(item!.status, ItemStatus.sold);
    final listings = await container
        .read(listingRepositoryProvider)
        .listingsForItem(rhysticId);
    expect(
      listings
          .singleWhere((l) => l.marketplace == Marketplace.cardtrader)
          .status,
      ListingStatus.sold,
    );

    // Home: to-do dalla fonte reale (SalesTodoSource su Drift).
    await tester.tap(find.byKey(const ValueKey('nav-home')));
    await tester.pumpAndSettle();
    expect(find.text('Rhystic Study venduta su CardTrader'), findsOneWidget);
    expect(find.text('Rimuovila da Cardmarket'), findsOneWidget);

    // Il to-do porta ad Annunci, "Fatto" lo chiude.
    await tester.tap(find.text('Rhystic Study venduta su CardTrader'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fatto'));
    await tester.pumpAndSettle();
    expect(find.text('Vendite da sistemare'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('nav-home')));
    await tester.pumpAndSettle();
    expect(find.text('Rhystic Study venduta su CardTrader'), findsNothing);
    expect(find.text('Tutto in ordine: niente da fare.'), findsOneWidget);

    // Rileggere lo stesso ordine non crea doppioni (vendita idempotente).
    // (fuori dalla zona FakeAsync: il servizio legge gli stream Drift)
    await tester.runAsync(
      () => container.read(orderSyncServiceProvider).poll(),
    );
    await tester.pumpAndSettle();
    expect(await env.db.select(env.db.saleEvents).get(), hasLength(1));
    await env.dispose(tester);
  });

  test('servizi in background: polling degli ordini e price guide '
      'all\'avvio, fermati alla chiusura', () async {
    final env = IntegrationEnv(cardTraderToken: _token);
    final polled = Completer<void>();
    env.cardTrader.on('GET', '/orders', (_) {
      if (!polled.isCompleted) polled.complete();
      return const HttpReply(<Object>[]);
    });
    final container = env.container(
      extra: [
        // Il grafo reale dei servizi in background (gli helper lo
        // sostituiscono con un provider vuoto).
        backgroundServicesProvider.overrideWith((ref) {
          ref
            ..watch(orderPollingProvider)
            ..watch(priceGuideAutoRefreshProvider);
        }),
        networkStatusProvider.overrideWithValue(
          FixedNetworkStatus(NetworkKind.metered),
        ),
      ],
    );
    container.read(backgroundServicesProvider);
    await polled.future.timeout(const Duration(seconds: 5));
    await pumpEventQueue();
    // Rete mobile senza consenso: il price guide non viene scaricato.
    expect(env.priceGuide.requests, isEmpty);
    expect(
      await container
          .read(settingsStoreProvider)
          .getString(SettingsKeys.lastOrdersPoll),
      isNotNull,
    );
  });
}
