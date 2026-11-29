import 'dart:async';

import '../contracts/contracts.dart';
import '../domain/domain.dart';
import '../utils/streams.dart';

/// Prezzi finti derivati da `CardPrint.priceEur`:
/// trend = prezzo Scryfall, più basso = 93,5%, media recente = 98,2%
/// (38,50 → 36,00 / 37,81 ≈ mockup); per marketplace: Cardmarket = trend,
/// CardTrader = trend + 4%.
class FakePriceService implements PriceService {
  FakePriceService({
    ConditionMultipliers? multipliers,
    DateTime Function()? clock,
  }) : _multipliers = ValueStore(multipliers ?? const ConditionMultipliers()),
       _clock = clock ?? DateTime.now;

  final ValueStore<ConditionMultipliers> _multipliers;
  final DateTime Function() _clock;

  @override
  Future<PriceSnapshot> snapshot(
    CardPrint card, {
    bool foil = false,
    Condition condition = Condition.nearMint,
  }) async {
    final base = card.scryfallPrice(foil: foil);
    final now = _clock();
    if (base == null) {
      return PriceSnapshot(
        scryfallId: card.scryfallId,
        foil: foil,
        condition: condition,
        fetchedAt: now,
      );
    }
    final m = _multipliers.value;
    final trend = m.apply(base, condition);
    final low = m.apply(base.applyBasisPoints(9350), condition);
    final avg = m.apply(base.applyBasisPoints(9820), condition);
    return PriceSnapshot(
      scryfallId: card.scryfallId,
      foil: foil,
      condition: condition,
      low: low,
      trend: trend,
      avgRecent: avg,
      marketplacePrices: {
        Marketplace.cardmarket: trend,
        Marketplace.cardtrader: m.apply(
          base.applyBasisPoints(10400),
          condition,
        ),
      },
      quotes: [
        PriceQuote(
          source: PriceSource.scryfall,
          scryfallId: card.scryfallId,
          foil: foil,
          trend: base,
          fetchedAt: now,
        ),
      ],
      fetchedAt: now,
    );
  }

  @override
  Future<Map<int, PriceSnapshot>> snapshotsForItems(
    List<InventoryItem> items,
  ) async => {
    for (final i in items)
      i.id: await snapshot(i.cardPrint, foil: i.foil, condition: i.condition),
  };

  @override
  Future<List<PriceQuote>> quotes(CardPrint card, {bool foil = false}) async =>
      (await snapshot(card, foil: foil)).quotes;

  @override
  Future<Money?> suggestedPrice(
    PriceSnapshot snapshot,
    PricingStrategy strategy,
  ) async {
    final trend = snapshot.trend ?? snapshot.reference;
    if (trend == null) return null;
    return switch (strategy) {
      PricingStrategy.quick => (snapshot.low ?? trend).applyBasisPoints(9800),
      PricingStrategy.market => trend,
      PricingStrategy.max => trend.applyBasisPoints(11000),
    };
  }

  @override
  Stream<ConditionMultipliers> watchConditionMultipliers() =>
      _multipliers.watch();

  @override
  Future<void> saveConditionMultipliers(
    ConditionMultipliers multipliers,
  ) async {
    _multipliers.value = multipliers;
  }

  @override
  Future<void> refreshPriceGuide({bool force = false}) async {}
}

/// Calcolo commissioni sulla tabella in memoria.
/// `fee = max(gross × percentBp / 10000 + fixed, minFee)`, netto >= 0.
class FakeFeeCalculator implements FeeCalculator {
  FakeFeeCalculator({FeeTable table = FeeTable.defaults})
    : _table = ValueStore(table);

  final ValueStore<FeeTable> _table;

  @override
  Stream<FeeTable> watchTable() => _table.watch();

  @override
  Future<FeeTable> currentTable() async => _table.value;

  @override
  Future<void> saveTable(FeeTable table) async => _table.value = table;

  @override
  FeeEstimate estimate(FeeTable table, Marketplace marketplace, Money gross) {
    final f = table.of(marketplace);
    var fee = gross.applyBasisPoints(f.percentBp) + f.fixed;
    if (fee < f.minFee) fee = f.minFee;
    if (gross.isZero) fee = Money.zero;
    final net = (gross - fee).max(Money.zero);
    return FeeEstimate(
      marketplace: marketplace,
      gross: gross,
      fee: gross - net,
      net: net,
    );
  }
}
