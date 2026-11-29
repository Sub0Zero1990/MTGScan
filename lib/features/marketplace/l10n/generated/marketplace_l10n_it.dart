// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'marketplace_l10n.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class MarketplaceL10nIt extends MarketplaceL10n {
  MarketplaceL10nIt([String locale = 'it']) : super(locale);

  @override
  String get listingsTitle => 'Annunci';

  @override
  String listingsReadyCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count carte pronte',
      one: '1 carta pronta',
    );
    return '$_temp0';
  }

  @override
  String get listingsStrategyQuickHint =>
      'Prezzi sotto il più basso: vendi in fretta. Tocca una carta per cambiarne uno.';

  @override
  String get listingsStrategyMarketHint =>
      'Prezzi pari al trend di mercato. Tocca una carta per cambiarne uno.';

  @override
  String get listingsStrategyMaxHint =>
      'Prezzi sopra il trend: massimo guadagno, vendita più lenta. Tocca una carta per cambiarne uno.';

  @override
  String get listingsExcluded => 'Esclusa';

  @override
  String listingsNeededBy(String deck) {
    return 'Serve ad $deck';
  }

  @override
  String get listingsBulkLot => 'Lotto bulk';

  @override
  String listingsBulkLotSubtitle(int count, String threshold) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count carte sotto $threshold',
      one: '1 carta sotto $threshold',
    );
    return '$_temp0';
  }

  @override
  String get listingsTotal => 'Totale annunci';

  @override
  String get listingsEstimatedNet => 'Netto stimato';

  @override
  String get listingsPublishCardTrader => 'Pubblica su CardTrader';

  @override
  String get listingsExportCardmarket => 'Esporta file per Cardmarket';

  @override
  String get listingsEmpty => 'Nessuna carta da vendere';

  @override
  String get listingsPreviewTitle => 'Anteprima pubblicazione';

  @override
  String get listingsPreviewBody =>
      'Controlla cosa verrà pubblicato su CardTrader.';

  @override
  String get listingsPublishConfirm => 'Pubblica';

  @override
  String listingsPublished(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count annunci pubblicati',
      one: '1 annuncio pubblicato',
    );
    return '$_temp0';
  }

  @override
  String listingsPublishErrors(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count annunci non pubblicati',
      one: '1 annuncio non pubblicato',
    );
    return '$_temp0';
  }

  @override
  String get listingsExportDone => 'File per Cardmarket pronto';

  @override
  String get listingsNotConnected => 'Collega CardTrader per pubblicare';

  @override
  String get cardTraderConnectTitle => 'Collega CardTrader';

  @override
  String get cardTraderTokenLabel => 'Token API';

  @override
  String get cardTraderTokenHint =>
      'Incolla il token dal tuo profilo CardTrader';

  @override
  String get cardTraderVerify => 'Verifica e collega';

  @override
  String cardTraderConnectedAs(String username) {
    return 'Collegato come $username';
  }

  @override
  String get cardTraderInvalidToken => 'Token non valido';

  @override
  String get cardTraderDisconnect => 'Scollega';

  @override
  String saleRemoveFrom(String marketplace) {
    return 'Rimuovila da $marketplace';
  }

  @override
  String saleSoldOn(String card, String marketplace) {
    return '$card venduta su $marketplace';
  }
}
