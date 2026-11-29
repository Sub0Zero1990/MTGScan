import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'pricing_l10n_it.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of PricingL10n
/// returned by `PricingL10n.of(context)`.
///
/// Applications need to include `PricingL10n.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/pricing_l10n.dart';
///
/// return MaterialApp(
///   localizationsDelegates: PricingL10n.localizationsDelegates,
///   supportedLocales: PricingL10n.supportedLocales,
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
/// be consistent with the languages listed in the PricingL10n.supportedLocales
/// property.
abstract class PricingL10n {
  PricingL10n(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static PricingL10n of(BuildContext context) {
    return Localizations.of<PricingL10n>(context, PricingL10n)!;
  }

  static const LocalizationsDelegate<PricingL10n> delegate =
      _PricingL10nDelegate();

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

  /// No description provided for @priceTitle.
  ///
  /// In it, this message translates to:
  /// **'Prezzo'**
  String get priceTitle;

  /// No description provided for @priceYourPrice.
  ///
  /// In it, this message translates to:
  /// **'Il tuo prezzo'**
  String get priceYourPrice;

  /// No description provided for @priceAlignedToMarket.
  ///
  /// In it, this message translates to:
  /// **'Allineato al mercato'**
  String get priceAlignedToMarket;

  /// No description provided for @priceAboveMarket.
  ///
  /// In it, this message translates to:
  /// **'Sopra il mercato'**
  String get priceAboveMarket;

  /// No description provided for @priceBelowMarket.
  ///
  /// In it, this message translates to:
  /// **'Sotto il mercato'**
  String get priceBelowMarket;

  /// No description provided for @priceTapReference.
  ///
  /// In it, this message translates to:
  /// **'Tocca per usare un prezzo di riferimento'**
  String get priceTapReference;

  /// No description provided for @priceLowest.
  ///
  /// In it, this message translates to:
  /// **'Più basso'**
  String get priceLowest;

  /// No description provided for @priceTrend.
  ///
  /// In it, this message translates to:
  /// **'Trend'**
  String get priceTrend;

  /// No description provided for @priceRecentAverage.
  ///
  /// In it, this message translates to:
  /// **'Media recente'**
  String get priceRecentAverage;

  /// No description provided for @priceWhereToSell.
  ///
  /// In it, this message translates to:
  /// **'Dove la vendi'**
  String get priceWhereToSell;

  /// No description provided for @priceEstimatedNet.
  ///
  /// In it, this message translates to:
  /// **'Netto stimato {amount}'**
  String priceEstimatedNet(String amount);

  /// No description provided for @priceBestNet.
  ///
  /// In it, this message translates to:
  /// **'rende di più'**
  String get priceBestNet;

  /// No description provided for @priceSingleCopyHint.
  ///
  /// In it, this message translates to:
  /// **'È una sola copia: quando si vende su un sito ti proponiamo di toglierla dall\'altro.'**
  String get priceSingleCopyHint;

  /// No description provided for @priceSave.
  ///
  /// In it, this message translates to:
  /// **'Salva prezzo'**
  String get priceSave;

  /// No description provided for @priceNoData.
  ///
  /// In it, this message translates to:
  /// **'Prezzi non disponibili'**
  String get priceNoData;

  /// No description provided for @priceSaved.
  ///
  /// In it, this message translates to:
  /// **'Prezzo salvato'**
  String get priceSaved;

  /// No description provided for @priceInvalid.
  ///
  /// In it, this message translates to:
  /// **'Inserisci un prezzo valido, es. 38,50'**
  String get priceInvalid;

  /// No description provided for @priceItemNotFound.
  ///
  /// In it, this message translates to:
  /// **'Questa carta non è più nell\'inventario.'**
  String get priceItemNotFound;

  /// No description provided for @priceNoMarketplace.
  ///
  /// In it, this message translates to:
  /// **'Non in vendita su nessun sito'**
  String get priceNoMarketplace;

  /// No description provided for @priceFieldLabel.
  ///
  /// In it, this message translates to:
  /// **'Prezzo in euro'**
  String get priceFieldLabel;

  /// No description provided for @feesTitle.
  ///
  /// In it, this message translates to:
  /// **'Commissioni'**
  String get feesTitle;

  /// No description provided for @feesPercent.
  ///
  /// In it, this message translates to:
  /// **'Percentuale'**
  String get feesPercent;

  /// No description provided for @feesFixed.
  ///
  /// In it, this message translates to:
  /// **'Quota fissa'**
  String get feesFixed;

  /// No description provided for @feesMinimum.
  ///
  /// In it, this message translates to:
  /// **'Minimo'**
  String get feesMinimum;

  /// No description provided for @feesConditionMultipliers.
  ///
  /// In it, this message translates to:
  /// **'Moltiplicatori per condizione'**
  String get feesConditionMultipliers;

  /// No description provided for @feesRounding.
  ///
  /// In it, this message translates to:
  /// **'Arrotondamento'**
  String get feesRounding;

  /// No description provided for @feesSaved.
  ///
  /// In it, this message translates to:
  /// **'Commissioni salvate'**
  String get feesSaved;

  /// No description provided for @feesIntro.
  ///
  /// In it, this message translates to:
  /// **'Servono a stimare quanto incassi davvero. Sono tariffe indicative: controlla quelle aggiornate sul sito di ogni marketplace.'**
  String get feesIntro;

  /// No description provided for @feesExample.
  ///
  /// In it, this message translates to:
  /// **'Su {gross} incassi {net}'**
  String feesExample(String gross, String net);

  /// No description provided for @feesMultipliersHint.
  ///
  /// In it, this message translates to:
  /// **'Quanto vale una copia rispetto a una Near Mint.'**
  String get feesMultipliersHint;

  /// No description provided for @feesStrategies.
  ///
  /// In it, this message translates to:
  /// **'Strategie di prezzo'**
  String get feesStrategies;

  /// No description provided for @feesQuickDiscount.
  ///
  /// In it, this message translates to:
  /// **'Rapida: sotto il più basso del'**
  String get feesQuickDiscount;

  /// No description provided for @feesMaxMarkup.
  ///
  /// In it, this message translates to:
  /// **'Massimo: sopra il trend del'**
  String get feesMaxMarkup;

  /// No description provided for @feesRoundingStep.
  ///
  /// In it, this message translates to:
  /// **'Arrotonda a'**
  String get feesRoundingStep;

  /// No description provided for @feesRoundingHint.
  ///
  /// In it, this message translates to:
  /// **'Sotto 1 € i prezzi restano al centesimo.'**
  String get feesRoundingHint;

  /// No description provided for @feesInvalidValue.
  ///
  /// In it, this message translates to:
  /// **'Valore non valido'**
  String get feesInvalidValue;

  /// No description provided for @feesFixErrors.
  ///
  /// In it, this message translates to:
  /// **'Correggi i valori evidenziati'**
  String get feesFixErrors;

  /// No description provided for @feesRestoreDefaults.
  ///
  /// In it, this message translates to:
  /// **'Ripristina valori consigliati'**
  String get feesRestoreDefaults;

  /// No description provided for @feesSave.
  ///
  /// In it, this message translates to:
  /// **'Salva'**
  String get feesSave;
}

class _PricingL10nDelegate extends LocalizationsDelegate<PricingL10n> {
  const _PricingL10nDelegate();

  @override
  Future<PricingL10n> load(Locale locale) {
    return SynchronousFuture<PricingL10n>(lookupPricingL10n(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['it'].contains(locale.languageCode);

  @override
  bool shouldReload(_PricingL10nDelegate old) => false;
}

PricingL10n lookupPricingL10n(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'it':
      return PricingL10nIt();
  }

  throw FlutterError(
    'PricingL10n.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
