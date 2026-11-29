// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'scanner_l10n.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class ScannerL10nIt extends ScannerL10n {
  ScannerL10nIt([String locale = 'it']) : super(locale);

  @override
  String get scannerCameraPreview => 'Anteprima fotocamera';

  @override
  String get scannerCardFramed => 'Carta inquadrata';

  @override
  String get scannerCardRecognized => 'Carta riconosciuta';

  @override
  String get scannerModeSingle => 'Singola';

  @override
  String get scannerModeBurst => 'Raffica';

  @override
  String get scannerModeLot => 'Lotto';

  @override
  String get scannerFix => 'Correggi';

  @override
  String get scannerConfirm => 'Conferma';

  @override
  String get scannerQueue => 'In coda';

  @override
  String scannerQueueSummary(int count, String total) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count carte',
      one: '1 carta',
    );
    return '$_temp0 · $total';
  }

  @override
  String scannerReviewCards(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Rivedi $count carte',
      one: 'Rivedi 1 carta',
    );
    return '$_temp0';
  }

  @override
  String scannerLotCounter(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count carte nel lotto',
      one: '1 carta nel lotto',
    );
    return '$_temp0';
  }

  @override
  String scannerLotTotal(String total) {
    return 'Totale lotto $total';
  }

  @override
  String get scannerTorch => 'Flash';

  @override
  String get scannerClose => 'Chiudi scanner';

  @override
  String get scannerCameraPermissionTitle => 'Serve la fotocamera';

  @override
  String get scannerCameraPermissionBody =>
      'Per riconoscere le carte MTG Scanner deve usare la fotocamera. Le immagini restano sul telefono.';

  @override
  String get scannerCameraPermissionAction => 'Consenti fotocamera';

  @override
  String get scannerCameraPermissionDenied =>
      'Accesso alla fotocamera negato. Puoi abilitarlo dalle impostazioni del telefono.';

  @override
  String get scannerNotRecognized =>
      'Carta non riconosciuta: prova a inquadrare meglio la riga in basso.';

  @override
  String get confirmTitle => 'Conferma carta';

  @override
  String get confirmMarketTrend => 'trend di mercato';

  @override
  String get confirmPrint => 'Stampa';

  @override
  String confirmPrintCandidates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count possibili',
      one: '1 possibile',
    );
    return '$_temp0';
  }

  @override
  String get confirmOtherPrints => 'Altre';

  @override
  String get confirmLanguage => 'Lingua';

  @override
  String get confirmFoil => 'Foil';

  @override
  String get confirmLocation => 'Posizione';

  @override
  String get confirmCondition => 'Condizione';

  @override
  String confirmConditionEstimated(String condition) {
    return 'Stimata $condition: controlla tu';
  }

  @override
  String get confirmWhatToDo => 'Cosa ne fai';

  @override
  String get confirmSell => 'Vendi';

  @override
  String get confirmKeep => 'Tieni';

  @override
  String get confirmSkip => 'Salta';

  @override
  String get confirmSave => 'Conferma';

  @override
  String get confirmDone => 'Tutte le carte sono state confermate';

  @override
  String get scannerAimCards => 'Inquadra una o più carte';

  @override
  String scannerCardsRecognized(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count carte riconosciute',
      one: 'Carta riconosciuta',
    );
    return '$_temp0';
  }

  @override
  String get scannerGroupDismiss => 'Annulla';

  @override
  String get scannerOcrUnavailable =>
      'Riconoscimento del testo non disponibile';

  @override
  String get scannerOcrFailing =>
      'Il riconoscimento del testo non riesce a leggere le immagini della fotocamera.';

  @override
  String get scannerOcrUnsupportedFrames =>
      'La fotocamera invia immagini in un formato che il riconoscimento non sa leggere.';

  @override
  String get scannerOcrNoFrames => 'La fotocamera non sta inviando immagini.';

  @override
  String scannerAdded(String name) {
    return '$name aggiunta all\'inventario';
  }

  @override
  String scannerSetAndNumber(String set, String number) {
    return '$set · n. $number';
  }

  @override
  String scannerCardDetails(String language, String foil, String condition) {
    return '$language · $foil · $condition';
  }

  @override
  String get scannerQueueEmpty =>
      'Le carte riconosciute finiscono qui: le rivedi alla fine.';

  @override
  String get scannerLotEmpty =>
      'Le carte vanno dritte nel lotto bulk, senza conferma.';

  @override
  String get scannerTorchOn => 'Accendi il flash';

  @override
  String get scannerTorchOff => 'Spegni il flash';

  @override
  String get scannerOpenSettings => 'Apri impostazioni';

  @override
  String get scannerCameraRestricted =>
      'La fotocamera è bloccata dalle restrizioni del telefono.';

  @override
  String get scannerCameraError => 'Non riesco ad avviare la fotocamera.';

  @override
  String get scannerRetry => 'Riprova';

  @override
  String confirmSetAndNumber(String set, String number) {
    return '$set · $number';
  }

  @override
  String get confirmNoLocation => 'Nessuna';

  @override
  String get confirmChooseLanguage => 'Lingua della carta';

  @override
  String get confirmPageTitle => 'Pagina del binder';

  @override
  String get confirmPageHint => 'Numero di pagina (facoltativo)';

  @override
  String get confirmPageNone => 'Nessuna pagina';

  @override
  String get confirmPageSave => 'Salva';

  @override
  String get confirmEmpty => 'Nessuna carta da confermare';

  @override
  String confirmRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count carte restano da confermare: le ritrovi in Home.',
      one: '1 carta resta da confermare: la ritrovi in Home.',
    );
    return '$_temp0';
  }

  @override
  String get confirmClose => 'Chiudi';

  @override
  String get confirmNoPrice => 'Prezzo non disponibile';
}
