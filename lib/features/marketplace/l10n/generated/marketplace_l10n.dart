import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'marketplace_l10n_it.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of MarketplaceL10n
/// returned by `MarketplaceL10n.of(context)`.
///
/// Applications need to include `MarketplaceL10n.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/marketplace_l10n.dart';
///
/// return MaterialApp(
///   localizationsDelegates: MarketplaceL10n.localizationsDelegates,
///   supportedLocales: MarketplaceL10n.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the MarketplaceL10n.supportedLocales
/// property.
abstract class MarketplaceL10n {
  MarketplaceL10n(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static MarketplaceL10n of(BuildContext context) {
    return Localizations.of<MarketplaceL10n>(context, MarketplaceL10n)!;
  }

  static const LocalizationsDelegate<MarketplaceL10n> delegate =
      _MarketplaceL10nDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('it')];

  /// No description provided for @listingsTitle.
  ///
  /// In it, this message translates to:
  /// **'Annunci'**
  String get listingsTitle;

  /// No description provided for @listingsReadyCount.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 carta pronta} other{{count} carte pronte}}'**
  String listingsReadyCount(int count);

  /// No description provided for @listingsStrategyQuickHint.
  ///
  /// In it, this message translates to:
  /// **'Prezzi sotto il più basso: vendi in fretta. Tocca una carta per cambiarne uno.'**
  String get listingsStrategyQuickHint;

  /// No description provided for @listingsStrategyMarketHint.
  ///
  /// In it, this message translates to:
  /// **'Prezzi pari al trend di mercato. Tocca una carta per cambiarne uno.'**
  String get listingsStrategyMarketHint;

  /// No description provided for @listingsStrategyMaxHint.
  ///
  /// In it, this message translates to:
  /// **'Prezzi sopra il trend: massimo guadagno, vendita più lenta. Tocca una carta per cambiarne uno.'**
  String get listingsStrategyMaxHint;

  /// No description provided for @listingsExcluded.
  ///
  /// In it, this message translates to:
  /// **'Esclusa'**
  String get listingsExcluded;

  /// No description provided for @listingsNeededBy.
  ///
  /// In it, this message translates to:
  /// **'Serve ad {deck}'**
  String listingsNeededBy(String deck);

  /// No description provided for @listingsBulkLot.
  ///
  /// In it, this message translates to:
  /// **'Lotto bulk'**
  String get listingsBulkLot;

  /// No description provided for @listingsBulkLotSubtitle.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 carta sotto {threshold}} other{{count} carte sotto {threshold}}}'**
  String listingsBulkLotSubtitle(int count, String threshold);

  /// No description provided for @listingsTotal.
  ///
  /// In it, this message translates to:
  /// **'Totale annunci'**
  String get listingsTotal;

  /// No description provided for @listingsEstimatedNet.
  ///
  /// In it, this message translates to:
  /// **'Netto stimato'**
  String get listingsEstimatedNet;

  /// No description provided for @listingsPublishCardTrader.
  ///
  /// In it, this message translates to:
  /// **'Pubblica su CardTrader'**
  String get listingsPublishCardTrader;

  /// No description provided for @listingsExportCardmarket.
  ///
  /// In it, this message translates to:
  /// **'Esporta file per Cardmarket'**
  String get listingsExportCardmarket;

  /// No description provided for @listingsEmpty.
  ///
  /// In it, this message translates to:
  /// **'Nessuna carta da vendere'**
  String get listingsEmpty;

  /// No description provided for @listingsPreviewTitle.
  ///
  /// In it, this message translates to:
  /// **'Anteprima pubblicazione'**
  String get listingsPreviewTitle;

  /// No description provided for @listingsPreviewBody.
  ///
  /// In it, this message translates to:
  /// **'Controlla cosa verrà pubblicato su CardTrader.'**
  String get listingsPreviewBody;

  /// No description provided for @listingsPublishConfirm.
  ///
  /// In it, this message translates to:
  /// **'Pubblica'**
  String get listingsPublishConfirm;

  /// No description provided for @listingsPublished.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 annuncio pubblicato} other{{count} annunci pubblicati}}'**
  String listingsPublished(int count);

  /// No description provided for @listingsPublishErrors.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 annuncio non pubblicato} other{{count} annunci non pubblicati}}'**
  String listingsPublishErrors(int count);

  /// No description provided for @listingsExportDone.
  ///
  /// In it, this message translates to:
  /// **'File per Cardmarket pronto'**
  String get listingsExportDone;

  /// No description provided for @listingsNotConnected.
  ///
  /// In it, this message translates to:
  /// **'Collega CardTrader per pubblicare'**
  String get listingsNotConnected;

