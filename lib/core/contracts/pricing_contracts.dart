import '../domain/domain.dart';

/// Prezzi aggregati da più fonti. Owner: **WP-D**.
abstract interface class PriceService {
  /// Prezzi di una copia (stampa + foil + condizione) già corretti con il
  /// moltiplicatore di condizione. Usa la cache `price_quotes`.
  Future<PriceSnapshot> snapshot(
    CardPrint card, {
    bool foil = false,
    Condition condition = Condition.nearMint,
  });

  /// Versione batch (chiave = [InventoryItem.id]).
  Future<Map<int, PriceSnapshot>> snapshotsForItems(List<InventoryItem> items);

  /// Quotazioni grezze per fonte.
  Future<List<PriceQuote>> quotes(CardPrint card, {bool foil = false});

  /// Prezzo suggerito per una strategia (Rapida/Mercato/Massimo), con gli
  /// arrotondamenti configurati. `null` se non ci sono prezzi.
  Money? suggestedPrice(PriceSnapshot snapshot, PricingStrategy strategy);

  Stream<ConditionMultipliers> watchConditionMultipliers();

  Future<void> saveConditionMultipliers(ConditionMultipliers multipliers);

  /// Scarica il price guide Cardmarket (una volta al giorno se non [force]).
  Future<void> refreshPriceGuide({bool force = false});
}

/// Commissioni dei marketplace. Owner: **WP-D**.
abstract interface class FeeCalculator {
  Stream<FeeTable> watchTable();

  Future<FeeTable> currentTable();

  Future<void> saveTable(FeeTable table);

  /// Calcolo puro: commissione e netto per un incasso lordo.
  FeeEstimate estimate(FeeTable table, Marketplace marketplace, Money gross);
}
