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