  /// No description provided for @cardTraderConnectTitle.
  ///
  /// In it, this message translates to:
  /// **'Collega CardTrader'**
  String get cardTraderConnectTitle;

  /// No description provided for @cardTraderTokenLabel.
  ///
  /// In it, this message translates to:
  /// **'Token API'**
  String get cardTraderTokenLabel;

  /// No description provided for @cardTraderTokenHint.
  ///
  /// In it, this message translates to:
  /// **'Incolla il token dal tuo profilo CardTrader'**
  String get cardTraderTokenHint;

  /// No description provided for @cardTraderVerify.
  ///
  /// In it, this message translates to:
  /// **'Verifica e collega'**
  String get cardTraderVerify;

  /// No description provided for @cardTraderConnectedAs.
  ///
  /// In it, this message translates to:
  /// **'Collegato come {username}'**
  String cardTraderConnectedAs(String username);

  /// No description provided for @cardTraderInvalidToken.
  ///
  /// In it, this message translates to:
  /// **'Token non valido'**
  String get cardTraderInvalidToken;

  /// No description provided for @cardTraderDisconnect.
  ///
  /// In it, this message translates to:
  /// **'Scollega'**
  String get cardTraderDisconnect;

  /// No description provided for @saleRemoveFrom.
  ///
  /// In it, this message translates to:
  /// **'Rimuovila da {marketplace}'**
  String saleRemoveFrom(String marketplace);

  /// No description provided for @saleSoldOn.
  ///
  /// In it, this message translates to:
  /// **'{card} venduta su {marketplace}'**
  String saleSoldOn(String card, String marketplace);

  /// No description provided for @listingsCardSubtitle.
  ///
  /// In it, this message translates to:
  /// **'{set} · {language} · {condition}'**
  String listingsCardSubtitle(String set, String language, String condition);

  /// No description provided for @listingsFoilSuffix.
  ///
  /// In it, this message translates to:
  /// **'{subtitle} · Foil'**
  String listingsFoilSuffix(String subtitle);

  /// No description provided for @listingsReservedFor.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 copia tenuta per {deck}} other{{count} copie tenute per {deck}}}'**
  String listingsReservedFor(int count, String deck);

  /// No description provided for @listingsBulkLotEmpty.
  ///
  /// In it, this message translates to:
  /// **'Nessuna carta nel lotto bulk'**
  String get listingsBulkLotEmpty;

  /// No description provided for @listingsBulkLotValue.
  ///
  /// In it, this message translates to:
  /// **'Valore del lotto'**
  String get listingsBulkLotValue;

  /// No description provided for @listingsBulkLotInfo.
  ///
  /// In it, this message translates to:
  /// **'Le carte sotto {threshold} si vendono meglio tutte insieme: non vengono pubblicate una per una.'**
  String listingsBulkLotInfo(String threshold);

  /// No description provided for @listingsSalesTitle.
  ///
  /// In it, this message translates to:
  /// **'Vendite da sistemare'**
  String get listingsSalesTitle;

  /// No description provided for @listingsSaleResolve.
  ///
  /// In it, this message translates to:
  /// **'Fatto'**
  String get listingsSaleResolve;

  /// No description provided for @listingsOrdersSynced.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 nuova vendita da CardTrader} other{{count} nuove vendite da CardTrader}}'**
  String listingsOrdersSynced(int count);

  /// No description provided for @listingsOrdersSyncFailed.
  ///
  /// In it, this message translates to:
  /// **'Impossibile leggere gli ordini di CardTrader'**
  String get listingsOrdersSyncFailed;

  /// No description provided for @listingsConnectAction.
  ///
  /// In it, this message translates to:
  /// **'Collega'**
  String get listingsConnectAction;

  /// No description provided for @listingsExportNothing.
  ///
  /// In it, this message translates to:
  /// **'Nessuna carta da esportare per Cardmarket'**
  String get listingsExportNothing;

  /// No description provided for @listingsExportSkipped.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 carta senza id Cardmarket non esportata} other{{count} carte senza id Cardmarket non esportate}}'**
  String listingsExportSkipped(int count);

  /// No description provided for @listingsExportSubject.
  ///
  /// In it, this message translates to:
  /// **'Stock per Cardmarket'**
  String get listingsExportSubject;

  /// No description provided for @listingsExportFailed.
  ///
  /// In it, this message translates to:
  /// **'Impossibile condividere il file'**
  String get listingsExportFailed;

  /// No description provided for @listingsPreviewSummary.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 annuncio · {total}} other{{count} annunci · {total}}}'**
  String listingsPreviewSummary(int count, String total);

