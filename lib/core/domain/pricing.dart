import 'package:freezed_annotation/freezed_annotation.dart';

import 'enums.dart';
import 'money.dart';

part 'pricing.freezed.dart';
part 'pricing.g.dart';

/// Quotazione grezza di una singola fonte (cache in `price_quotes`).
@freezed
abstract class PriceQuote with _$PriceQuote {
  const factory PriceQuote({
    required PriceSource source,
    String? scryfallId,
    int? cardmarketId,
    @Default(false) bool foil,
    Money? low,
    Money? trend,

    /// Media recente (avg7 se disponibile, altrimenti avg1/avg30).
    Money? avgRecent,
    Money? avg1,
    Money? avg7,
    Money? avg30,
    required DateTime fetchedAt,
  }) = _PriceQuote;

  factory PriceQuote.fromJson(Map<String, dynamic> json) =>
      _$PriceQuoteFromJson(json);
}

/// Prezzi aggregati di una copia (stampa + foil + condizione), già corretti
/// con il moltiplicatore di condizione. È ciò che mostra la UI.
@freezed
abstract class PriceSnapshot with _$PriceSnapshot {
  const factory PriceSnapshot({
    required String scryfallId,
    @Default(false) bool foil,
    @Default(Condition.nearMint) Condition condition,

    /// "Più basso".
    Money? low,

    /// "Trend".
    Money? trend,

    /// "Media recente".
    Money? avgRecent,

    /// Prezzo unitario di riferimento **per marketplace**, già corretto per
    /// condizione: quanto costa comprarla / a quanto si vende lì.
    /// Convenzione (WP-D): Cardmarket = trend (price guide, poi Scryfall);
    /// CardTrader = prezzo più basso del marketplace CardTrader
    /// ([CardTraderClient.marketQuote]). Un marketplace senza dati è assente.
    /// Usato da WP-F (costo per completare un mazzo per marketplace, p. 9),
    /// WP-G (costo idee) e dalla schermata Prezzo.
    @Default(<Marketplace, Money>{}) Map<Marketplace, Money> marketplacePrices,
    @Default(<PriceQuote>[]) List<PriceQuote> quotes,
    required DateTime fetchedAt,
  }) = _PriceSnapshot;

  const PriceSnapshot._();

  factory PriceSnapshot.fromJson(Map<String, dynamic> json) =>
      _$PriceSnapshotFromJson(json);

  /// Prezzo di riferimento: trend, poi media, poi minimo.
  Money? get reference => trend ?? avgRecent ?? low;

  /// Prezzo per [m], con fallback su [reference] se il marketplace non ha
  /// dati propri.
  Money? priceOn(Marketplace m) => marketplacePrices[m] ?? reference;
}

/// Moltiplicatori per condizione in basis point (10000 = 100%).
@freezed
abstract class ConditionMultipliers with _$ConditionMultipliers {
  const factory ConditionMultipliers({
    @Default(kDefaultConditionMultipliers) Map<Condition, int> basisPoints,
  }) = _ConditionMultipliers;

  const ConditionMultipliers._();

  factory ConditionMultipliers.fromJson(Map<String, dynamic> json) =>
      _$ConditionMultipliersFromJson(json);

  int of(Condition c) => basisPoints[c] ?? 10000;

  Money apply(Money nmPrice, Condition c) => nmPrice.applyBasisPoints(of(c));
}

/// Valori di default (WP-D può cambiarli; l'utente li modifica nelle
/// impostazioni).
const Map<Condition, int> kDefaultConditionMultipliers = {
  Condition.mint: 10000,
  Condition.nearMint: 10000,
  Condition.excellent: 9000,
  Condition.good: 8000,
  Condition.lightPlayed: 7000,
  Condition.played: 5500,
  Condition.poor: 3500,
};

/// Commissioni di un marketplace: `fee = gross * percentBp / 10000 + fixed`,
/// almeno [minFee].
@freezed
abstract class MarketplaceFee with _$MarketplaceFee {
  const factory MarketplaceFee({
    required Marketplace marketplace,
    required int percentBp,
    @Default(Money.zero) Money fixed,
    @Default(Money.zero) Money minFee,
  }) = _MarketplaceFee;

  factory MarketplaceFee.fromJson(Map<String, dynamic> json) =>
      _$MarketplaceFeeFromJson(json);
}

/// Tabella commissioni modificabile nelle impostazioni (tabella DB
/// `marketplace_fees`).
@freezed
abstract class FeeTable with _$FeeTable {
  const factory FeeTable({required Map<Marketplace, MarketplaceFee> fees}) =
      _FeeTable;

  const FeeTable._();

  factory FeeTable.fromJson(Map<String, dynamic> json) =>
      _$FeeTableFromJson(json);

  /// Valori del **mockup** (38,50 € → netto 35,40 € CardTrader / 36,05 €
  /// Cardmarket), usati da fake, test e golden e come seed della tabella
  /// `marketplace_fees`. **Non** sono le tariffe reali: al primo avvio
  /// `DriftFeeCalculator` sostituisce il seed ancora intatto con
  /// `kPublicFeeTable` (tariffe pubbliche verificate, vedi
  /// docs/pricing.md §3).
  static const FeeTable defaults = FeeTable(
    fees: {
      Marketplace.cardtrader: MarketplaceFee(
        marketplace: Marketplace.cardtrader,
        percentBp: 700,
        fixed: Money(40),
      ),
      Marketplace.cardmarket: MarketplaceFee(
        marketplace: Marketplace.cardmarket,
        percentBp: 500,
        fixed: Money(52),
      ),
    },
  );

  MarketplaceFee of(Marketplace m) =>
      fees[m] ?? MarketplaceFee(marketplace: m, percentBp: 0);
}

/// Risultato di [FeeCalculator.estimate].
@freezed
abstract class FeeEstimate with _$FeeEstimate {
  const factory FeeEstimate({
    required Marketplace marketplace,
    required Money gross,
    required Money fee,
    required Money net,
  }) = _FeeEstimate;

  factory FeeEstimate.fromJson(Map<String, dynamic> json) =>
      _$FeeEstimateFromJson(json);
}
