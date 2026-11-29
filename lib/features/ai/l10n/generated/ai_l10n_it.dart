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
  String get aiAskHint => 'Chiedi: draghi sotto i 20 €';

  @override
  String get aiAskSend => 'Invia';

  @override
  String get aiGenerating => 'Sto pensando a qualche idea…';

  @override
  String get aiError => 'L\'IA non ha risposto. Riprova.';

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
  String get aiModel => 'Modello';

  @override
  String get aiModelRecommended => 'Consigliato';

  @override
  String get aiPrivacy =>
      'La chiave resta cifrata su questo telefono e puoi revocarla da OpenRouter. Inviamo solo nomi e quantità delle carte.';

  @override
  String get aiConnectButton => 'Collega con OpenRouter';

  @override
  String get aiNotNow => 'Non ora';

  @override
  String get aiDisconnect => 'Scollega OpenRouter';
}
