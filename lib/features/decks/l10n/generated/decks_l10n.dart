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

  /// No description provided for @decksCount.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =0{Nessun mazzo} =1{1 mazzo} other{{count} mazzi}}'**
  String decksCount(int count);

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

  /// No description provided for @decksPasteSheetTitle.
  ///
  /// In it, this message translates to:
  /// **'Incolla la lista'**
  String get decksPasteSheetTitle;

  /// No description provided for @decksPasteSheetHint.
  ///
  /// In it, this message translates to:
  /// **'1 Atraxa, Praetors\' Voice\n1 Sol Ring (CMM) 410\n…'**
  String get decksPasteSheetHint;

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

  /// No description provided for @decksIdeasBannerSubtitleEmpty.
  ///
  /// In it, this message translates to:
  /// **'Scopri cosa costruire con le tue carte'**
  String get decksIdeasBannerSubtitleEmpty;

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

  /// No description provided for @decksMissingCount.
  ///
  /// In it, this message translates to:
  /// **'{count} mancanti'**
  String decksMissingCount(int count);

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

  /// No description provided for @deckWantlistSubject.
  ///
  /// In it, this message translates to:
  /// **'Wantlist – {deck}'**
  String deckWantlistSubject(String deck);

  /// No description provided for @deckWantlistNothing.
  ///
  /// In it, this message translates to:
  /// **'Non manca nessuna carta: niente da esportare.'**
  String get deckWantlistNothing;

  /// No description provided for @deckNotFound.
  ///
  /// In it, this message translates to:
  /// **'Mazzo non trovato.'**
  String get deckNotFound;

  /// No description provided for @deckMissingEmpty.
  ///
  /// In it, this message translates to:
  /// **'Hai tutte le carte del mazzo.'**
  String get deckMissingEmpty;

  /// No description provided for @deckNoPrice.
  ///
  /// In it, this message translates to:
  /// **'n.d.'**
  String get deckNoPrice;

  /// No description provided for @deckProtectedEmpty.
  ///
  /// In it, this message translates to:
  /// **'Nessuna carta del mazzo in collezione.'**
  String get deckProtectedEmpty;

  /// No description provided for @deckProtectedHeld.
  ///
  /// In it, this message translates to:
  /// **'Da vendere · trattenuta'**
  String get deckProtectedHeld;

  /// No description provided for @deckProtectedOtherDeck.
  ///
  /// In it, this message translates to:
  /// **'In un altro mazzo'**
  String get deckProtectedOtherDeck;

  /// No description provided for @deckProtectedOff.
  ///
  /// In it, this message translates to:
  /// **'Protezione disattivata: le copie Da vendere possono andare negli annunci.'**
  String get deckProtectedOff;

  /// No description provided for @deckUpgradeIntro.
  ///
  /// In it, this message translates to:
  /// **'Carte che hai già e non sono nel mazzo, nei suoi colori.'**
  String get deckUpgradeIntro;

  /// No description provided for @deckUpgradeEmpty.
  ///
  /// In it, this message translates to:
  /// **'Nessun upgrade tra le tue carte.'**
  String get deckUpgradeEmpty;

  /// No description provided for @deckUpgradeGameChanger.
  ///
  /// In it, this message translates to:
  /// **'Game Changer'**
  String get deckUpgradeGameChanger;

  /// No description provided for @deckUpgradeGameChangerBracket.
  ///
  /// In it, this message translates to:
  /// **'Game Changer · bracket {bracket}'**
  String deckUpgradeGameChangerBracket(int bracket);

  /// No description provided for @deckUpgradeStaple.
  ///
  /// In it, this message translates to:
  /// **'Staple Commander'**
  String get deckUpgradeStaple;

  /// No description provided for @deckUpgradeValue.
  ///
  /// In it, this message translates to:
  /// **'Di valore'**
  String get deckUpgradeValue;

  /// No description provided for @deckMenuTooltip.
  ///
  /// In it, this message translates to:
  /// **'Opzioni del mazzo'**
  String get deckMenuTooltip;

  /// No description provided for @deckMenuProtect.
  ///
  /// In it, this message translates to:
  /// **'Tieni le carte fuori dagli annunci'**
  String get deckMenuProtect;

  /// No description provided for @deckMenuDelete.
  ///
  /// In it, this message translates to:
  /// **'Elimina mazzo'**
  String get deckMenuDelete;

  /// No description provided for @deckDeleteTitle.
  ///
  /// In it, this message translates to:
  /// **'Eliminare {name}?'**
  String deckDeleteTitle(String name);

  /// No description provided for @deckDeleteBody.
  ///
  /// In it, this message translates to:
  /// **'Le carte assegnate al mazzo tornano Da tenere.'**
  String get deckDeleteBody;

  /// No description provided for @deckBracketTitle.
  ///
  /// In it, this message translates to:
  /// **'Bracket {bracket} (stimato)'**
  String deckBracketTitle(int bracket);

  /// No description provided for @deckBracketGameChangers.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 Game Changer} other{{count} Game Changer}}: {cards}'**
  String deckBracketGameChangers(int count, String cards);

  /// No description provided for @deckBracketTooManyGameChangers.
  ///
  /// In it, this message translates to:
  /// **'Più di 3 Game Changer ({count}): {cards}'**
  String deckBracketTooManyGameChangers(int count, String cards);

  /// No description provided for @deckBracketMassLandDenial.
  ///
  /// In it, this message translates to:
  /// **'Mass land denial: {cards}'**
  String deckBracketMassLandDenial(String cards);

  /// No description provided for @deckBracketExtraTurns.
  ///
  /// In it, this message translates to:
  /// **'Turni extra (pochi): {cards}'**
  String deckBracketExtraTurns(String cards);

  /// No description provided for @deckBracketManyExtraTurns.
  ///
  /// In it, this message translates to:
  /// **'Molti turni extra, concatenabili: {cards}'**
  String deckBracketManyExtraTurns(String cards);

  /// No description provided for @deckBracketNone.
  ///
  /// In it, this message translates to:
  /// **'Nessun Game Changer, mass land denial o turno extra.'**
  String get deckBracketNone;

  /// No description provided for @deckBracketIntent.
  ///
  /// In it, this message translates to:
  /// **'Stima automatica dalla lista: i bracket 1 e 5 dipendono dall\'intento del mazzo e le combo a 2 carte non sono controllate.'**
  String get deckBracketIntent;

  /// No description provided for @deckLegalityTitle.
  ///
  /// In it, this message translates to:
  /// **'Legalità · {format}'**
  String deckLegalityTitle(String format);

  /// No description provided for @deckLegalityOk.
  ///
  /// In it, this message translates to:
  /// **'Nessun problema trovato.'**
  String get deckLegalityOk;

  /// No description provided for @deckLegalityBanned.
  ///
  /// In it, this message translates to:
  /// **'{card}: bandita'**
  String deckLegalityBanned(String card);

  /// No description provided for @deckLegalityNotLegal.
  ///
  /// In it, this message translates to:
  /// **'{card}: non legale nel formato'**
  String deckLegalityNotLegal(String card);

  /// No description provided for @deckLegalityTooManyCopies.
  ///
  /// In it, this message translates to:
  /// **'{card}: {count} copie'**
  String deckLegalityTooManyCopies(String card, int count);

  /// No description provided for @deckLegalityDeckSize.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{Il mazzo ha 1 carta} other{Il mazzo ha {count} carte}}'**
  String deckLegalityDeckSize(int count);

  /// No description provided for @deckLegalitySideboardSize.
  ///
  /// In it, this message translates to:
  /// **'Sideboard di {count} carte (massimo 15)'**
  String deckLegalitySideboardSize(int count);

  /// No description provided for @deckLegalityColorIdentity.
  ///
  /// In it, this message translates to:
  /// **'{card}: fuori dall\'identità di colore'**
  String deckLegalityColorIdentity(String card);

  /// No description provided for @deckLegalityNoCommander.
  ///
  /// In it, this message translates to:
  /// **'Manca il comandante'**
  String get deckLegalityNoCommander;

  /// No description provided for @deckLegalityUnresolved.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 carta non verificata} other{{count} carte non verificate}}'**
  String deckLegalityUnresolved(int count);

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

  /// No description provided for @deckImportLoading.
  ///
  /// In it, this message translates to:
  /// **'Leggo il mazzo…'**
  String get deckImportLoading;

  /// No description provided for @deckImportListHint.
  ///
  /// In it, this message translates to:
  /// **'Incolla un link Moxfield o la lista del mazzo'**
  String get deckImportListHint;

  /// No description provided for @deckImportRead.
  ///
  /// In it, this message translates to:
  /// **'Leggi'**
  String get deckImportRead;

  /// No description provided for @deckImportNameLabel.
  ///
  /// In it, this message translates to:
  /// **'Nome del mazzo'**
  String get deckImportNameLabel;

  /// No description provided for @deckImportDefaultName.
  ///
  /// In it, this message translates to:
  /// **'Mazzo importato'**
  String get deckImportDefaultName;

  /// No description provided for @deckImportFormatLabel.
  ///
  /// In it, this message translates to:
  /// **'Formato'**
  String get deckImportFormatLabel;

  /// No description provided for @deckImportCards.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 carta} other{{count} carte}}'**
  String deckImportCards(int count);

  /// No description provided for @deckImportCommanders.
  ///
  /// In it, this message translates to:
  /// **'Comandante: {names}'**
  String deckImportCommanders(String names);

  /// No description provided for @deckImportUnresolved.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 carta non trovata nel catalogo (esclusa)} other{{count} carte non trovate nel catalogo (escluse)}}'**
  String deckImportUnresolved(int count);

  /// No description provided for @deckImportEmpty.
  ///
  /// In it, this message translates to:
  /// **'Nessuna carta riconosciuta: controlla la lista.'**
  String get deckImportEmpty;

  /// No description provided for @deckImportUnsupportedLink.
  ///
  /// In it, this message translates to:
  /// **'Link non supportato: incolla la lista.'**
  String get deckImportUnsupportedLink;

  /// No description provided for @deckImportNotFound.
  ///
  /// In it, this message translates to:
  /// **'Mazzo Moxfield non trovato o privato: incolla la lista.'**
  String get deckImportNotFound;

  /// No description provided for @deckImportBlocked.
  ///
  /// In it, this message translates to:
  /// **'Moxfield non risponde all\'app (protezione anti-bot o formato cambiato): incolla la lista.'**
  String get deckImportBlocked;

  /// No description provided for @deckImportNetworkError.
  ///
  /// In it, this message translates to:
  /// **'Connessione non riuscita: riprova o incolla la lista.'**
  String get deckImportNetworkError;

  /// No description provided for @deckImportFailed.
  ///
  /// In it, this message translates to:
  /// **'Lettura della lista non riuscita: riprova.'**
  String get deckImportFailed;

  /// No description provided for @deckSaveFailed.
  ///
  /// In it, this message translates to:
  /// **'Salvataggio del mazzo non riuscito: riprova.'**
  String get deckSaveFailed;

  /// No description provided for @deckSectionCommander.
  ///
  /// In it, this message translates to:
  /// **'Comandante'**
  String get deckSectionCommander;

  /// No description provided for @deckSectionMainboard.
  ///
  /// In it, this message translates to:
  /// **'Mazzo'**
  String get deckSectionMainboard;

  /// No description provided for @deckSectionSideboard.
  ///
  /// In it, this message translates to:
  /// **'Sideboard'**
  String get deckSectionSideboard;

  /// No description provided for @deckSectionMaybeboard.
  ///
  /// In it, this message translates to:
  /// **'Forse'**
  String get deckSectionMaybeboard;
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
