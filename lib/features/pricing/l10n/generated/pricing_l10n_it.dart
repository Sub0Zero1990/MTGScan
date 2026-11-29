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
  String get priceSaved => 'Prezzo salvato';

  @override
  String get priceInvalid => 'Inserisci un prezzo valido, es. 38,50';

  @override
  String get priceItemNotFound => 'Questa carta non è più nell\'inventario.';

  @override
  String get priceNoMarketplace => 'Non in vendita su nessun sito';

  @override
  String get priceFieldLabel => 'Prezzo in euro';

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

  @override
  String get feesIntro =>
      'Servono a stimare quanto incassi davvero. Sono tariffe indicative: controlla quelle aggiornate sul sito di ogni marketplace.';

  @override
  String feesExample(String gross, String net) {
    return 'Su $gross incassi $net';
  }

  @override
  String get feesMultipliersHint =>
      'Quanto vale una copia rispetto a una Near Mint.';

  @override
  String get feesStrategies => 'Strategie di prezzo';

  @override
  String get feesQuickDiscount => 'Rapida: sotto il più basso del';

  @override
  String get feesMaxMarkup => 'Massimo: sopra il trend del';

  @override
  String get feesRoundingStep => 'Arrotonda a';

  @override
  String get feesRoundingHint => 'Sotto 1 € i prezzi restano al centesimo.';

  @override
  String get feesInvalidValue => 'Valore non valido';

  @override
  String get feesFixErrors => 'Correggi i valori evidenziati';

  @override
  String get feesRestoreDefaults => 'Ripristina valori consigliati';

  @override
  String get feesSave => 'Salva';
}
