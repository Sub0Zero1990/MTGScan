import 'package:mtg_scanner/core/di/providers.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/features/marketplace/application/listing_planner.dart';
import 'package:mtg_scanner/features/marketplace/application/listing_publisher.dart';
import 'package:mtg_scanner/features/marketplace/data/cardmarket_csv_exporter.dart';

import '../../fakes/fakes.dart';

/// Inventario del mockup p. 6: Rhystic Study, Smothering Tithe (EX, prezzo
/// personalizzato 24,90 €), Lightning Bolt ×3 IT, Cyclonic Rift nel mazzo
/// Atraxa e il lotto bulk (10 Grizzly Bears + 8 Shock).
List<InventoryItem> mockupInventory() {
  final keep = {1, 2, 3, 4, 15, 16};
  return [
    for (final i in DemoData.inventory)
      if (keep.contains(i.id))
        i.id == 2 ? i.copyWith(askingPrice: const Money(2490)) : i,
  ];
}

/// Condivisione finta: registra i file.
class RecordingFileSharer implements FileSharer {
  final List<ExportFile> shared = [];

  @override
  Future<void> share(ExportFile file, {String? subject}) async =>
      shared.add(file);
}

/// Override per le schermate di WP-E: planner **reale** sopra i fake delle
/// altre aree, nessun ordine nuovo, nessuna vendita aperta.
List<Override> marketplaceOverrides({
  List<InventoryItem>? inventory,
  FakeCardTraderClient? client,
  FakeSalesRepository? sales,
  FakeListingRepository? listings,
  FileSharer? sharer,
}) => [
  inventoryRepositoryProvider.overrideWith(
    (ref) => FakeInventoryRepository(
      items: inventory ?? mockupInventory(),
      clock: ref.watch(clockProvider),
    ),
  ),
  listingPlannerProvider.overrideWith(
    (ref) => ReactiveListingPlanner(
      inventory: ref.watch(inventoryRepositoryProvider),
      prices: ref.watch(priceServiceProvider),
      decks: ref.watch(deckRepositoryProvider),
      fees: ref.watch(feeCalculatorProvider),
    ),
  ),
  cardTraderClientProvider.overrideWith(
    (ref) => client ?? FakeCardTraderClient(orders: const []),
  ),
  salesRepositoryProvider.overrideWith(
    (ref) => sales ?? FakeSalesRepository(sales: const []),
  ),
  listingRepositoryProvider.overrideWith(
    (ref) => listings ?? FakeListingRepository(),
  ),
  cardmarketExporterProvider.overrideWith(
    (ref) => CardmarketCsvExporter(clock: ref.watch(clockProvider)),
  ),
  fileSharerProvider.overrideWithValue(sharer ?? RecordingFileSharer()),
];
