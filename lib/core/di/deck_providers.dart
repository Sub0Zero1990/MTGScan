// OWNER: WP-F (mazzi).
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../contracts/contracts.dart';
import '../fakes/fakes.dart';
import 'catalog_providers.dart';
import 'core_providers.dart';
import 'inventory_providers.dart';
import 'pricing_providers.dart';

final deckRepositoryProvider = Provider<DeckRepository>(
  (ref) => FakeDeckRepository(clock: ref.watch(clockProvider)),
);

final deckCompletionServiceProvider = Provider<DeckCompletionService>(
  (ref) => FakeDeckCompletionService(
    decks: ref.watch(deckRepositoryProvider),
    inventory: ref.watch(inventoryRepositoryProvider),
    catalog: ref.watch(catalogRepositoryProvider),
    prices: ref.watch(priceServiceProvider),
  ),
);

final deckImporterProvider = Provider<DeckImporter>(
  (ref) => FakeDeckImporter(),
);
