import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'ai_l10n_it.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AiL10n
/// returned by `AiL10n.of(context)`.
///
/// Applications need to include `AiL10n.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/ai_l10n.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AiL10n.localizationsDelegates,
///   supportedLocales: AiL10n.supportedLocales,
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
/// be consistent with the languages listed in the AiL10n.supportedLocales
/// property.
abstract class AiL10n {
  AiL10n(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AiL10n of(BuildContext context) {
    return Localizations.of<AiL10n>(context, AiL10n)!;
  }

  static const LocalizationsDelegate<AiL10n> delegate = _AiL10nDelegate();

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

  /// No description provided for @aiIdeasTitle.
  ///
  /// In it, this message translates to:
  /// **'Idee di mazzo'**
  String get aiIdeasTitle;

  /// No description provided for @aiIdeasSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Mazzi che puoi quasi costruire con le tue {count} carte.'**
  String aiIdeasSubtitle(int count);

  /// No description provided for @aiConnected.
  ///
  /// In it, this message translates to:
  /// **'OpenRouter collegato'**
  String get aiConnected;

  /// No description provided for @aiNotConnected.
  ///
  /// In it, this message translates to:
  /// **'OpenRouter non collegato'**
  String get aiNotConnected;

  /// No description provided for @aiFilterCommander.
  ///
  /// In it, this message translates to:
  /// **'Commander'**
  String get aiFilterCommander;

  /// No description provided for @aiFilterModern.
  ///
  /// In it, this message translates to:
  /// **'Modern'**
  String get aiFilterModern;

  /// No description provided for @aiFilterBudget.
  ///
  /// In it, this message translates to:
  /// **'Fino a {amount}'**
  String aiFilterBudget(String amount);

  /// No description provided for @aiOwnedOf.
  ///
  /// In it, this message translates to:
  /// **'{owned} di {total} già tue'**
  String aiOwnedOf(int owned, int total);

  /// No description provided for @aiCompleteCost.
  ///
  /// In it, this message translates to:
  /// **'Completarlo {cost}'**
  String aiCompleteCost(String cost);

  /// No description provided for @aiCompleteCostUnknown.
  ///
  /// In it, this message translates to:
  /// **'Costo non disponibile'**
  String get aiCompleteCostUnknown;

  /// No description provided for @aiAlreadyComplete.
  ///
  /// In it, this message translates to:
  /// **'Hai già tutto'**
  String get aiAlreadyComplete;

  /// No description provided for @aiAskHint.
  ///
  /// In it, this message translates to:
  /// **'Chiedi: draghi sotto i 20 €'**
  String get aiAskHint;

  /// No description provided for @aiAskSend.
  ///
  /// In it, this message translates to:
  /// **'Invia'**
  String get aiAskSend;

  /// No description provided for @aiGenerating.
  ///
  /// In it, this message translates to:
  /// **'Sto pensando a qualche idea…'**
  String get aiGenerating;

  /// No description provided for @aiError.
  ///
  /// In it, this message translates to:
  /// **'L\'IA non ha risposto. Riprova.'**
  String get aiError;

  /// No description provided for @aiRetry.
  ///
  /// In it, this message translates to:
  /// **'Riprova'**
  String get aiRetry;

  /// No description provided for @aiNewIdeas.
  ///
  /// In it, this message translates to:
  /// **'Nuove idee'**
  String get aiNewIdeas;

  /// No description provided for @aiQuestionResults.
  ///
  /// In it, this message translates to:
  /// **'Idee per: {question}'**
  String aiQuestionResults(String question);

  /// No description provided for @aiClearQuestion.
  ///
  /// In it, this message translates to:
  /// **'Torna alle idee'**
  String get aiClearQuestion;

  /// No description provided for @aiEmptyTitle.
  ///
  /// In it, this message translates to:
  /// **'Nessuna idea adatta'**
  String get aiEmptyTitle;

  /// No description provided for @aiEmptyBody.
  ///
  /// In it, this message translates to:
  /// **'L\'IA non ha proposto mazzi validi con questi filtri. Prova a cambiarli o a chiedere qualcosa di diverso.'**
  String get aiEmptyBody;

  /// No description provided for @aiNotConnectedTitle.
  ///
  /// In it, this message translates to:
  /// **'Collega OpenRouter'**
  String get aiNotConnectedTitle;

  /// No description provided for @aiNotConnectedBody.
  ///
  /// In it, this message translates to:
  /// **'Le idee di mazzo le prepara un modello di IA tramite il tuo account OpenRouter.'**
  String get aiNotConnectedBody;

  /// No description provided for @aiNoteOwned.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{Hai già 1 carta.} other{Hai già {count} carte.}}'**
  String aiNoteOwned(int count);

  /// No description provided for @aiNoteListedHighlight.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 è negli annunci:} other{{count} sono negli annunci:}}'**
  String aiNoteListedHighlight(int count);

  /// No description provided for @aiNoteListedAdvice.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{conviene tenerla.} other{conviene tenerle.}}'**
  String aiNoteListedAdvice(int count);

  /// No description provided for @aiErrorNotConnected.
  ///
  /// In it, this message translates to:
  /// **'OpenRouter non è collegato.'**
  String get aiErrorNotConnected;

  /// No description provided for @aiErrorUnauthorized.
  ///
  /// In it, this message translates to:
  /// **'La chiave di OpenRouter non è più valida (forse l\'hai revocata). Collegati di nuovo.'**
  String get aiErrorUnauthorized;

  /// No description provided for @aiErrorNoCredit.
  ///
  /// In it, this message translates to:
  /// **'Il credito OpenRouter è esaurito. Ricaricalo su openrouter.ai e riprova.'**
  String get aiErrorNoCredit;

  /// No description provided for @aiErrorRateLimited.
  ///
  /// In it, this message translates to:
  /// **'Troppe richieste a OpenRouter. Aspetta un momento e riprova.'**
  String get aiErrorRateLimited;

  /// No description provided for @aiErrorTimeout.
  ///
  /// In it, this message translates to:
  /// **'OpenRouter non ha risposto in tempo. Riprova.'**
  String get aiErrorTimeout;

  /// No description provided for @aiErrorNetwork.
  ///
  /// In it, this message translates to:
  /// **'Non riesco a raggiungere OpenRouter. Controlla la connessione e riprova.'**
  String get aiErrorNetwork;

  /// No description provided for @aiErrorAuthFailed.
  ///
  /// In it, this message translates to:
  /// **'Collegamento non riuscito. Riprova da capo.'**
  String get aiErrorAuthFailed;

  /// No description provided for @aiErrorModelUnavailable.
  ///
  /// In it, this message translates to:
  /// **'Il modello scelto non è disponibile ora. Scegline un altro o torna a quello consigliato.'**
  String get aiErrorModelUnavailable;

  /// No description provided for @aiErrorInvalidResponse.
  ///
  /// In it, this message translates to:
  /// **'L\'IA ha risposto in un formato non valido. Riprova o scegli un altro modello.'**
  String get aiErrorInvalidResponse;

  /// No description provided for @aiErrorServer.
  ///
  /// In it, this message translates to:
  /// **'OpenRouter ha un problema temporaneo. Riprova tra poco.'**
  String get aiErrorServer;

  /// No description provided for @aiErrorForbidden.
  ///
  /// In it, this message translates to:
  /// **'OpenRouter ha bloccato la richiesta (moderazione del modello o limiti della chiave). Riformula la domanda o scegli un altro modello.'**
  String get aiErrorForbidden;

  /// No description provided for @aiConnectTitle.
  ///
  /// In it, this message translates to:
  /// **'Collega OpenRouter'**
  String get aiConnectTitle;

  /// No description provided for @aiConnectIntro.
  ///
  /// In it, this message translates to:
  /// **'Le idee di mazzo le prepara un modello di IA. Con OpenRouter scegli tu quale usare e paghi solo quello che consumi, dal tuo credito.'**
  String get aiConnectIntro;

  /// No description provided for @aiConnectStep1.
  ///
  /// In it, this message translates to:
  /// **'Tocca Collega: si apre OpenRouter.'**
  String get aiConnectStep1;

  /// No description provided for @aiConnectStep2.
  ///
  /// In it, this message translates to:
  /// **'Accedi e autorizza MTG Scanner.'**
  String get aiConnectStep2;

  /// No description provided for @aiConnectStep3.
  ///
  /// In it, this message translates to:
  /// **'Torni qui con l\'IA già collegata.'**
  String get aiConnectStep3;

  /// No description provided for @aiConnectedIntro.
  ///
  /// In it, this message translates to:
  /// **'OpenRouter è collegato: le idee di mazzo usano il modello scelto qui sotto e il tuo credito.'**
  String get aiConnectedIntro;

  /// No description provided for @aiModel.
  ///
  /// In it, this message translates to:
  /// **'Modello'**
  String get aiModel;

  /// No description provided for @aiModelRecommended.
  ///
  /// In it, this message translates to:
  /// **'Consigliato'**
  String get aiModelRecommended;

  /// No description provided for @aiModelSheetTitle.
  ///
  /// In it, this message translates to:
  /// **'Scegli il modello'**
  String get aiModelSheetTitle;

  /// No description provided for @aiModelSearchHint.
  ///
  /// In it, this message translates to:
  /// **'Cerca un modello'**
  String get aiModelSearchHint;

  /// No description provided for @aiModelRecommendedSubtitle.
  ///
  /// In it, this message translates to:
  /// **'{name} · economico, risposte in JSON affidabili'**
  String aiModelRecommendedSubtitle(String name);

  /// No description provided for @aiModelsError.
  ///
  /// In it, this message translates to:
  /// **'Non riesco a caricare i modelli di OpenRouter.'**
  String get aiModelsError;

  /// No description provided for @aiPrivacy.
  ///
  /// In it, this message translates to:
  /// **'La chiave resta cifrata su questo telefono e puoi revocarla da OpenRouter. Inviamo solo nomi e quantità delle carte.'**
  String get aiPrivacy;

  /// No description provided for @aiConnectButton.
  ///
  /// In it, this message translates to:
  /// **'Collega con OpenRouter'**
  String get aiConnectButton;

  /// No description provided for @aiNotNow.
  ///
  /// In it, this message translates to:
  /// **'Non ora'**
  String get aiNotNow;

  /// No description provided for @aiDisconnect.
  ///
  /// In it, this message translates to:
  /// **'Scollega OpenRouter'**
  String get aiDisconnect;

  /// No description provided for @aiDisconnected.
  ///
  /// In it, this message translates to:
  /// **'OpenRouter scollegato. La chiave è stata cancellata dal telefono.'**
  String get aiDisconnected;

  /// No description provided for @aiManageKeys.
  ///
  /// In it, this message translates to:
  /// **'Revoca la chiave su OpenRouter'**
  String get aiManageKeys;

  /// No description provided for @aiGoToIdeas.
  ///
  /// In it, this message translates to:
  /// **'Vai alle idee di mazzo'**
  String get aiGoToIdeas;

  /// No description provided for @aiDetailNotFound.
  ///
  /// In it, this message translates to:
  /// **'Questa idea non è più disponibile.'**
  String get aiDetailNotFound;

  /// No description provided for @aiDetailCostTitle.
  ///
  /// In it, this message translates to:
  /// **'Per completarlo'**
  String get aiDetailCostTitle;

  /// No description provided for @aiDetailMissing.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{Manca 1 carta} other{Mancano {count} carte}}'**
  String aiDetailMissing(int count);

  /// No description provided for @aiDetailList.
  ///
  /// In it, this message translates to:
  /// **'Lista completa · {count}'**
  String aiDetailList(int count);

  /// No description provided for @aiDetailCommander.
  ///
  /// In it, this message translates to:
  /// **'Comandante'**
  String get aiDetailCommander;

  /// No description provided for @aiDetailOwned.
  ///
  /// In it, this message translates to:
  /// **'tua'**
  String get aiDetailOwned;

  /// No description provided for @aiDetailNoPrice.
  ///
  /// In it, this message translates to:
  /// **'n.d.'**
  String get aiDetailNoPrice;

  /// No description provided for @aiDetailSave.
  ///
  /// In it, this message translates to:
  /// **'Salva come mazzo'**
  String get aiDetailSave;

  /// No description provided for @aiDetailSaved.
  ///
  /// In it, this message translates to:
  /// **'Mazzo salvato in Mazzi.'**
  String get aiDetailSaved;

  /// No description provided for @aiDetailSaveError.
  ///
  /// In it, this message translates to:
  /// **'Non sono riuscito a salvare il mazzo. Riprova.'**
  String get aiDetailSaveError;

  /// No description provided for @aiDetailNoList.
  ///
  /// In it, this message translates to:
  /// **'L\'IA non ha fornito la lista di questa idea.'**
  String get aiDetailNoList;
}

class _AiL10nDelegate extends LocalizationsDelegate<AiL10n> {
  const _AiL10nDelegate();

  @override
  Future<AiL10n> load(Locale locale) {
    return SynchronousFuture<AiL10n>(lookupAiL10n(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['it'].contains(locale.languageCode);

  @override
  bool shouldReload(_AiL10nDelegate old) => false;
}

AiL10n lookupAiL10n(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'it':
      return AiL10nIt();
  }

  throw FlutterError(
    'AiL10n.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
