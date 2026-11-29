import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'decks_l10n_it.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of DecksL10n
/// returned by `DecksL10n.of(context)`.
///
/// Applications need to include `DecksL10n.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/decks_l10n.dart';
///
/// return MaterialApp(
///   localizationsDelegates: DecksL10n.localizationsDelegates,
///   supportedLocales: DecksL10n.supportedLocales,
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
/// be consistent with the languages listed in the DecksL10n.supportedLocales
/// property.
abstract class DecksL10n {
  DecksL10n(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static DecksL10n of(BuildContext context) {
    return Localizations.of<DecksL10n>(context, DecksL10n)!;
  }

  static const LocalizationsDelegate<DecksL10n> delegate = _DecksL10nDelegate();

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

  /// No description provided for @decksTitle.
  ///
  /// In it, this message translates to:
  /// **'Mazzi'**
  String get decksTitle;

  /// No description provided for @decksFromSource.
  ///
  /// In it, this message translates to:
  /// **'{count} da {source}'**
  String decksFromSource(int count, String source);

  /// No description provided for @decksImportHint.
  ///
  /// In it, this message translates to:
  /// **'Incolla link o lista Moxfield'**
  String get decksImportHint;

  /// No description provided for @decksImport.
  ///
  /// In it, this message translates to:
  /// **'Importa'**
  String get decksImport;

  /// No description provided for @decksIdeasBanner.
  ///
  /// In it, this message translates to:
  /// **'Idee di mazzo'**
  String get decksIdeasBanner;

  /// No description provided for @decksIdeasBannerSubtitle.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 mazzo che puoi quasi costruire} other{{count} mazzi che puoi quasi costruire}}'**
  String decksIdeasBannerSubtitle(int count);

  /// No description provided for @decksProtectedInfo.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 carta dei tuoi mazzi resta fuori dagli annunci.} other{{count} carte dei tuoi mazzi restano fuori dagli annunci.}}'**
  String decksProtectedInfo(int count);

  /// No description provided for @decksBracket.
  ///
  /// In it, this message translates to:
  /// **'Bracket {bracket}'**
  String decksBracket(int bracket);

  /// No description provided for @decksBracketEstimated.
  ///
  /// In it, this message translates to:
  /// **'Bracket {bracket} (stimato)'**
  String decksBracketEstimated(int bracket);

  /// No description provided for @decksLegal.
  ///
  /// In it, this message translates to:
  /// **'Legale'**
  String get decksLegal;

  /// No description provided for @decksNotLegal.
  ///
  /// In it, this message translates to:
  /// **'Non legale'**
  String get decksNotLegal;

  /// No description provided for @decksOwnedOf.
  ///
  /// In it, this message translates to:
  /// **'{owned} di {total} in collezione'**
  String decksOwnedOf(int owned, int total);

  /// No description provided for @decksMissingCost.
  ///
  /// In it, this message translates to:
  /// **'{count} mancanti · {cost}'**
  String decksMissingCost(int count, String cost);

  /// No description provided for @decksComplete.
  ///
  /// In it, this message translates to:
  /// **'Completo'**
  String get decksComplete;

  /// No description provided for @decksEmpty.
  ///
  /// In it, this message translates to:
  /// **'Nessun mazzo: incolla una lista per iniziare.'**
  String get decksEmpty;

  /// No description provided for @deckTabMissing.
  ///
  /// In it, this message translates to:
  /// **'Mancanti {count}'**
  String deckTabMissing(int count);

  /// No description provided for @deckTabProtected.
  ///
  /// In it, this message translates to:
  /// **'Protette {count}'**
  String deckTabProtected(int count);

  /// No description provided for @deckTabUpgrade.
  ///
  /// In it, this message translates to:
  /// **'Upgrade'**
  String get deckTabUpgrade;

  /// No description provided for @deckCompletionCost.
  ///
  /// In it, this message translates to:
  /// **'Completarlo costa'**
  String get deckCompletionCost;

  /// No description provided for @deckCheaper.
  ///
  /// In it, this message translates to:
  /// **'conviene'**
  String get deckCheaper;

  /// No description provided for @deckExportWantlist.
  ///
  /// In it, this message translates to:
  /// **'Esporta wantlist'**
  String get deckExportWantlist;

  /// No description provided for @deckImportTitle.
  ///
  /// In it, this message translates to:
  /// **'Importa mazzo'**
  String get deckImportTitle;

  /// No description provided for @deckImportPasteFallback.
  ///
  /// In it, this message translates to:
  /// **'Non riesco a leggere il link: incolla la lista.'**
  String get deckImportPasteFallback;

  /// No description provided for @deckImportUnparsed.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 riga non riconosciuta} other{{count} righe non riconosciute}}'**
  String deckImportUnparsed(int count);

  /// No description provided for @deckImportSave.
  ///
  /// In it, this message translates to:
  /// **'Salva mazzo'**
  String get deckImportSave;
}

class _DecksL10nDelegate extends LocalizationsDelegate<DecksL10n> {
  const _DecksL10nDelegate();

  @override
  Future<DecksL10n> load(Locale locale) {
    return SynchronousFuture<DecksL10n>(lookupDecksL10n(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['it'].contains(locale.languageCode);

  @override
  bool shouldReload(_DecksL10nDelegate old) => false;
}

DecksL10n lookupDecksL10n(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'it':
      return DecksL10nIt();
  }

  throw FlutterError(
    'DecksL10n.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