  /// No description provided for @listingsPreviewNothing.
  ///
  /// In it, this message translates to:
  /// **'Nessuna carta da pubblicare su CardTrader'**
  String get listingsPreviewNothing;

  /// No description provided for @listingsPreviewWarnings.
  ///
  /// In it, this message translates to:
  /// **'Da controllare'**
  String get listingsPreviewWarnings;

  /// No description provided for @listingsPreviewPayload.
  ///
  /// In it, this message translates to:
  /// **'Dati inviati a CardTrader'**
  String get listingsPreviewPayload;

  /// No description provided for @listingsPreviewAlreadyPublished.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 carta è già pubblicata su CardTrader e non viene ripubblicata} other{{count} carte sono già pubblicate su CardTrader e non vengono ripubblicate}}'**
  String listingsPreviewAlreadyPublished(int count);

  /// No description provided for @listingsPreviewBulkExcluded.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{Il lotto bulk (1 carta) non viene pubblicato carta per carta} other{Il lotto bulk ({count} carte) non viene pubblicato carta per carta}}'**
  String listingsPreviewBulkExcluded(int count);

  /// No description provided for @listingsPreviewNotOnCardTrader.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 carta è impostata per non essere venduta su CardTrader} other{{count} carte sono impostate per non essere vendute su CardTrader}}'**
  String listingsPreviewNotOnCardTrader(int count);

  /// No description provided for @listingsPublishing.
  ///
  /// In it, this message translates to:
  /// **'Pubblicazione in corso…'**
  String get listingsPublishing;

  /// No description provided for @listingsPublishDone.
  ///
  /// In it, this message translates to:
  /// **'Fine'**
  String get listingsPublishDone;

  /// No description provided for @listingsResultOk.
  ///
  /// In it, this message translates to:
  /// **'Pubblicata'**
  String get listingsResultOk;

  /// No description provided for @cardTraderConnectBody.
  ///
  /// In it, this message translates to:
  /// **'Pubblica gli annunci su CardTrader e ricevi qui le vendite. Serve il token API del tuo account CardTrader.'**
  String get cardTraderConnectBody;

  /// No description provided for @cardTraderStep1.
  ///
  /// In it, this message translates to:
  /// **'Apri CardTrader e accedi al tuo account.'**
  String get cardTraderStep1;

  /// No description provided for @cardTraderStep2.
  ///
  /// In it, this message translates to:
  /// **'Copia il token dalla pagina API del profilo.'**
  String get cardTraderStep2;

  /// No description provided for @cardTraderStep3.
  ///
  /// In it, this message translates to:
  /// **'Incollalo qui e tocca Verifica e collega.'**
  String get cardTraderStep3;

  /// No description provided for @cardTraderOpenTokenPage.
  ///
  /// In it, this message translates to:
  /// **'Apri la pagina del token'**
  String get cardTraderOpenTokenPage;

  /// No description provided for @cardTraderPrivacy.
  ///
  /// In it, this message translates to:
  /// **'Il token resta cifrato su questo telefono e viene inviato solo a CardTrader. Puoi scollegarlo quando vuoi.'**
  String get cardTraderPrivacy;

  /// No description provided for @cardTraderNetworkError.
  ///
  /// In it, this message translates to:
  /// **'Impossibile verificare il token: controlla la connessione.'**
  String get cardTraderNetworkError;

  /// No description provided for @cardTraderConnectedBody.
  ///
  /// In it, this message translates to:
  /// **'Gli annunci vengono pubblicati su questo account e le vendite si aggiornano da sole.'**
  String get cardTraderConnectedBody;

  /// No description provided for @cardTraderAccountLabel.
  ///
  /// In it, this message translates to:
  /// **'Account'**
  String get cardTraderAccountLabel;

  /// No description provided for @cardTraderConnectedSnack.
  ///
  /// In it, this message translates to:
  /// **'CardTrader collegato'**
  String get cardTraderConnectedSnack;

  /// No description provided for @cardTraderDisconnectedSnack.
  ///
  /// In it, this message translates to:
  /// **'CardTrader scollegato'**
  String get cardTraderDisconnectedSnack;

  /// No description provided for @ctWarningNotConnected.
  ///
  /// In it, this message translates to:
  /// **'CardTrader non è collegato: gli id delle carte su CardTrader (blueprint) verranno cercati alla pubblicazione.'**
  String get ctWarningNotConnected;

  /// No description provided for @ctWarningBlueprintNotFound.
  ///
  /// In it, this message translates to:
  /// **'{card}: carta non trovata su CardTrader'**
  String ctWarningBlueprintNotFound(String card);

  /// No description provided for @ctWarningLookupFailed.
  ///
  /// In it, this message translates to:
  /// **'{card}: impossibile cercare la carta su CardTrader'**
  String ctWarningLookupFailed(String card);

