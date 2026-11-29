// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'pricing_l10n.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class PricingL10nIt extends PricingL10n {
  PricingL10nIt([String locale = 'it']) : super(locale);

  @override
  String get priceTitle => 'Prezzo';

  @override
  String get priceYourPrice => 'Il tuo prezzo';

  @override
  String get priceAlignedToMarket => 'Allineato al mercato';

  @override
  String get priceAboveMarket => 'Sopra il mercato';

  @override
  String get priceBelowMarket => 'Sotto il mercato';

  @override
  String get priceTapReference => 'Tocca per usare un prezzo di riferimento';

  @override
  String get priceLowest => 'Più basso';

  @override
  String get priceTrend => 'Trend';

  @override
  String get priceRecentAverage => 'Media recente';

  @override
  String get priceWhereToSell => 'Dove la vendi';

  @override
  String priceEstimatedNet(String amount) {
    return 'Netto stimato $amount';
  }

  @override
  String get priceBestNet => 'rende di più';

  @override
  String get priceSingleCopyHint =>
      'È una sola copia: quando si vende su un sito ti proponiamo di toglierla dall\'altro.';

  @override
  String get priceSave => 'Salva prezzo';

  @override
  String get priceNoData => 'Prezzi non disponibili';

  @override
  String get feesTitle => 'Commissioni';

  @override
  String get feesPercent => 'Percentuale';

  @override
  String get feesFixed => 'Quota fissa';

  @override
  String get feesMinimum => 'Minimo';

  @override
  String get feesConditionMultipliers => 'Moltiplicatori per condizione';

  @override
  String get feesRounding => 'Arrotondamento';

  @override
  String get feesSaved => 'Commissioni salvate';
}
