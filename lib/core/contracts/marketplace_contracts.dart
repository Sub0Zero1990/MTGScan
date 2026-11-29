import '../domain/domain.dart';

/// Client CardTrader API v2 (token in [SecureStore]). Owner: **WP-E**.
abstract interface class CardTraderClient {
  /// `true` se c'è un token salvato.
  Future<bool> isConnected();

  /// Verifica un token con `/info` e, se valido, lo salva.
  Future<CardTraderAccount> connect(String token);

  Future<void> disconnect();

  /// `/info` con il token salvato.
  Future<CardTraderAccount> info();

  /// Prezzi correnti del marketplace CardTrader per una stampa
  /// (usato da WP-D come terza fonte). `null` se non disponibili.
  Future<PriceQuote?> marketQuote(
    CardPrint card, {
    bool foil = false,
    Condition condition = Condition.nearMint,
  });

  /// Dry-run: payload che verrebbe inviato, senza chiamare l'API.
  Future<ListingPreview> previewListings(List<ListingRequest> requests);

  /// Pubblica (create / bulk create products).
  Future<List<ListingResult>> publishListings(List<ListingRequest> requests);

  /// Ordini creati dopo [since] (polling vendite).
  Future<List<MarketplaceOrder>> ordersSince(DateTime since);
}

/// Export CSV per l'import dello stock su Cardmarket. Owner: **WP-E**.
abstract interface class CardmarketExporter {
  ExportFile exportStock(List<ListingRequest> requests);
}

/// Piano annunci (schermata Annunci, card "Pronte da vendere" in Home).
/// Applica strategia, prezzi personalizzati, protezione mazzi e lotto bulk.
/// Owner: **WP-E**.
abstract interface class ListingPlanner {
  Stream<SellPlan> watchPlan(PricingStrategy strategy);
}

/// Annunci salvati (tabella `listings`). Owner: **WP-E**.
abstract interface class ListingRepository {
  Stream<List<Listing>> watchListings({ListingStatus? status});

  Future<List<Listing>> listingsForItem(int inventoryItemId);

  Future<Listing> saveListing(Listing listing);

  Future<void> updateStatus(
    int listingId,
    ListingStatus status, {
    String? errorMessage,
  });
}

/// Vendite registrate (tabella `sale_events`). Owner: **WP-E**.
abstract interface class SalesRepository {
  Stream<List<SaleEvent>> watchSales({bool unresolvedOnly = false});

  Future<SaleEvent> recordSale(SaleEvent sale);

  /// "Rimossa dall'altro marketplace": chiude il to-do.
  Future<void> markResolved(int saleId);
}
