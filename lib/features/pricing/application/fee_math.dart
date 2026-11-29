import '../../../core/domain/domain.dart';

/// Commissione e netto di un incasso lordo (contratto `FeeCalculator`):
///
/// `fee = max(halfUp(gross × percentBp / 10000) + fixed, minFee)`: si
/// arrotonda **la commissione** al centesimo, poi `net = max(gross − fee, 0)`.
/// Con `gross = 0` la commissione è 0. La commissione restituita non supera
/// mai il lordo (`fee = gross − net`).
FeeEstimate estimateFee(FeeTable table, Marketplace marketplace, Money gross) {
  final f = table.of(marketplace);
  if (gross.cents <= 0) {
    return FeeEstimate(
      marketplace: marketplace,
      gross: gross,
      fee: Money.zero,
      net: gross.max(Money.zero),
    );
  }
  var fee = gross.applyBasisPoints(f.percentBp) + f.fixed;
  if (fee < f.minFee) fee = f.minFee;
  final net = (gross - fee).max(Money.zero);
  return FeeEstimate(
    marketplace: marketplace,
    gross: gross,
    fee: gross - net,
    net: net,
  );
}

/// Il marketplace con il netto più alto tra [enabled] per [gross] ("rende di
/// più"); `null` con meno di due marketplace attivi o a pari merito.
Marketplace? bestNetMarketplace(
  FeeTable table,
  Iterable<Marketplace> enabled,
  Money gross,
) {
  final nets = {for (final m in enabled) m: estimateFee(table, m, gross).net};
  if (nets.length < 2) return null;
  final best = nets.values.reduce((a, b) => a.max(b));
  final winners = nets.entries.where((e) => e.value == best).toList();
  return winners.length == 1 ? winners.single.key : null;
}

/// Tariffe pubbliche ricercate da WP-D (novembre 2026), usate come default
/// del `FeeCalculator` reale. Fonti e verifiche in `docs/pricing.md`.
///
/// - **Cardmarket**, venditore privato: 5% del valore dell'articolo, nessuna
///   quota fissa (tetto di 100 € per articolo non rappresentabile nella
///   tabella: irrilevante sotto i 2.000 € a copia).
/// - **CardTrader**, vendita diretta da venditore UE: 5,3% + IVA 22% sulla
///   commissione = 6,47%, minimo 0,01 €.
const FeeTable kPublicFeeTable = FeeTable(
  fees: {
    Marketplace.cardtrader: MarketplaceFee(
      marketplace: Marketplace.cardtrader,
      percentBp: 647,
      minFee: Money(1),
    ),
    Marketplace.cardmarket: MarketplaceFee(
      marketplace: Marketplace.cardmarket,
      percentBp: 500,
    ),
  },
);
