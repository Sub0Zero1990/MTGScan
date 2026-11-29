import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'core_l10n_it.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of CoreL10n
/// returned by `CoreL10n.of(context)`.
///
/// Applications need to include `CoreL10n.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/core_l10n.dart';
///
/// return MaterialApp(
///   localizationsDelegates: CoreL10n.localizationsDelegates,
///   supportedLocales: CoreL10n.supportedLocales,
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
/// be consistent with the languages listed in the CoreL10n.supportedLocales
/// property.
abstract class CoreL10n {
  CoreL10n(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static CoreL10n of(BuildContext context) {
    return Localizations.of<CoreL10n>(context, CoreL10n)!;
  }

  static const LocalizationsDelegate<CoreL10n> delegate = _CoreL10nDelegate();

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

  /// No description provided for @appTitle.
  ///
  /// In it, this message translates to:
  /// **'MTG Scanner'**
  String get appTitle;

  /// No description provided for @navHome.
  ///
  /// In it, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navInventory.
  ///
  /// In it, this message translates to:
  /// **'Inventario'**
  String get navInventory;

  /// No description provided for @navScan.
  ///
  /// In it, this message translates to:
  /// **'Scansiona'**
  String get navScan;

  /// No description provided for @navListings.
  ///
  /// In it, this message translates to:
  /// **'Annunci'**
  String get navListings;

  /// No description provided for @navDecks.
  ///
  /// In it, this message translates to:
  /// **'Mazzi'**
  String get navDecks;

  /// No description provided for @statusToSell.
  ///
  /// In it, this message translates to:
  /// **'Da vendere'**
  String get statusToSell;

  /// No description provided for @statusToKeep.
  ///
  /// In it, this message translates to:
  /// **'Da tenere'**
  String get statusToKeep;

  /// No description provided for @statusInDeck.
  ///
  /// In it, this message translates to:
  /// **'In mazzo'**
  String get statusInDeck;

  /// No description provided for @statusPendingConfirm.
  ///
  /// In it, this message translates to:
  /// **'Da confermare'**
  String get statusPendingConfirm;

  /// No description provided for @statusBulk.
  ///
  /// In it, this message translates to:
  /// **'Lotto bulk'**
  String get statusBulk;

  /// No description provided for @statusSold.
  ///
  /// In it, this message translates to:
  /// **'Venduta'**
  String get statusSold;

  /// No description provided for @conditionMint.
  ///
  /// In it, this message translates to:
  /// **'Mint'**
  String get conditionMint;

  /// No description provided for @conditionNearMint.
  ///
  /// In it, this message translates to:
  /// **'Near Mint'**
  String get conditionNearMint;

  /// No description provided for @conditionExcellent.
  ///
  /// In it, this message translates to:
  /// **'Excellent'**
  String get conditionExcellent;

  /// No description provided for @conditionGood.
  ///
  /// In it, this message translates to:
  /// **'Good'**
  String get conditionGood;

  /// No description provided for @conditionLightPlayed.
  ///
  /// In it, this message translates to:
  /// **'Light Played'**
  String get conditionLightPlayed;

  /// No description provided for @conditionPlayed.
  ///
  /// In it, this message translates to:
  /// **'Played'**
  String get conditionPlayed;

  /// No description provided for @conditionPoor.
  ///
  /// In it, this message translates to:
  /// **'Poor'**
  String get conditionPoor;

  /// No description provided for @languageEn.
  ///
  /// In it, this message translates to:
  /// **'Inglese'**
  String get languageEn;

  /// No description provided for @languageIt.
  ///
  /// In it, this message translates to:
  /// **'Italiano'**
  String get languageIt;

  /// No description provided for @languageFr.
  ///
  /// In it, this message translates to:
  /// **'Francese'**
  String get languageFr;

  /// No description provided for @languageDe.
  ///
  /// In it, this message translates to:
  /// **'Tedesco'**
  String get languageDe;

  /// No description provided for @languageEs.
  ///
  /// In it, this message translates to:
  /// **'Spagnolo'**
  String get languageEs;

  /// No description provided for @languagePt.
  ///
  /// In it, this message translates to:
  /// **'Portoghese'**
  String get languagePt;

  /// No description provided for @languageJa.
  ///
  /// In it, this message translates to:
  /// **'Giapponese'**
  String get languageJa;

  /// No description provided for @languageKo.
  ///
  /// In it, this message translates to:
  /// **'Coreano'**
  String get languageKo;

  /// No description provided for @languageRu.
  ///
  /// In it, this message translates to:
  /// **'Russo'**
  String get languageRu;

  /// No description provided for @languageZhs.
  ///
  /// In it, this message translates to:
  /// **'Cinese semplificato'**
  String get languageZhs;

  /// No description provided for @languageZht.
  ///
  /// In it, this message translates to:
  /// **'Cinese tradizionale'**
  String get languageZht;

  /// No description provided for @strategyQuick.
  ///
  /// In it, this message translates to:
  /// **'Rapida'**
  String get strategyQuick;

  /// No description provided for @strategyMarket.
  ///
  /// In it, this message translates to:
  /// **'Mercato'**
  String get strategyMarket;

  /// No description provided for @strategyMax.
  ///
  /// In it, this message translates to:
  /// **'Massimo'**
  String get strategyMax;

  /// No description provided for @formatCommander.
  ///
  /// In it, this message translates to:
  /// **'Commander'**
  String get formatCommander;

  /// No description provided for @formatModern.
  ///
  /// In it, this message translates to:
  /// **'Modern'**
  String get formatModern;

  /// No description provided for @formatStandard.
  ///
  /// In it, this message translates to:
  /// **'Standard'**
  String get formatStandard;

  /// No description provided for @formatPioneer.
  ///
  /// In it, this message translates to:
  /// **'Pioneer'**
  String get formatPioneer;

  /// No description provided for @formatLegacy.
  ///
  /// In it, this message translates to:
  /// **'Legacy'**
  String get formatLegacy;

  /// No description provided for @formatVintage.
  ///
  /// In it, this message translates to:
  /// **'Vintage'**
  String get formatVintage;

  /// No description provided for @formatPauper.
  ///
  /// In it, this message translates to:
  /// **'Pauper'**
  String get formatPauper;

  /// No description provided for @formatBrawl.
  ///
  /// In it, this message translates to:
  /// **'Brawl'**
  String get formatBrawl;

  /// No description provided for @formatOther.
  ///
  /// In it, this message translates to:
  /// **'Altro'**
  String get formatOther;

  /// No description provided for @foil.
  ///
  /// In it, this message translates to:
  /// **'Foil'**
  String get foil;

  /// No description provided for @nonFoil.
  ///
  /// In it, this message translates to:
  /// **'Non foil'**
  String get nonFoil;

  /// No description provided for @trend.
  ///
  /// In it, this message translates to:
  /// **'trend'**
  String get trend;

  /// No description provided for @estimated.
  ///
  /// In it, this message translates to:
  /// **'stimato'**
  String get estimated;

  /// No description provided for @cardCount.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =0{Nessuna carta} =1{1 carta} other{{count} carte}}'**
  String cardCount(int count);

  /// No description provided for @quantityTimes.
  ///
  /// In it, this message translates to:
  /// **'×{count}'**
  String quantityTimes(int count);

  /// No description provided for @collectorNumber.
  ///
  /// In it, this message translates to:
  /// **'n. {number}'**
  String collectorNumber(String number);

  /// No description provided for @locationWithPageShort.
  ///
  /// In it, this message translates to:
  /// **'{location}, p. {page}'**
  String locationWithPageShort(String location, int page);

  /// No description provided for @locationWithPageLong.
  ///
  /// In it, this message translates to:
  /// **'{location}, pagina {page}'**
  String locationWithPageLong(String location, int page);

  /// No description provided for @positionOf.
  ///
  /// In it, this message translates to:
  /// **'{current} di {total}'**
  String positionOf(int current, int total);

  /// No description provided for @actionConfirm.
  ///
  /// In it, this message translates to:
  /// **'Conferma'**
  String get actionConfirm;

  /// No description provided for @actionCancel.
  ///
  /// In it, this message translates to:
  /// **'Annulla'**
  String get actionCancel;

  /// No description provided for @actionSave.
  ///
  /// In it, this message translates to:
  /// **'Salva'**
  String get actionSave;

  /// No description provided for @actionSkip.
  ///
  /// In it, this message translates to:
  /// **'Salta'**
  String get actionSkip;

  /// No description provided for @actionEdit.
  ///
  /// In it, this message translates to:
  /// **'Modifica'**
  String get actionEdit;

  /// No description provided for @actionDelete.
  ///
  /// In it, this message translates to:
  /// **'Elimina'**
  String get actionDelete;

  /// No description provided for @actionRetry.
  ///
  /// In it, this message translates to:
  /// **'Riprova'**
  String get actionRetry;

  /// No description provided for @actionClose.
  ///
  /// In it, this message translates to:
  /// **'Chiudi'**
  String get actionClose;

  /// No description provided for @actionBack.
  ///
  /// In it, this message translates to:
  /// **'Indietro'**
  String get actionBack;

  /// No description provided for @actionNotNow.
  ///
  /// In it, this message translates to:
  /// **'Non ora'**
  String get actionNotNow;

  /// No description provided for @actionImport.
  ///
  /// In it, this message translates to:
  /// **'Importa'**
  String get actionImport;

  /// No description provided for @actionExport.
  ///
  /// In it, this message translates to:
  /// **'Esporta'**
  String get actionExport;

  /// No description provided for @actionShare.
  ///
  /// In it, this message translates to:
  /// **'Condividi'**
  String get actionShare;

  /// No description provided for @actionSearch.
  ///
  /// In it, this message translates to:
  /// **'Cerca'**
  String get actionSearch;

  /// No description provided for @actionOther.
  ///
  /// In it, this message translates to:
  /// **'Altre'**
  String get actionOther;

  /// No description provided for @loading.
  ///
  /// In it, this message translates to:
  /// **'Caricamento…'**
  String get loading;

  /// No description provided for @errorGeneric.
  ///
  /// In it, this message translates to:
  /// **'Qualcosa è andato storto. Riprova.'**
  String get errorGeneric;

  /// No description provided for @errorNetwork.
  ///
  /// In it, this message translates to:
  /// **'Connessione non disponibile.'**
  String get errorNetwork;

  /// No description provided for @emptyList.
  ///
  /// In it, this message translates to:
  /// **'Niente da mostrare'**
  String get emptyList;

  /// No description provided for @placeholderTitle.
  ///
  /// In it, this message translates to:
  /// **'In costruzione'**
  String get placeholderTitle;

  /// No description provided for @placeholderBody.
  ///
  /// In it, this message translates to:
  /// **'Questa schermata arriva con {owner}.'**
  String placeholderBody(String owner);

  /// No description provided for @todoPendingConfirmTitle.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 carta da confermare} other{{count} carte da confermare}}'**
  String todoPendingConfirmTitle(int count);

  /// No description provided for @todoPendingConfirmSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Dall\'ultima scansione a raffica'**
  String get todoPendingConfirmSubtitle;

  /// No description provided for @todoSaleTitle.
  ///
  /// In it, this message translates to:
  /// **'{card} venduta su {marketplace}'**
  String todoSaleTitle(String card, String marketplace);

  /// No description provided for @todoSaleSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Rimuovila da {marketplace}'**
  String todoSaleSubtitle(String marketplace);

  /// No description provided for @todoDeckMissingSubtitle.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 carta mancante} other{{count} carte mancanti}}'**
  String todoDeckMissingSubtitle(int count);
}

class _CoreL10nDelegate extends LocalizationsDelegate<CoreL10n> {
  const _CoreL10nDelegate();

  @override
  Future<CoreL10n> load(Locale locale) {
    return SynchronousFuture<CoreL10n>(lookupCoreL10n(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['it'].contains(locale.languageCode);

  @override
  bool shouldReload(_CoreL10nDelegate old) => false;
}

CoreL10n lookupCoreL10n(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'it':
      return CoreL10nIt();
  }

  throw FlutterError(
    'CoreL10n.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
