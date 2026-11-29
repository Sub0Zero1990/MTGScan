import 'package:drift/drift.dart';

import '../../../core/db/app_database.dart';
import '../../../core/domain/domain.dart';
import '../../../core/utils/text.dart';

part 'catalog_dao.g.dart';

/// Una stampa in cache con il momento del fetch (per il TTL).
typedef CachedPrint = ({CardPrint print, DateTime fetchedAt});

/// Accesso alle tabelle del catalogo (`cached_cards`, `card_names`,
/// `card_sets`). Owner: WP-A. `DateTime` salvati in UTC.
@DriftAccessor(tables: [CachedCards, CardNames, CardSets])
class CatalogDao extends DatabaseAccessor<AppDatabase> with _$CatalogDaoMixin {
  CatalogDao(super.attachedDatabase);

  // ---------------------------------------------------------------------------
  // cached_cards
  // ---------------------------------------------------------------------------

  Future<void> upsertPrints(Iterable<CardPrint> prints, DateTime fetchedAt) =>
      batch((b) {
        b.insertAllOnConflictUpdate(cachedCards, [
          for (final p in prints) _toCompanion(p, fetchedAt.toUtc()),
        ]);
      });

  Future<CachedPrint?> printById(String scryfallId) async {
    final row = await (select(
      cachedCards,
    )..where((t) => t.scryfallId.equals(scryfallId))).getSingleOrNull();
    return row == null ? null : _fromRow(row);
  }

  Future<List<CachedPrint>> printsByIds(Iterable<String> ids) async {
    final list = ids.toSet().toList();
    if (list.isEmpty) return const [];
    final rows = await (select(
      cachedCards,
    )..where((t) => t.scryfallId.isIn(list))).get();
    return rows.map(_fromRow).toList();
  }

  Future<CachedPrint?> printBySetAndNumber(
    String setCode,
    String collectorNumber,
    CardLanguage lang,
  ) async {
    final row =
        await (select(cachedCards)
              ..where(
                (t) =>
                    t.setCode.equals(setCode.toLowerCase()) &
                    t.collectorNumber.equals(collectorNumber) &
                    t.lang.equalsValue(lang),
              )
              ..limit(1))
            .getSingleOrNull();
    return row == null ? null : _fromRow(row);
  }

  /// Stampe in cache di un nome oracle (dalla più recente).
  Future<List<CachedPrint>> printsByOracleName(
    String oracleName, {
    CardLanguage? lang,
  }) async {
    final rows =
        await (select(cachedCards)
              ..where(
                (t) =>
                    t.oracleName.equals(oracleName) &
                    (lang == null
                        ? const Constant(true)
                        : t.lang.equalsValue(lang)),
              )
              ..orderBy([
                (t) => OrderingTerm.desc(t.releasedAt),
                (t) => OrderingTerm.asc(t.collectorNumber),
              ]))
            .get();
    return rows.map(_fromRow).toList();
  }

  // ---------------------------------------------------------------------------
  // card_names
  // ---------------------------------------------------------------------------

  Future<List<CardNameRow>> allNames() => select(cardNames).get();

  Future<int> countOracleNames() async {
    final count = cardNames.name.count();
    final query = selectOnly(cardNames)
      ..addColumns([count])
      ..where(
        cardNames.lang.equalsValue(CardLanguage.en) &
            cardNames.oracleName.isNull(),
      );
    return (await query.getSingle()).read(count) ?? 0;
  }

  /// Sostituisce i nomi oracle (lingua `en`, `oracle_name` nullo) mantenendo
  /// i nomi stampati già indicizzati.
  Future<void> replaceOracleNames(Iterable<String> names) =>
      transaction(() async {
        await (delete(cardNames)..where(
              (t) =>
                  t.lang.equalsValue(CardLanguage.en) & t.oracleName.isNull(),
            ))
            .go();
        await batch((b) {
          b.insertAll(cardNames, [
            for (final n in names.toSet())
              CardNamesCompanion.insert(
                name: n,
                normalized: normalizeCardName(n),
                lang: const Value(CardLanguage.en),
              ),
          ], mode: InsertMode.insertOrReplace);
        });
      });

  /// Aggiunge/aggiorna nomi stampati (`lang` ≠ en, `oracle_name` valorizzato).
  Future<void> upsertPrintedNames(Iterable<CardNameRow> rows) => batch((b) {
    b.insertAllOnConflictUpdate(cardNames, [
      for (final r in rows) r.toCompanion(true),
    ]);
  });

  // ---------------------------------------------------------------------------
  // card_sets
  // ---------------------------------------------------------------------------

  Future<List<CardSetRow>> allSets() => select(cardSets).get();

  Future<void> replaceSets(Iterable<MtgSet> sets, DateTime fetchedAt) =>
      transaction(() async {
        await delete(cardSets).go();
        await batch((b) {
          b.insertAll(cardSets, [
            for (final s in sets)
              CardSetsCompanion.insert(
                code: s.code,
                name: s.name,
                releasedAt: Value(s.releasedAt),
                iconSvgUri: Value(s.iconSvgUri),
                cardCount: Value(s.cardCount),
                fetchedAt: fetchedAt.toUtc(),
              ),
          ], mode: InsertMode.insertOrReplace);
        });
      });

  // ---------------------------------------------------------------------------
  // Conversioni
  // ---------------------------------------------------------------------------

  static CachedCardsCompanion _toCompanion(CardPrint p, DateTime fetchedAt) =>
      CachedCardsCompanion.insert(
        scryfallId: p.scryfallId,
        oracleId: Value(p.oracleId),
        oracleName: p.oracleName,
        printedName: Value(p.printedName),
        setCode: p.setCode,
        setName: p.setName,
        collectorNumber: p.collectorNumber,
        lang: p.lang,
        rarity: p.rarity,
        colors: Value(p.colors),
        colorIdentity: Value(p.colorIdentity),
        typeLine: Value(p.typeLine),
        manaCost: Value(p.manaCost),
        cmc: Value(p.cmc),
        cardmarketId: Value(p.cardmarketId),
        gameChanger: Value(p.gameChanger),
        imageSmall: Value(p.imageSmall),
        imageNormal: Value(p.imageNormal),
        imageArtCrop: Value(p.imageArtCrop),
        priceEur: Value(p.priceEur),
        priceEurFoil: Value(p.priceEurFoil),
        hasNonFoil: Value(p.hasNonFoil),
        hasFoil: Value(p.hasFoil),
        legalities: Value(p.legalities),
        releasedAt: Value(p.releasedAt),
        fetchedAt: fetchedAt,
      );

  static CachedPrint _fromRow(CachedCardRow r) => (
    print: CardPrint(
      scryfallId: r.scryfallId,
      oracleId: r.oracleId,
      oracleName: r.oracleName,
      printedName: r.printedName,
      setCode: r.setCode,
      setName: r.setName,
      collectorNumber: r.collectorNumber,
      lang: r.lang,
      rarity: r.rarity,
      colors: r.colors,
      colorIdentity: r.colorIdentity,
      typeLine: r.typeLine,
      manaCost: r.manaCost,
      cmc: r.cmc,
      cardmarketId: r.cardmarketId,
      gameChanger: r.gameChanger,
      imageSmall: r.imageSmall,
      imageNormal: r.imageNormal,
      imageArtCrop: r.imageArtCrop,
      priceEur: r.priceEur,
      priceEurFoil: r.priceEurFoil,
      hasNonFoil: r.hasNonFoil,
      hasFoil: r.hasFoil,
      legalities: r.legalities,
      releasedAt: r.releasedAt,
    ),
    fetchedAt: r.fetchedAt,
  );
}
