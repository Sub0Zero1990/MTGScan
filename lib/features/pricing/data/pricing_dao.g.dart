// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pricing_dao.dart';

// ignore_for_file: type=lint
mixin _$PricingDaoMixin on DatabaseAccessor<AppDatabase> {
  $CardmarketPriceGuideTable get cardmarketPriceGuide =>
      attachedDatabase.cardmarketPriceGuide;
  $PriceQuotesTable get priceQuotes => attachedDatabase.priceQuotes;
  $MarketplaceFeesTable get marketplaceFees => attachedDatabase.marketplaceFees;
  PricingDaoManager get managers => PricingDaoManager(this);
}

class PricingDaoManager {
  final _$PricingDaoMixin _db;
  PricingDaoManager(this._db);
  $$CardmarketPriceGuideTableTableManager get cardmarketPriceGuide =>
      $$CardmarketPriceGuideTableTableManager(
        _db.attachedDatabase,
        _db.cardmarketPriceGuide,
      );
  $$PriceQuotesTableTableManager get priceQuotes =>
      $$PriceQuotesTableTableManager(_db.attachedDatabase, _db.priceQuotes);
  $$MarketplaceFeesTableTableManager get marketplaceFees =>
      $$MarketplaceFeesTableTableManager(
        _db.attachedDatabase,
        _db.marketplaceFees,
      );
}
