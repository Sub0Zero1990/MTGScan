import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'catalog_l10n_it.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of CatalogL10n
/// returned by `CatalogL10n.of(context)`.
///
/// Applications need to include `CatalogL10n.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/catalog_l10n.dart';
///
/// return MaterialApp(
///   localizationsDelegates: CatalogL10n.localizationsDelegates,
///   supportedLocales: CatalogL10n.supportedLocales,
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
/// be consistent with the languages listed in the CatalogL10n.supportedLocales
/// property.
abstract class CatalogL10n {
  CatalogL10n(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static CatalogL10n of(BuildContext context) {
    return Localizations.of<CatalogL10n>(context, CatalogL10n)!;
  }

  static const LocalizationsDelegate<CatalogL10n> delegate =
      _CatalogL10nDelegate();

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

  /// No description provided for @catalogSearchTitle.
  ///
  /// In it, this message translates to:
  /// **'Cerca carta'**
  String get catalogSearchTitle;

  /// No description provided for @catalogSearchHint.
  ///
  /// In it, this message translates to:
  /// **'Nome della carta'**
  String get catalogSearchHint;

  /// No description provided for @catalogNoResults.
  ///
  /// In it, this message translates to:
  /// **'Nessuna carta trovata'**
  String get catalogNoResults;

  /// No description provided for @catalogPrints.
  ///
  /// In it, this message translates to:
  /// **'Stampe'**
  String get catalogPrints;

  /// No description provided for @catalogSelectPrint.
  ///
  /// In it, this message translates to:
  /// **'Scegli la stampa'**
  String get catalogSelectPrint;

  /// No description provided for @catalogOffline.
  ///
  /// In it, this message translates to:
  /// **'Sei offline: mostro solo le carte già in cache.'**
  String get catalogOffline;

  /// No description provided for @catalogIndexUpdating.
  ///
  /// In it, this message translates to:
  /// **'Aggiornamento dell\'indice dei nomi…'**
  String get catalogIndexUpdating;

  /// No description provided for @catalogSearchEmpty.
  ///
  /// In it, this message translates to:
  /// **'Scrivi il nome di una carta, anche in italiano o con qualche errore.'**
  String get catalogSearchEmpty;

  /// No description provided for @catalogSuggestions.
  ///
  /// In it, this message translates to:
  /// **'Carte'**
  String get catalogSuggestions;

  /// No description provided for @catalogPrintsCount.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 stampa} other{{count} stampe}}'**
  String catalogPrintsCount(int count);

  /// Riga sotto il nome della stampa: codice set, collector number, lingua (es. WOT · n. 25 · IT).
  ///
  /// In it, this message translates to:
  /// **'{set} · n. {number} · {language}'**
  String catalogPrintSubtitle(String set, String number, String language);

  /// No description provided for @catalogPriceTrend.
  ///
  /// In it, this message translates to:
  /// **'trend'**
  String get catalogPriceTrend;

  /// No description provided for @catalogChangeCard.
  ///
  /// In it, this message translates to:
  /// **'Cambia carta'**
  String get catalogChangeCard;
}

class _CatalogL10nDelegate extends LocalizationsDelegate<CatalogL10n> {
  const _CatalogL10nDelegate();

  @override
  Future<CatalogL10n> load(Locale locale) {
    return SynchronousFuture<CatalogL10n>(lookupCatalogL10n(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['it'].contains(locale.languageCode);

  @override
  bool shouldReload(_CatalogL10nDelegate old) => false;
}

CatalogL10n lookupCatalogL10n(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'it':
      return CatalogL10nIt();
  }

  throw FlutterError(
    'CatalogL10n.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
