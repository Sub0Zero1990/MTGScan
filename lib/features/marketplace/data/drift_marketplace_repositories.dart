import 'package:drift/drift.dart' show Value;

import '../../../core/contracts/contracts.dart';
import '../../../core/db/app_database.dart';
import '../../../core/domain/domain.dart';
import 'marketplace_dao.dart';

/// [ListingRepository] su Drift (tabella `listings`).
class DriftListingRepository implements ListingRepository {
  DriftListingRepository(this._dao, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final MarketplaceDao _dao;
  final DateTime Function() _clock;

  static Listing _fromRow(ListingRow r) => Listing(
    id: r.id,
    inventoryItemId: r.inventoryItemId,
    marketplace: r.marketplace,
    price: r.price,
    quantity: r.quantity,
    status: r.status,
    externalId: r.externalId,
    errorMessage: r.errorMessage,
    createdAt: r.createdAt,
    updatedAt: r.updatedAt,
  );

  @override
  Stream<List<Listing>> watchListings({ListingStatus? status}) => _dao
      .watchListings(status: status)
      .map((rows) => rows.map(_fromRow).toList());

  @override
  Future<List<Listing>> listingsForItem(int inventoryItemId) async =>
      (await _dao.listingsForItem(inventoryItemId)).map(_fromRow).toList();

  /// Annunci con un dato id esterno (match ordini → annunci).
  Future<List<Listing>> listingsByExternalId(
    Marketplace marketplace,
    String externalId,
  ) async => (await _dao.listingsByExternalId(
    marketplace,
    externalId,
  )).map(_fromRow).toList();

  @override
  Future<Listing> saveListing(Listing listing) async {
    if (listing.id == 0) {
      final id = await _dao.insertListing(
        ListingsCompanion.insert(
          inventoryItemId: listing.inventoryItemId,
          marketplace: listing.marketplace,
          price: listing.price,
          quantity: Value(listing.quantity),
          status: listing.status,
          externalId: Value(listing.externalId),
          errorMessage: Value(listing.errorMessage),
          createdAt: listing.createdAt,
          updatedAt: listing.updatedAt,
        ),
      );
      return listing.copyWith(id: id);
    }
    final existing = await _dao.listingById(listing.id);
    if (existing == null) {
      throw StateError('Annuncio ${listing.id} inesistente');
    }
    await _dao.replaceListing(
      ListingsCompanion(
        id: Value(listing.id),
        inventoryItemId: Value(listing.inventoryItemId),
        marketplace: Value(listing.marketplace),
        price: Value(listing.price),
        quantity: Value(listing.quantity),
        status: Value(listing.status),
        externalId: Value(listing.externalId),
        payloadJson: Value(existing.payloadJson),
        errorMessage: Value(listing.errorMessage),
        createdAt: Value(listing.createdAt),
        updatedAt: Value(listing.updatedAt),
      ),
    );
    return listing;
  }

  @override
  Future<void> updateStatus(
    int listingId,
    ListingStatus status, {
    String? errorMessage,
  }) => _dao.updateListingStatus(listingId, status, errorMessage, _clock());
}

/// [SalesRepository] su Drift (tabella `sale_events`).
///
/// [recordSale] è **idempotente** su (`marketplace`, `externalOrderId`,
/// `cardName`): se la vendita è già registrata restituisce quella esistente
/// (il polling degli ordini può rileggere lo stesso ordine).
class DriftSalesRepository implements SalesRepository {
  DriftSalesRepository(this._dao, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final MarketplaceDao _dao;
  final DateTime Function() _clock;

  static SaleEvent _fromRow(SaleEventRow r) => SaleEvent(
    id: r.id,
    marketplace: r.marketplace,
    externalOrderId: r.externalOrderId,
    inventoryItemId: r.inventoryItemId,
    cardName: r.cardName,
    quantity: r.quantity,
    unitPrice: r.unitPrice,
    soldAt: r.soldAt,
    resolved: r.resolved,
  );

  @override
  Stream<List<SaleEvent>> watchSales({bool unresolvedOnly = false}) => _dao
      .watchSales(unresolvedOnly: unresolvedOnly)
      .map((rows) => rows.map(_fromRow).toList());

  /// Vendita già registrata per un ordine, se esiste.
  Future<SaleEvent?> findSale(
    Marketplace marketplace,
    String externalOrderId,
    String cardName,
  ) async {
    final row = await _dao.findSale(marketplace, externalOrderId, cardName);
    return row == null ? null : _fromRow(row);
  }

  /// Controllo e inserimento nella stessa transazione: due chiamate
  /// concorrenti per la stessa vendita non creano due righe.
  @override
  Future<SaleEvent> recordSale(SaleEvent sale) =>
      _dao.transaction(() => _recordSale(sale));

  Future<SaleEvent> _recordSale(SaleEvent sale) async {
    final orderId = sale.externalOrderId;
    if (orderId != null) {
      final existing = await findSale(sale.marketplace, orderId, sale.cardName);
      if (existing != null) return existing;
    }
    final id = await _dao.insertSale(
      SaleEventsCompanion.insert(
        marketplace: sale.marketplace,
        externalOrderId: Value(orderId),
        inventoryItemId: Value(sale.inventoryItemId),
        cardName: sale.cardName,
        quantity: Value(sale.quantity),
        unitPrice: Value(sale.unitPrice),
        soldAt: sale.soldAt,
        resolved: Value(sale.resolved),
        resolvedAt: Value(sale.resolved ? _clock() : null),
      ),
    );
    return _fromRow(await _dao.saleById(id));
  }

  @override
  Future<void> markResolved(int saleId) => _dao.resolveSale(saleId, _clock());
}
