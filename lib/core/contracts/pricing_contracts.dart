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
  /// arrotondamenti configurati (letti da `SettingsStore`, quindi asincrono).
  /// `null` se non ci sono prezzi.
  Future<Money?> suggestedPrice(
    PriceSnapshot snapshot,
    PricingStrategy strategy,
  );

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
  ///
  /// `fee = max(arrotonda(gross × percentBp / 10000) + fixed, minFee)`, con
  /// arrotondamento half-up **sulla commissione** (non sul netto), poi
  /// `net = max(gross − fee, 0)`; con `gross = 0` la commissione è 0.
  /// Riproduce il mockup: 38,50 € → netto 35,40 € (CardTrader) e 36,05 €
  /// (Cardmarket) con [FeeTable.defaults].
  FeeEstimate estimate(FeeTable table, Marketplace marketplace, Money gross);
}
