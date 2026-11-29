// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'catalog_dao.dart';

// ignore_for_file: type=lint
mixin _$CatalogDaoMixin on DatabaseAccessor<AppDatabase> {
  $CachedCardsTable get cachedCards => attachedDatabase.cachedCards;
  $CardNamesTable get cardNames => attachedDatabase.cardNames;
  $CardSetsTable get cardSets => attachedDatabase.cardSets;
  CatalogDaoManager get managers => CatalogDaoManager(this);
}

class CatalogDaoManager {
  final _$CatalogDaoMixin _db;
  CatalogDaoManager(this._db);
  $$CachedCardsTableTableManager get cachedCards =>
      $$CachedCardsTableTableManager(_db.attachedDatabase, _db.cachedCards);
  $$CardNamesTableTableManager get cardNames =>
      $$CardNamesTableTableManager(_db.attachedDatabase, _db.cardNames);
  $$CardSetsTableTableManager get cardSets =>
      $$CardSetsTableTableManager(_db.attachedDatabase, _db.cardSets);
}
