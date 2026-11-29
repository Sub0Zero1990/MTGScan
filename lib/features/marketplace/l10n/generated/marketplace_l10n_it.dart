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

  @override
  String listingsCardSubtitle(String set, String language, String condition) {
    return '$set · $language · $condition';
  }

  @override
  String listingsFoilSuffix(String subtitle) {
    return '$subtitle · Foil';
  }

  @override
  String listingsReservedFor(int count, String deck) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count copie tenute per $deck',
      one: '1 copia tenuta per $deck',
    );
    return '$_temp0';
  }

  @override
  String get listingsBulkLotEmpty => 'Nessuna carta nel lotto bulk';

  @override
  String get listingsBulkLotValue => 'Valore del lotto';

  @override
  String listingsBulkLotInfo(String threshold) {
    return 'Le carte sotto $threshold si vendono meglio tutte insieme: non vengono pubblicate una per una.';
  }

  @override
  String get listingsSalesTitle => 'Vendite da sistemare';

  @override
  String get listingsSaleResolve => 'Fatto';

  @override
  String listingsOrdersSynced(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nuove vendite da CardTrader',
      one: '1 nuova vendita da CardTrader',
    );
    return '$_temp0';
  }

  @override
  String get listingsOrdersSyncFailed =>
      'Impossibile leggere gli ordini di CardTrader';

  @override
  String get listingsConnectAction => 'Collega';

  @override
  String get listingsExportNothing =>
      'Nessuna carta da esportare per Cardmarket';

  @override
  String listingsExportSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count carte senza id Cardmarket non esportate',
      one: '1 carta senza id Cardmarket non esportata',
    );
    return '$_temp0';
  }

  @override
  String get listingsExportSubject => 'Stock per Cardmarket';

  @override
  String get listingsExportFailed => 'Impossibile condividere il file';

  @override
  String listingsPreviewSummary(int count, String total) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count annunci · $total',
      one: '1 annuncio · $total',
    );
    return '$_temp0';
  }

  @override
  String get listingsPreviewNothing =>
      'Nessuna carta da pubblicare su CardTrader';

  @override
  String get listingsPreviewWarnings => 'Da controllare';

  @override
  String get listingsPreviewPayload => 'Dati inviati a CardTrader';

  @override
  String listingsPreviewAlreadyPublished(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count carte sono già pubblicate su CardTrader e non vengono ripubblicate',
      one: '1 carta è già pubblicata su CardTrader e non viene ripubblicata',
    );
    return '$_temp0';
  }

  @override
  String listingsPreviewBulkExcluded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Il lotto bulk ($count carte) non viene pubblicato carta per carta',
      one: 'Il lotto bulk (1 carta) non viene pubblicato carta per carta',
    );
    return '$_temp0';
  }

  @override
  String listingsPreviewNotOnCardTrader(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count carte sono impostate per non essere vendute su CardTrader',
      one: '1 carta è impostata per non essere venduta su CardTrader',
    );
    return '$_temp0';
  }

  @override
  String get listingsPublishing => 'Pubblicazione in corso…';

  @override
  String get listingsPublishDone => 'Fine';

  @override
  String get listingsResultOk => 'Pubblicata';

  @override
  String get cardTraderConnectBody =>
      'Pubblica gli annunci su CardTrader e ricevi qui le vendite. Serve il token API del tuo account CardTrader.';

  @override
  String get cardTraderStep1 => 'Apri CardTrader e accedi al tuo account.';

  @override
  String get cardTraderStep2 => 'Copia il token dalla pagina API del profilo.';

  @override
  String get cardTraderStep3 => 'Incollalo qui e tocca Verifica e collega.';

  @override
  String get cardTraderOpenTokenPage => 'Apri la pagina del token';

  @override
  String get cardTraderPrivacy =>
      'Il token resta cifrato su questo telefono e viene inviato solo a CardTrader. Puoi scollegarlo quando vuoi.';

  @override
  String get cardTraderNetworkError =>
      'Impossibile verificare il token: controlla la connessione.';

  @override
  String get cardTraderConnectedBody =>
      'Gli annunci vengono pubblicati su questo account e le vendite si aggiornano da sole.';

  @override
  String get cardTraderAccountLabel => 'Account';

  @override
  String get cardTraderConnectedSnack => 'CardTrader collegato';

  @override
  String get cardTraderDisconnectedSnack => 'CardTrader scollegato';

  @override
  String get ctWarningNotConnected =>
      'CardTrader non è collegato: gli id delle carte su CardTrader (blueprint) verranno cercati alla pubblicazione.';

  @override
  String ctWarningBlueprintNotFound(String card) {
    return '$card: carta non trovata su CardTrader';
  }

  @override
  String ctWarningLookupFailed(String card) {
    return '$card: impossibile cercare la carta su CardTrader';
  }

  @override
  String ctWarningLanguageUnavailable(String card, String language) {
    return '$card: lingua $language non disponibile su CardTrader';
  }

  @override
  String ctWarningFoilUnavailable(String card) {
    return '$card: versione foil non disponibile su CardTrader';
  }

  @override
  String ctWarningConditionUnavailable(String card) {
    return '$card: nessuna condizione compatibile su CardTrader';
  }

  @override
  String ctWarningConditionAdjusted(String card, String from, String to) {
    return '$card: condizione $from non disponibile, verrà pubblicata come $to';
  }

  @override
  String get ctErrorBlueprintNotFound => 'Carta non trovata su CardTrader';

  @override
  String ctErrorPublish(String message) {
    return 'Pubblicazione non riuscita: $message';
  }

  @override
  String get ctErrorJobTimeout =>
      'CardTrader sta ancora elaborando gli annunci: da verificare. Ripubblicando, l\'app controlla prima che la carta non sia già online';

  @override
  String get ctErrorProductNotFound =>
      'Annuncio non trovato su CardTrader dopo la pubblicazione';

  @override
  String ctErrorUncertain(String message) {
    return 'Esito non confermato da CardTrader ($message): da verificare. Ripubblicando, l\'app controlla prima che la carta non sia già online';
  }

  @override
  String get ctErrorStillProcessing =>
      'CardTrader sta ancora elaborando la pubblicazione precedente: riprova tra qualche minuto';

  @override
  String get ctErrorExistingUnchecked =>
      'Impossibile leggere i tuoi annunci su CardTrader per evitare doppioni: nessuna carta pubblicata, riprova';

  @override
  String get ctErrorNotConnected => 'CardTrader non è collegato';

  @override
  String get ctInfoAlreadyOnCardTrader =>
      'Già presente su CardTrader: non ripubblicata';

  @override
  String ctWarningAlreadyOnCardTrader(String card) {
    return '$card: già presente su CardTrader, non verrà ripubblicata';
  }

  @override
  String get ctWarningExistingUnchecked =>
      'Impossibile leggere ora i tuoi annunci su CardTrader: prima di pubblicare l\'app ricontrollerà che le carte non siano già online';

  @override
  String get listingsPublishFailed => 'Pubblicazione non riuscita: riprova';

  @override
  String listingsPublishPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count carte da verificare',
      one: '1 carta da verificare',
    );
    return '$_temp0';
  }
}
