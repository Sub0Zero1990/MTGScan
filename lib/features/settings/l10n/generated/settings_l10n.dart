import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'settings_l10n_it.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of SettingsL10n
/// returned by `SettingsL10n.of(context)`.
///
/// Applications need to include `SettingsL10n.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/settings_l10n.dart';
///
/// return MaterialApp(
///   localizationsDelegates: SettingsL10n.localizationsDelegates,
///   supportedLocales: SettingsL10n.supportedLocales,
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
/// be consistent with the languages listed in the SettingsL10n.supportedLocales
/// property.
abstract class SettingsL10n {
  SettingsL10n(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static SettingsL10n of(BuildContext context) {
    return Localizations.of<SettingsL10n>(context, SettingsL10n)!;
  }

  static const LocalizationsDelegate<SettingsL10n> delegate =
      _SettingsL10nDelegate();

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

  /// No description provided for @settingsTitle.
  ///
  /// In it, this message translates to:
  /// **'Impostazioni'**
  String get settingsTitle;

  /// No description provided for @settingsSectionAccounts.
  ///
  /// In it, this message translates to:
  /// **'Account collegati'**
  String get settingsSectionAccounts;

  /// No description provided for @settingsCardTrader.
  ///
  /// In it, this message translates to:
  /// **'CardTrader'**
  String get settingsCardTrader;

  /// No description provided for @settingsOpenRouter.
  ///
  /// In it, this message translates to:
  /// **'OpenRouter'**
  String get settingsOpenRouter;

  /// No description provided for @settingsSectionCollection.
  ///
  /// In it, this message translates to:
  /// **'Collezione'**
  String get settingsSectionCollection;

  /// No description provided for @settingsLocations.
  ///
  /// In it, this message translates to:
  /// **'Posizioni'**
  String get settingsLocations;

  /// No description provided for @settingsBackup.
  ///
  /// In it, this message translates to:
  /// **'Backup e ripristino'**
  String get settingsBackup;

  /// No description provided for @settingsSectionSelling.
  ///
  /// In it, this message translates to:
  /// **'Vendita'**
  String get settingsSectionSelling;

  /// No description provided for @settingsFees.
  ///
  /// In it, this message translates to:
  /// **'Commissioni e prezzi'**
  String get settingsFees;

  /// No description provided for @settingsSectionAbout.
  ///
  /// In it, this message translates to:
  /// **'Informazioni'**
  String get settingsSectionAbout;

  /// No description provided for @settingsVersion.
  ///
  /// In it, this message translates to:
  /// **'Versione {version}'**
  String settingsVersion(String version);

  /// No description provided for @settingsConnected.
  ///
  /// In it, this message translates to:
  /// **'Collegato'**
  String get settingsConnected;

  /// No description provided for @settingsNotConnected.
  ///
  /// In it, this message translates to:
  /// **'Non collegato'**
  String get settingsNotConnected;

  /// No description provided for @settingsUserName.
  ///
  /// In it, this message translates to:
  /// **'Il tuo nome'**
  String get settingsUserName;

  /// No description provided for @settingsUserNameHint.
  ///
  /// In it, this message translates to:
  /// **'Per il saluto in Home'**
  String get settingsUserNameHint;

  /// No description provided for @settingsUserNameDialogTitle.
  ///
  /// In it, this message translates to:
  /// **'Come ti chiami?'**
  String get settingsUserNameDialogTitle;

  /// No description provided for @settingsUserNameSave.
  ///
  /// In it, this message translates to:
  /// **'Salva'**
  String get settingsUserNameSave;

  /// No description provided for @settingsUserNameCancel.
  ///
  /// In it, this message translates to:
  /// **'Annulla'**
  String get settingsUserNameCancel;

  /// No description provided for @settingsSectionPrices.
  ///
  /// In it, this message translates to:
  /// **'Prezzi'**
  String get settingsSectionPrices;

  /// No description provided for @settingsPriceGuide.
  ///
  /// In it, this message translates to:
  /// **'Listino prezzi Cardmarket'**
  String get settingsPriceGuide;

  /// No description provided for @settingsPriceGuideNever.
  ///
  /// In it, this message translates to:
  /// **'Mai scaricato'**
  String get settingsPriceGuideNever;

  /// No description provided for @settingsPriceGuideUpdated.
  ///
  /// In it, this message translates to:
  /// **'Aggiornato il {date}'**
  String settingsPriceGuideUpdated(String date);

  /// No description provided for @settingsPriceGuideFailed.
  ///
  /// In it, this message translates to:
  /// **'Ultimo tentativo non riuscito'**
  String get settingsPriceGuideFailed;

  /// No description provided for @settingsPriceGuideRefresh.
  ///
  /// In it, this message translates to:
  /// **'Aggiorna ora'**
  String get settingsPriceGuideRefresh;

  /// No description provided for @settingsPriceGuideRefreshed.
  ///
  /// In it, this message translates to:
  /// **'Listino prezzi aggiornato'**
  String get settingsPriceGuideRefreshed;

  /// No description provided for @settingsPriceGuideNotModified.
  ///
  /// In it, this message translates to:
  /// **'Il listino prezzi è già aggiornato'**
  String get settingsPriceGuideNotModified;

  /// No description provided for @settingsPriceGuideRefreshFailed.
  ///
  /// In it, this message translates to:
  /// **'Aggiornamento non riuscito. Controlla la connessione.'**
  String get settingsPriceGuideRefreshFailed;

  /// No description provided for @settingsMobileData.
  ///
  /// In it, this message translates to:
  /// **'Consenti download su rete mobile'**
  String get settingsMobileData;

  /// No description provided for @settingsMobileDataHint.
  ///
  /// In it, this message translates to:
  /// **'Il listino (circa 27 MB) si aggiorna da solo una volta al giorno, di norma solo con il Wi-Fi.'**
  String get settingsMobileDataHint;

  /// No description provided for @settingsQuickConfirm.
  ///
  /// In it, this message translates to:
  /// **'Swipe a destra / conferma rapida'**
  String get settingsQuickConfirm;

  /// No description provided for @settingsQuickConfirmHint.
  ///
  /// In it, this message translates to:
  /// **'Dove vanno le carte da confermare con lo swipe a destra e con «Conferma tutte» dello scanner.'**
  String get settingsQuickConfirmHint;
}

class _SettingsL10nDelegate extends LocalizationsDelegate<SettingsL10n> {
  const _SettingsL10nDelegate();

  @override
  Future<SettingsL10n> load(Locale locale) {
    return SynchronousFuture<SettingsL10n>(lookupSettingsL10n(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['it'].contains(locale.languageCode);

  @override
  bool shouldReload(_SettingsL10nDelegate old) => false;
}

SettingsL10n lookupSettingsL10n(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'it':
      return SettingsL10nIt();
  }

  throw FlutterError(
    'SettingsL10n.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
