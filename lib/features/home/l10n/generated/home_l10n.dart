import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'home_l10n_it.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of HomeL10n
/// returned by `HomeL10n.of(context)`.
///
/// Applications need to include `HomeL10n.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/home_l10n.dart';
///
/// return MaterialApp(
///   localizationsDelegates: HomeL10n.localizationsDelegates,
///   supportedLocales: HomeL10n.supportedLocales,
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
/// be consistent with the languages listed in the HomeL10n.supportedLocales
/// property.
abstract class HomeL10n {
  HomeL10n(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static HomeL10n of(BuildContext context) {
    return Localizations.of<HomeL10n>(context, HomeL10n)!;
  }

  static const LocalizationsDelegate<HomeL10n> delegate = _HomeL10nDelegate();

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

  /// No description provided for @homeGreeting.
  ///
  /// In it, this message translates to:
  /// **'Ciao {name}'**
  String homeGreeting(String name);

  /// No description provided for @homeGreetingAnonymous.
  ///
  /// In it, this message translates to:
  /// **'Ciao'**
  String get homeGreetingAnonymous;

  /// No description provided for @homeTitle.
  ///
  /// In it, this message translates to:
  /// **'La tua collezione'**
  String get homeTitle;

  /// No description provided for @homeSettingsTooltip.
  ///
  /// In it, this message translates to:
  /// **'Impostazioni'**
  String get homeSettingsTooltip;

  /// No description provided for @homeReadyToSell.
  ///
  /// In it, this message translates to:
  /// **'Pronte da vendere'**
  String get homeReadyToSell;

  /// No description provided for @homeReadyToSellSubtitle.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 carta con prezzo suggerito} other{{count} carte con prezzo suggerito}}'**
  String homeReadyToSellSubtitle(int count);

  /// No description provided for @homeReviewAndPublish.
  ///
  /// In it, this message translates to:
  /// **'Rivedi e pubblica'**
  String get homeReviewAndPublish;

  /// No description provided for @homeStatToSell.
  ///
  /// In it, this message translates to:
  /// **'Da vendere'**
  String get homeStatToSell;

  /// No description provided for @homeStatToKeep.
  ///
  /// In it, this message translates to:
  /// **'Da tenere'**
  String get homeStatToKeep;

  /// No description provided for @homeStatInDeck.
  ///
  /// In it, this message translates to:
  /// **'In mazzo'**
  String get homeStatInDeck;

  /// No description provided for @homeTodoTitle.
  ///
  /// In it, this message translates to:
  /// **'Da fare'**
  String get homeTodoTitle;

  /// No description provided for @homeTodoEmpty.
  ///
  /// In it, this message translates to:
  /// **'Tutto in ordine: niente da fare.'**
  String get homeTodoEmpty;

  /// No description provided for @homeEmptyCollection.
  ///
  /// In it, this message translates to:
  /// **'La collezione è vuota. Tocca Scansiona per aggiungere le prime carte.'**
  String get homeEmptyCollection;

  /// No description provided for @homeBulkLot.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{Lotto bulk: 1 carta} other{Lotto bulk: {count} carte}}'**
  String homeBulkLot(int count);
}

class _HomeL10nDelegate extends LocalizationsDelegate<HomeL10n> {
  const _HomeL10nDelegate();

  @override
  Future<HomeL10n> load(Locale locale) {
    return SynchronousFuture<HomeL10n>(lookupHomeL10n(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['it'].contains(locale.languageCode);

  @override
  bool shouldReload(_HomeL10nDelegate old) => false;
}

HomeL10n lookupHomeL10n(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'it':
      return HomeL10nIt();
  }

  throw FlutterError(
    'HomeL10n.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
