import 'package:drift/drift.dart';

import '../../../core/db/app_database.dart';
import '../../../core/domain/domain.dart';

part 'pricing_dao.g.dart';

/// Accesso alle tabelle di WP-D: `cardmarket_price_guide`, `price_quotes`,
/// `marketplace_fees`.
@DriftAccessor(tables: [CardmarketPriceGuide, PriceQuotes, MarketplaceFees])
class PricingDao extends DatabaseAccessor<AppDatabase> with _$PricingDaoMixin {
  PricingDao(super.attachedDatabase);

  // --- Price guide ---------------------------------------------------------

  /// Inserisce/aggiorna un blocco di righe del price guide in un'unica
  /// transazione (`batch`).
  Future<void> upsertGuideRows(List<CardmarketPriceGuideCompanion> rows) =>
      batch((b) => b.insertAllOnConflictUpdate(cardmarketPriceGuide, rows));

  /// Elimina i prodotti non più presenti nell'ultimo price guide (righe non
  /// toccate dall'ultimo aggiornamento).
  Future<int> deleteGuideRowsOlderThan(DateTime cutoff) => (delete(
    cardmarketPriceGuide,
  )..where((t) => t.updatedAt.isSmallerThanValue(cutoff))).go();

  Future<PriceGuideRow?> guideRow(int idProduct) => (select(
    cardmarketPriceGuide,
  )..where((t) => t.idProduct.equals(idProduct))).getSingleOrNull();

  /// Righe per più prodotti (chiave = idProduct).
  Future<Map<int, PriceGuideRow>> guideRows(Iterable<int> idProducts) async {
    final ids = idProducts.toSet().toList();
    final out = <int, PriceGuideRow>{};
    // SQLite limita il numero di parametri: blocchi da 500.
    for (var i = 0; i < ids.length; i += 500) {
      final chunk = ids.sublist(i, i + 500 > ids.length ? ids.length : i + 500);
      final rows = await (select(
        cardmarketPriceGuide,
      )..where((t) => t.idProduct.isIn(chunk))).get();
      for (final r in rows) {
        out[r.idProduct] = r;
      }
    }
    return out;
  }

  Future<int> guideRowCount() async {
    final count = cardmarketPriceGuide.idProduct.count();
    final row = await (selectOnly(
      cardmarketPriceGuide,
    )..addColumns([count])).getSingle();
    return row.read(count) ?? 0;
  }

  // --- Quotazioni ----------------------------------------------------------

  Future<PriceQuoteRow?> quote(PriceSource source, String cardKey, bool foil) =>
      (select(priceQuotes)..where(
            (t) =>
                t.source.equalsValue(source) &
                t.cardKey.equals(cardKey) &
                t.foil.equals(foil),
          ))
          .getSingleOrNull();

  /// Salva una quotazione (unica per fonte + carta + foil).
  Future<void> upsertQuote({
    required PriceSource source,
    required String cardKey,
    required PriceQuote quote,
  }) async {
    final companion = PriceQuotesCompanion.insert(
      source: source,
      cardKey: cardKey,
      foil: Value(quote.foil),
      low: Value(quote.low),
      trend: Value(quote.trend),
      avgRecent: Value(quote.avgRecent),
      avg1: Value(quote.avg1),
      avg7: Value(quote.avg7),
      avg30: Value(quote.avg30),
      fetchedAt: quote.fetchedAt,
    );
    await into(priceQuotes).insert(
      companion,
      onConflict: DoUpdate(
        (_) => companion,
        target: [priceQuotes.source, priceQuotes.cardKey, priceQuotes.foil],
      ),
    );
  }

  // --- Commissioni ---------------------------------------------------------

  Stream<List<MarketplaceFeeRow>> watchFees() =>
      select(marketplaceFees).watch();

  Future<List<MarketplaceFeeRow>> fees() => select(marketplaceFees).get();

  /// Sostituisce l'intera tabella commissioni.
  Future<void> replaceFees(FeeTable table, DateTime now) =>
      transaction(() async {
        await delete(marketplaceFees).go();
        await batch(
          (b) => b.insertAll(marketplaceFees, [
            for (final f in table.fees.values)
              MarketplaceFeesCompanion.insert(
                marketplace: f.marketplace,
                percentBp: f.percentBp,
                fixedFee: Value(f.fixed),
                minFee: Value(f.minFee),
                updatedAt: now,
              ),
          ]),
        );
      });
}
