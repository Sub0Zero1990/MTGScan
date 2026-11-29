import 'package:drift/drift.dart';

import '../../../core/db/app_database.dart';
import '../../../core/domain/domain.dart';

part 'marketplace_dao.g.dart';

/// Accesso alle tabelle di WP-E: `listings`, `sale_events`,
/// `card_trader_blueprints`.
@DriftAccessor(tables: [Listings, SaleEvents, CardTraderBlueprints])
class MarketplaceDao extends DatabaseAccessor<AppDatabase>
    with _$MarketplaceDaoMixin {
  MarketplaceDao(super.attachedDatabase);

  // ------------------------------------------------------------ listings

  Stream<List<ListingRow>> watchListings({ListingStatus? status}) {
    final q = select(listings)..orderBy([(t) => OrderingTerm.asc(t.id)]);
    if (status != null) q.where((t) => t.status.equalsValue(status));
    return q.watch();
  }

  Future<List<ListingRow>> listingsForItem(int inventoryItemId) =>
      (select(listings)
            ..where((t) => t.inventoryItemId.equals(inventoryItemId))
            ..orderBy([(t) => OrderingTerm.asc(t.id)]))
          .get();

  Future<ListingRow?> listingById(int id) =>
      (select(listings)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<List<ListingRow>> listingsByExternalId(
    Marketplace marketplace,
    String externalId,
  ) =>
      (select(listings)..where(
            (t) =>
                t.marketplace.equalsValue(marketplace) &
                t.externalId.equals(externalId),
          ))
          .get();

  Future<int> insertListing(ListingsCompanion row) =>
      into(listings).insert(row);

  Future<void> replaceListing(ListingsCompanion row) =>
      update(listings).replace(row);

  Future<void> updateListingStatus(
    int id,
    ListingStatus status,
    String? errorMessage,
    DateTime updatedAt,
  ) => (update(listings)..where((t) => t.id.equals(id))).write(
    ListingsCompanion(
      status: Value(status),
      errorMessage: Value(errorMessage),
      updatedAt: Value(updatedAt),
    ),
  );

  // ---------------------------------------------------------------- vendite

  Stream<List<SaleEventRow>> watchSales({bool unresolvedOnly = false}) {
    final q = select(saleEvents)
      ..orderBy([
        (t) => OrderingTerm.desc(t.soldAt),
        (t) => OrderingTerm.desc(t.id),
      ]);
    if (unresolvedOnly) q.where((t) => t.resolved.equals(false));
    return q.watch();
  }

  /// Vendita già registrata per (`marketplace`, `external_order_id`,
  /// `card_name`): chiave d'idempotenza del polling ordini.
  Future<SaleEventRow?> findSale(
    Marketplace marketplace,
    String externalOrderId,
    String cardName,
  ) =>
      (select(saleEvents)
            ..where(
              (t) =>
                  t.marketplace.equalsValue(marketplace) &
                  t.externalOrderId.equals(externalOrderId) &
                  t.cardName.equals(cardName),
            )
            ..limit(1))
          .getSingleOrNull();

  Future<SaleEventRow> saleById(int id) =>
      (select(saleEvents)..where((t) => t.id.equals(id))).getSingle();

  Future<int> insertSale(SaleEventsCompanion row) =>
      into(saleEvents).insert(row);

  Future<void> resolveSale(int id, DateTime at) =>
      (update(saleEvents)..where((t) => t.id.equals(id))).write(
        SaleEventsCompanion(resolved: const Value(true), resolvedAt: Value(at)),
      );

  // ------------------------------------------------------------ blueprint

  Future<CardTraderBlueprintRow?> blueprintFor(String scryfallId) => (select(
    cardTraderBlueprints,
  )..where((t) => t.scryfallId.equals(scryfallId))).getSingleOrNull();

  Future<void> upsertBlueprints(List<CardTraderBlueprintsCompanion> rows) =>
      batch((b) => b.insertAllOnConflictUpdate(cardTraderBlueprints, rows));
}
