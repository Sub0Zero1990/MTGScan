// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'ai_l10n.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AiL10nIt extends AiL10n {
  AiL10nIt([String locale = 'it']) : super(locale);

  @override
  String get aiIdeasTitle => 'Idee di mazzo';

  @override
  String aiIdeasSubtitle(int count) {
    return 'Mazzi che puoi quasi costruire con le tue $count carte.';
  }

  @override
  String get aiConnected => 'OpenRouter collegato';

  @override
  String get aiNotConnected => 'OpenRouter non collegato';

  @override
  String get aiFilterCommander => 'Commander';

  @override
  String get aiFilterModern => 'Modern';

  @override
  String aiFilterBudget(String amount) {
    return 'Fino a $amount';
  }

  @override
  String aiOwnedOf(int owned, int total) {
    return '$owned di $total già tue';
  }

  @override
  String aiCompleteCost(String cost) {
    return 'Completarlo $cost';
  }

  @override
  String get aiCompleteCostUnknown => 'Costo non disponibile';

  @override
  String get aiAlreadyComplete => 'Hai già tutto';

  @override
  String get aiAskHint => 'Chiedi: draghi sotto i 20 €';

  @override
  String get aiAskSend => 'Invia';

  @override
  String get aiGenerating => 'Sto pensando a qualche idea…';

  @override
  String get aiError => 'L\'IA non ha risposto. Riprova.';

  @override
  String get aiRetry => 'Riprova';

  @override
  String get aiNewIdeas => 'Nuove idee';

  @override
  String aiQuestionResults(String question) {
    return 'Idee per: $question';
  }

  @override
  String get aiClearQuestion => 'Torna alle idee';

  @override
  String get aiEmptyTitle => 'Nessuna idea adatta';

  @override
  String get aiEmptyBody =>
      'L\'IA non ha proposto mazzi validi con questi filtri. Prova a cambiarli o a chiedere qualcosa di diverso.';

  @override
  String get aiNotConnectedTitle => 'Collega OpenRouter';

  @override
  String get aiNotConnectedBody =>
      'Le idee di mazzo le prepara un modello di IA tramite il tuo account OpenRouter.';

  @override
  String aiNoteOwned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hai già $count carte.',
      one: 'Hai già 1 carta.',
    );
    return '$_temp0';
  }

  @override
  String aiNoteListedHighlight(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sono negli annunci:',
      one: '1 è negli annunci:',
    );
    return '$_temp0';
  }

  @override
  String aiNoteListedAdvice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'conviene tenerle.',
      one: 'conviene tenerla.',
    );
    return '$_temp0';
  }

  @override
  String get aiErrorNotConnected => 'OpenRouter non è collegato.';

  @override
  String get aiErrorUnauthorized =>
      'La chiave di OpenRouter non è più valida (forse l\'hai revocata). Collegati di nuovo.';

  @override
  String get aiErrorNoCredit =>
      'Il credito OpenRouter è esaurito. Ricaricalo su openrouter.ai e riprova.';

  @override
  String get aiErrorRateLimited =>
      'Troppe richieste a OpenRouter. Aspetta un momento e riprova.';

  @override
  String get aiErrorTimeout => 'OpenRouter non ha risposto in tempo. Riprova.';

  @override
  String get aiErrorNetwork =>
      'Non riesco a raggiungere OpenRouter. Controlla la connessione e riprova.';

  @override
  String get aiErrorAuthFailed => 'Collegamento non riuscito. Riprova da capo.';

  @override
  String get aiErrorModelUnavailable =>
      'Il modello scelto non è disponibile ora. Scegline un altro o torna a quello consigliato.';

  @override
  String get aiErrorInvalidResponse =>
      'L\'IA ha risposto in un formato non valido. Riprova o scegli un altro modello.';

  @override
  String get aiErrorServer =>
      'OpenRouter ha un problema temporaneo. Riprova tra poco.';

  @override
  String get aiErrorForbidden =>
      'OpenRouter ha bloccato la richiesta (moderazione del modello o limiti della chiave). Riformula la domanda o scegli un altro modello.';

  @override
  String get aiConnectTitle => 'Collega OpenRouter';

  @override
  String get aiConnectIntro =>
      'Le idee di mazzo le prepara un modello di IA. Con OpenRouter scegli tu quale usare e paghi solo quello che consumi, dal tuo credito.';

  @override
  String get aiConnectStep1 => 'Tocca Collega: si apre OpenRouter.';

  @override
  String get aiConnectStep2 => 'Accedi e autorizza MTG Scanner.';

  @override
  String get aiConnectStep3 => 'Torni qui con l\'IA già collegata.';

  @override
  String get aiConnectedIntro =>
      'OpenRouter è collegato: le idee di mazzo usano il modello scelto qui sotto e il tuo credito.';

  @override
  String get aiModel => 'Modello';

  @override
  String get aiModelRecommended => 'Consigliato';

  @override
  String get aiModelSheetTitle => 'Scegli il modello';

  @override
  String get aiModelSearchHint => 'Cerca un modello';

  @override
  String aiModelRecommendedSubtitle(String name) {
    return '$name · economico, risposte in JSON affidabili';
  }

  @override
  String get aiModelsError => 'Non riesco a caricare i modelli di OpenRouter.';

  @override
  String get aiPrivacy =>
      'La chiave resta cifrata su questo telefono e puoi revocarla da OpenRouter. Inviamo solo nomi e quantità delle carte.';

  @override
  String get aiConnectButton => 'Collega con OpenRouter';

  @override
  String get aiNotNow => 'Non ora';

  @override
  String get aiDisconnect => 'Scollega OpenRouter';

  @override
  String get aiDisconnected =>
      'OpenRouter scollegato. La chiave è stata cancellata dal telefono.';

  @override
  String get aiManageKeys => 'Revoca la chiave su OpenRouter';

  @override
  String get aiGoToIdeas => 'Vai alle idee di mazzo';

  @override
  String get aiDetailNotFound => 'Questa idea non è più disponibile.';

  @override
  String get aiDetailCostTitle => 'Per completarlo';

  @override
  String aiDetailMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mancano $count carte',
      one: 'Manca 1 carta',
    );
    return '$_temp0';
  }

  @override
  String aiDetailList(int count) {
    return 'Lista completa · $count';
  }

  @override
  String get aiDetailCommander => 'Comandante';

  @override
  String get aiDetailOwned => 'tua';

  @override
  String get aiDetailNoPrice => 'n.d.';

  @override
  String get aiDetailSave => 'Salva come mazzo';

  @override
  String get aiDetailSaved => 'Mazzo salvato in Mazzi.';

  @override
  String get aiDetailSaveError =>
      'Non sono riuscito a salvare il mazzo. Riprova.';

  @override
  String get aiDetailNoList => 'L\'IA non ha fornito la lista di questa idea.';
}
