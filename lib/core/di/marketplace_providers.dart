// OWNER: WP-E (CardTrader, Cardmarket, annunci, vendite).
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/marketplace/application/listing_planner.dart';
import '../../features/marketplace/application/listing_publisher.dart';
import '../../features/marketplace/application/marketplace_ui_providers.dart';
import '../../features/marketplace/application/order_sync_service.dart';
import '../../features/marketplace/data/cardmarket_csv_exporter.dart';
import '../../features/marketplace/data/cardtrader_client_impl.dart';
import '../../features/marketplace/data/drift_marketplace_repositories.dart';
import '../../features/marketplace/data/marketplace_dao.dart';
import '../contracts/contracts.dart';
import 'core_providers.dart';
import 'deck_providers.dart';
import 'inventory_providers.dart';
import 'pricing_providers.dart';

/// DAO delle tabelle `listings`, `sale_events`, `card_trader_blueprints`.
final marketplaceDaoProvider = Provider<MarketplaceDao>(
  (ref) => MarketplaceDao(ref.watch(appDatabaseProvider)),
);

final cardTraderClientProvider = Provider<CardTraderClient>(
  (ref) => CardTraderApiClient(
    secureStore: ref.watch(secureStoreProvider),
    dao: ref.watch(marketplaceDaoProvider),
    clock: ref.watch(clockProvider),
  ),
);

final cardmarketExporterProvider = Provider<CardmarketExporter>(
  (ref) => CardmarketCsvExporter(clock: ref.watch(clockProvider)),
);

final listingPlannerProvider = Provider<ListingPlanner>(
  (ref) => ReactiveListingPlanner(
    inventory: ref.watch(inventoryRepositoryProvider),
    prices: ref.watch(priceServiceProvider),
    decks: ref.watch(deckRepositoryProvider),
    fees: ref.watch(feeCalculatorProvider),
  ),
);

final listingRepositoryProvider = Provider<ListingRepository>(
  (ref) => DriftListingRepository(
    ref.watch(marketplaceDaoProvider),
    clock: ref.watch(clockProvider),
  ),
);

final salesRepositoryProvider = Provider<SalesRepository>(
  (ref) => DriftSalesRepository(
    ref.watch(marketplaceDaoProvider),
    clock: ref.watch(clockProvider),
  ),
);

// --- Provider aggiuntivi di WP-E (non contratti) ---------------------------

/// Polling ordini CardTrader → vendite e to-do.
final orderSyncServiceProvider = Provider<OrderSyncService>(
  (ref) => OrderSyncService(
    client: ref.watch(cardTraderClientProvider),
    inventory: ref.watch(inventoryRepositoryProvider),
    listings: ref.watch(listingRepositoryProvider),
    sales: ref.watch(salesRepositoryProvider),
    settings: ref.watch(settingsStoreProvider),
    clock: ref.watch(clockProvider),
    blueprintOf: (scryfallId) async =>
        (await ref.read(marketplaceDaoProvider).blueprintFor(scryfallId))
            ?.blueprintId,
  ),
);

/// Polling periodico (ogni 15 minuti) finché qualcuno lo osserva.
final orderPollingProvider = Provider<OrderPolling>((ref) {
  final polling = OrderPolling(ref.watch(orderSyncServiceProvider))..start();
  ref.onDispose(polling.stop);
  return polling;
});

/// Pubblicazione CardTrader ed export Cardmarket dal piano annunci.
final listingPublisherProvider = Provider<ListingPublisher>(
  (ref) => ListingPublisher(
    client: ref.watch(cardTraderClientProvider),
    exporter: ref.watch(cardmarketExporterProvider),
    listings: ref.watch(listingRepositoryProvider),
    clock: ref.watch(clockProvider),
  ),
);

/// Condivisione dei file esportati (override nei test).
final fileSharerProvider = Provider<FileSharer>(
  (ref) => const SharePlusFileSharer(),
);