  /// No description provided for @ctWarningLanguageUnavailable.
  ///
  /// In it, this message translates to:
  /// **'{card}: lingua {language} non disponibile su CardTrader'**
  String ctWarningLanguageUnavailable(String card, String language);

  /// No description provided for @ctWarningFoilUnavailable.
  ///
  /// In it, this message translates to:
  /// **'{card}: versione foil non disponibile su CardTrader'**
  String ctWarningFoilUnavailable(String card);

  /// No description provided for @ctWarningConditionUnavailable.
  ///
  /// In it, this message translates to:
  /// **'{card}: nessuna condizione compatibile su CardTrader'**
  String ctWarningConditionUnavailable(String card);

  /// No description provided for @ctWarningConditionAdjusted.
  ///
  /// In it, this message translates to:
  /// **'{card}: condizione {from} non disponibile, verrà pubblicata come {to}'**
  String ctWarningConditionAdjusted(String card, String from, String to);

  /// No description provided for @ctErrorBlueprintNotFound.
  ///
  /// In it, this message translates to:
  /// **'Carta non trovata su CardTrader'**
  String get ctErrorBlueprintNotFound;

  /// No description provided for @ctErrorPublish.
  ///
  /// In it, this message translates to:
  /// **'Pubblicazione non riuscita: {message}'**
  String ctErrorPublish(String message);

  /// No description provided for @ctErrorJobTimeout.
  ///
  /// In it, this message translates to:
  /// **'CardTrader sta ancora elaborando gli annunci: da verificare. Ripubblicando, l\'app controlla prima che la carta non sia già online'**
  String get ctErrorJobTimeout;

  /// No description provided for @ctErrorProductNotFound.
  ///
  /// In it, this message translates to:
  /// **'Annuncio non trovato su CardTrader dopo la pubblicazione'**
  String get ctErrorProductNotFound;

  /// No description provided for @ctErrorUncertain.
  ///
  /// In it, this message translates to:
  /// **'Esito non confermato da CardTrader ({message}): da verificare. Ripubblicando, l\'app controlla prima che la carta non sia già online'**
  String ctErrorUncertain(String message);

  /// No description provided for @ctErrorStillProcessing.
  ///
  /// In it, this message translates to:
  /// **'CardTrader sta ancora elaborando la pubblicazione precedente: riprova tra qualche minuto'**
  String get ctErrorStillProcessing;

  /// No description provided for @ctErrorExistingUnchecked.
  ///
  /// In it, this message translates to:
  /// **'Impossibile leggere i tuoi annunci su CardTrader per evitare doppioni: nessuna carta pubblicata, riprova'**
  String get ctErrorExistingUnchecked;

  /// No description provided for @ctErrorNotConnected.
  ///
  /// In it, this message translates to:
  /// **'CardTrader non è collegato'**
  String get ctErrorNotConnected;

  /// No description provided for @ctInfoAlreadyOnCardTrader.
  ///
  /// In it, this message translates to:
  /// **'Già presente su CardTrader: non ripubblicata'**
  String get ctInfoAlreadyOnCardTrader;

  /// No description provided for @ctWarningAlreadyOnCardTrader.
  ///
  /// In it, this message translates to:
  /// **'{card}: già presente su CardTrader, non verrà ripubblicata'**
  String ctWarningAlreadyOnCardTrader(String card);

  /// No description provided for @ctWarningExistingUnchecked.
  ///
  /// In it, this message translates to:
  /// **'Impossibile leggere ora i tuoi annunci su CardTrader: prima di pubblicare l\'app ricontrollerà che le carte non siano già online'**
  String get ctWarningExistingUnchecked;

  /// No description provided for @listingsPublishFailed.
  ///
  /// In it, this message translates to:
  /// **'Pubblicazione non riuscita: riprova'**
  String get listingsPublishFailed;

  /// No description provided for @listingsPublishPending.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 carta da verificare} other{{count} carte da verificare}}'**
  String listingsPublishPending(int count);
}

class _MarketplaceL10nDelegate extends LocalizationsDelegate<MarketplaceL10n> {
  const _MarketplaceL10nDelegate();

  @override
  Future<MarketplaceL10n> load(Locale locale) {
    return SynchronousFuture<MarketplaceL10n>(lookupMarketplaceL10n(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['it'].contains(locale.languageCode);

  @override
  bool shouldReload(_MarketplaceL10nDelegate old) => false;
}

MarketplaceL10n lookupMarketplaceL10n(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'it':
      return MarketplaceL10nIt();
  }

  throw FlutterError(
    'MarketplaceL10n.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
