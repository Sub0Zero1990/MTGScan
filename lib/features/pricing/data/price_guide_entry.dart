import 'package:drift/drift.dart';
import 'package:meta/meta.dart';

import '../../../core/db/app_database.dart';
import '../../../core/domain/domain.dart';

/// `idCategory` dei singoli Magic nel price guide Cardmarket
/// (`price_guide_1.json` contiene anche sigillati, accessori…).
const int kCardmarketMagicSingleCategory = 1;

/// Converte un numero JSON del price guide (euro, `double` o `int`) in
/// centesimi: `(x * 100).round()`. Mai `Money.parse` (vedi ARCHITECTURE §14).
///
/// `null`, valori non numerici, `0` e negativi diventano `null`: nel price
/// guide `0` significa "nessun dato" (es. `trend` delle stampe solo foil).
Money? guideMoney(Object? value) {
  if (value is! num || !value.isFinite) return null;
  final cents = (value * 100).round();
  return cents > 0 ? Money(cents) : null;
}

/// Una riga del price guide Cardmarket (`priceGuides[]`), importi in
/// centesimi. Chiavi JSON: `idProduct`, `idCategory`, `avg`, `low`, `trend`,
/// `avg1`, `avg7`, `avg30` e le varianti `-foil` (`low-foil`, …).
@immutable
class PriceGuideEntry {
  const PriceGuideEntry({
    required this.idProduct,
    this.idCategory,
    this.avg,
    this.low,
    this.trend,
    this.avg1,
    this.avg7,
    this.avg30,
    this.avgFoil,
    this.lowFoil,
    this.trendFoil,
    this.avg1Foil,
    this.avg7Foil,
    this.avg30Foil,
  });

  /// `null` se l'oggetto non ha un `idProduct` intero.
  static PriceGuideEntry? fromJson(Map<String, Object?> json) {
    final id = json['idProduct'];
    if (id is! int) return null;
    final category = json['idCategory'];
    return PriceGuideEntry(
      idProduct: id,
      idCategory: category is int ? category : null,
      avg: guideMoney(json['avg']),
      low: guideMoney(json['low']),
      trend: guideMoney(json['trend']),
      avg1: guideMoney(json['avg1']),
      avg7: guideMoney(json['avg7']),
      avg30: guideMoney(json['avg30']),
      avgFoil: guideMoney(json['avg-foil']),
      lowFoil: guideMoney(json['low-foil']),
      trendFoil: guideMoney(json['trend-foil']),
      avg1Foil: guideMoney(json['avg1-foil']),
      avg7Foil: guideMoney(json['avg7-foil']),
      avg30Foil: guideMoney(json['avg30-foil']),
    );
  }

  final int idProduct;
  final int? idCategory;
  final Money? avg;
  final Money? low;
  final Money? trend;
  final Money? avg1;
  final Money? avg7;
  final Money? avg30;
  final Money? avgFoil;
  final Money? lowFoil;
  final Money? trendFoil;
  final Money? avg1Foil;
  final Money? avg7Foil;
  final Money? avg30Foil;

  /// Singolo Magic (categoria 1, o categoria assente).
  bool get isMagicSingle =>
      idCategory == null || idCategory == kCardmarketMagicSingleCategory;

  /// `true` se non c'è nessun prezzo (riga inutile da salvare).
  bool get isEmpty => [
    avg,
    low,
    trend,
    avg1,
    avg7,
    avg30,
    avgFoil,
    lowFoil,
    trendFoil,
    avg1Foil,
    avg7Foil,
    avg30Foil,
  ].every((m) => m == null);

  CardmarketPriceGuideCompanion toCompanion(DateTime updatedAt) =>
      CardmarketPriceGuideCompanion.insert(
        idProduct: Value(idProduct),
        low: Value(low),
        trend: Value(trend),
        avg: Value(avg),
        avg1: Value(avg1),
        avg7: Value(avg7),
        avg30: Value(avg30),
        lowFoil: Value(lowFoil),
        trendFoil: Value(trendFoil),
        avgFoil: Value(avgFoil),
        avg1Foil: Value(avg1Foil),
        avg7Foil: Value(avg7Foil),
        avg30Foil: Value(avg30Foil),
        updatedAt: updatedAt,
      );
}

/// Quotazione NM (fonte [PriceSource.cardmarketGuide]) di una riga del price
/// guide salvata in DB. `avgRecent` = avg7, poi avg1, poi avg30, poi avg.
PriceQuote guideQuoteFromRow(
  PriceGuideRow row, {
  required bool foil,
  required DateTime fetchedAt,
  String? scryfallId,
}) {
  final low = foil ? row.lowFoil : row.low;
  final trend = foil ? row.trendFoil : row.trend;
  final avg = foil ? row.avgFoil : row.avg;
  final avg1 = foil ? row.avg1Foil : row.avg1;
  final avg7 = foil ? row.avg7Foil : row.avg7;
  final avg30 = foil ? row.avg30Foil : row.avg30;
  return PriceQuote(
    source: PriceSource.cardmarketGuide,
    scryfallId: scryfallId,
    cardmarketId: row.idProduct,
    foil: foil,
    low: low,
    trend: trend,
    avgRecent: avg7 ?? avg1 ?? avg30 ?? avg,
    avg1: avg1,
    avg7: avg7,
    avg30: avg30,
    fetchedAt: fetchedAt,
  );
}
