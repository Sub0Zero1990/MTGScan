// OWNER: WP-E (CardTrader, Cardmarket, annunci, vendite).
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../contracts/contracts.dart';
import '../fakes/fakes.dart';
import 'deck_providers.dart';
import 'inventory_providers.dart';
import 'pricing_providers.dart';

final cardTraderClientProvider = Provider<CardTraderClient>(
  (ref) => FakeCardTraderClient(),
);

final cardmarketExporterProvider = Provider<CardmarketExporter>(
  (ref) => FakeCardmarketExporter(),
);

final listingPlannerProvider = Provider<ListingPlanner>(
  (ref) => FakeListingPlanner(
    inventory: ref.watch(inventoryRepositoryProvider),
    prices: ref.watch(priceServiceProvider),
    decks: ref.watch(deckRepositoryProvider),
    fees: ref.watch(feeCalculatorProvider),
  ),
);

final listingRepositoryProvider = Provider<ListingRepository>(
  (ref) => FakeListingRepository(),
);

final salesRepositoryProvider = Provider<SalesRepository>(
  (ref) => FakeSalesRepository(),
);
