// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'marketplace_dao.dart';

// ignore_for_file: type=lint
mixin _$MarketplaceDaoMixin on DatabaseAccessor<AppDatabase> {
  $StorageLocationsTable get storageLocations =>
      attachedDatabase.storageLocations;
  $DecksTable get decks => attachedDatabase.decks;
  $InventoryItemsTable get inventoryItems => attachedDatabase.inventoryItems;
  $ListingsTable get listings => attachedDatabase.listings;
  $SaleEventsTable get saleEvents => attachedDatabase.saleEvents;
  $CardTraderBlueprintsTable get cardTraderBlueprints =>
      attachedDatabase.cardTraderBlueprints;
  MarketplaceDaoManager get managers => MarketplaceDaoManager(this);
}

class MarketplaceDaoManager {
  final _$MarketplaceDaoMixin _db;
  MarketplaceDaoManager(this._db);
  $$StorageLocationsTableTableManager get storageLocations =>
      $$StorageLocationsTableTableManager(
        _db.attachedDatabase,
        _db.storageLocations,
      );
  $$DecksTableTableManager get decks =>
      $$DecksTableTableManager(_db.attachedDatabase, _db.decks);
  $$InventoryItemsTableTableManager get inventoryItems =>
      $$InventoryItemsTableTableManager(
        _db.attachedDatabase,
        _db.inventoryItems,
      );
  $$ListingsTableTableManager get listings =>
      $$ListingsTableTableManager(_db.attachedDatabase, _db.listings);
  $$SaleEventsTableTableManager get saleEvents =>
      $$SaleEventsTableTableManager(_db.attachedDatabase, _db.saleEvents);
  $$CardTraderBlueprintsTableTableManager get cardTraderBlueprints =>
      $$CardTraderBlueprintsTableTableManager(
        _db.attachedDatabase,
        _db.cardTraderBlueprints,
      );
}
