import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'scanner_l10n_it.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of ScannerL10n
/// returned by `ScannerL10n.of(context)`.
///
/// Applications need to include `ScannerL10n.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/scanner_l10n.dart';
///
/// return MaterialApp(
///   localizationsDelegates: ScannerL10n.localizationsDelegates,
///   supportedLocales: ScannerL10n.supportedLocales,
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
/// be consistent with the languages listed in the ScannerL10n.supportedLocales
/// property.
abstract class ScannerL10n {
  ScannerL10n(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static ScannerL10n of(BuildContext context) {
    return Localizations.of<ScannerL10n>(context, ScannerL10n)!;
  }

  static const LocalizationsDelegate<ScannerL10n> delegate =
      _ScannerL10nDelegate();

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

  /// No description provided for @scannerCameraPreview.
  ///
  /// In it, this message translates to:
  /// **'Anteprima fotocamera'**
  String get scannerCameraPreview;

  /// No description provided for @scannerCardFramed.
  ///
  /// In it, this message translates to:
  /// **'Carta inquadrata'**
  String get scannerCardFramed;

  /// No description provided for @scannerCardRecognized.
  ///
  /// In it, this message translates to:
  /// **'Carta riconosciuta'**
  String get scannerCardRecognized;

  /// No description provided for @scannerModeSingle.
  ///
  /// In it, this message translates to:
  /// **'Singola'**
  String get scannerModeSingle;

  /// No description provided for @scannerModeBurst.
  ///
  /// In it, this message translates to:
  /// **'Raffica'**
  String get scannerModeBurst;

  /// No description provided for @scannerModeLot.
  ///
  /// In it, this message translates to:
  /// **'Lotto'**
  String get scannerModeLot;

  /// No description provided for @scannerFix.
  ///
  /// In it, this message translates to:
  /// **'Correggi'**
  String get scannerFix;

  /// No description provided for @scannerConfirm.
  ///
  /// In it, this message translates to:
  /// **'Conferma'**
  String get scannerConfirm;

  /// No description provided for @scannerQueue.
  ///
  /// In it, this message translates to:
  /// **'In coda'**
  String get scannerQueue;

  /// No description provided for @scannerQueueSummary.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 carta} other{{count} carte}} · {total}'**
  String scannerQueueSummary(int count, String total);

  /// No description provided for @scannerReviewCards.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{Rivedi 1 carta} other{Rivedi {count} carte}}'**
  String scannerReviewCards(int count);

  /// No description provided for @scannerLotCounter.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 carta nel lotto} other{{count} carte nel lotto}}'**
  String scannerLotCounter(int count);

  /// No description provided for @scannerLotTotal.
  ///
  /// In it, this message translates to:
  /// **'Totale lotto {total}'**
  String scannerLotTotal(String total);

  /// No description provided for @scannerTorch.
  ///
  /// In it, this message translates to:
  /// **'Flash'**
  String get scannerTorch;

  /// No description provided for @scannerClose.
  ///
  /// In it, this message translates to:
  /// **'Chiudi scanner'**
  String get scannerClose;

  /// No description provided for @scannerCameraPermissionTitle.
  ///
  /// In it, this message translates to:
  /// **'Serve la fotocamera'**
  String get scannerCameraPermissionTitle;

  /// No description provided for @scannerCameraPermissionBody.
  ///
  /// In it, this message translates to:
  /// **'Per riconoscere le carte MTG Scanner deve usare la fotocamera. Le immagini restano sul telefono.'**
  String get scannerCameraPermissionBody;

  /// No description provided for @scannerCameraPermissionAction.
  ///
  /// In it, this message translates to:
  /// **'Consenti fotocamera'**
  String get scannerCameraPermissionAction;

  /// No description provided for @scannerCameraPermissionDenied.
  ///
  /// In it, this message translates to:
  /// **'Accesso alla fotocamera negato. Puoi abilitarlo dalle impostazioni del telefono.'**
  String get scannerCameraPermissionDenied;

  /// No description provided for @scannerNotRecognized.
  ///
  /// In it, this message translates to:
  /// **'Carta non riconosciuta: prova a inquadrare meglio la riga in basso.'**
  String get scannerNotRecognized;

  /// No description provided for @confirmTitle.
  ///
  /// In it, this message translates to:
  /// **'Conferma carta'**
  String get confirmTitle;

  /// No description provided for @confirmMarketTrend.
  ///
  /// In it, this message translates to:
  /// **'trend di mercato'**
  String get confirmMarketTrend;

  /// No description provided for @confirmPrint.
  ///
  /// In it, this message translates to:
  /// **'Stampa'**
  String get confirmPrint;

  /// No description provided for @confirmPrintCandidates.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 possibile} other{{count} possibili}}'**
  String confirmPrintCandidates(int count);

  /// No description provided for @confirmOtherPrints.
  ///
  /// In it, this message translates to:
  /// **'Altre'**
  String get confirmOtherPrints;

  /// No description provided for @confirmLanguage.
  ///
  /// In it, this message translates to:
  /// **'Lingua'**
  String get confirmLanguage;

  /// No description provided for @confirmFoil.
  ///
  /// In it, this message translates to:
  /// **'Foil'**
  String get confirmFoil;

  /// No description provided for @confirmLocation.
  ///
  /// In it, this message translates to:
  /// **'Posizione'**
  String get confirmLocation;

  /// No description provided for @confirmCondition.
  ///
  /// In it, this message translates to:
  /// **'Condizione'**
  String get confirmCondition;

  /// No description provided for @confirmConditionEstimated.
  ///
  /// In it, this message translates to:
  /// **'Stimata {condition}: controlla tu'**
  String confirmConditionEstimated(String condition);

  /// No description provided for @confirmWhatToDo.
  ///
  /// In it, this message translates to:
  /// **'Cosa ne fai'**
  String get confirmWhatToDo;

  /// No description provided for @confirmSell.
  ///
  /// In it, this message translates to:
  /// **'Vendi'**
  String get confirmSell;

  /// No description provided for @confirmKeep.
  ///
  /// In it, this message translates to:
  /// **'Tieni'**
  String get confirmKeep;

  /// No description provided for @confirmSkip.
  ///
  /// In it, this message translates to:
  /// **'Salta'**
  String get confirmSkip;

  /// No description provided for @confirmSave.
  ///
  /// In it, this message translates to:
  /// **'Conferma'**
  String get confirmSave;

  /// No description provided for @confirmDone.
  ///
  /// In it, this message translates to:
  /// **'Tutte le carte sono state confermate'**
  String get confirmDone;

  /// No description provided for @scannerAimCards.
  ///
  /// In it, this message translates to:
  /// **'Inquadra una o più carte'**
  String get scannerAimCards;

  /// No description provided for @scannerCardsRecognized.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{Carta riconosciuta} other{{count} carte riconosciute}}'**
  String scannerCardsRecognized(int count);

  /// No description provided for @scannerGroupDismiss.
  ///
  /// In it, this message translates to:
  /// **'Annulla'**
  String get scannerGroupDismiss;

  /// No description provided for @scannerOcrUnavailable.
  ///
  /// In it, this message translates to:
  /// **'Riconoscimento del testo non disponibile'**
  String get scannerOcrUnavailable;

  /// No description provided for @scannerOcrFailing.
  ///
  /// In it, this message translates to:
  /// **'Il riconoscimento del testo non riesce a leggere le immagini della fotocamera.'**
  String get scannerOcrFailing;

  /// No description provided for @scannerOcrUnsupportedFrames.
  ///
  /// In it, this message translates to:
  /// **'La fotocamera invia immagini in un formato che il riconoscimento non sa leggere.'**
  String get scannerOcrUnsupportedFrames;

  /// No description provided for @scannerOcrNoFrames.
  ///
  /// In it, this message translates to:
  /// **'La fotocamera non sta inviando immagini.'**
  String get scannerOcrNoFrames;

  /// No description provided for @scannerAdded.
  ///
  /// In it, this message translates to:
  /// **'{name} aggiunta all\'inventario'**
  String scannerAdded(String name);

  /// No description provided for @scannerSetAndNumber.
  ///
  /// In it, this message translates to:
  /// **'{set} · n. {number}'**
  String scannerSetAndNumber(String set, String number);

  /// No description provided for @scannerCardDetails.
  ///
  /// In it, this message translates to:
  /// **'{language} · {foil} · {condition}'**
  String scannerCardDetails(String language, String foil, String condition);

  /// No description provided for @scannerQueueEmpty.
  ///
  /// In it, this message translates to:
  /// **'Le carte riconosciute finiscono qui: le rivedi alla fine.'**
  String get scannerQueueEmpty;

  /// No description provided for @scannerLotEmpty.
  ///
  /// In it, this message translates to:
  /// **'Le carte vanno dritte nel lotto bulk, senza conferma.'**
  String get scannerLotEmpty;

  /// No description provided for @scannerTorchOn.
  ///
  /// In it, this message translates to:
  /// **'Accendi il flash'**
  String get scannerTorchOn;

  /// No description provided for @scannerTorchOff.
  ///
  /// In it, this message translates to:
  /// **'Spegni il flash'**
  String get scannerTorchOff;

  /// No description provided for @scannerOpenSettings.
  ///
  /// In it, this message translates to:
  /// **'Apri impostazioni'**
  String get scannerOpenSettings;

  /// No description provided for @scannerCameraRestricted.
  ///
  /// In it, this message translates to:
  /// **'La fotocamera è bloccata dalle restrizioni del telefono.'**
  String get scannerCameraRestricted;

  /// No description provided for @scannerCameraError.
  ///
  /// In it, this message translates to:
  /// **'Non riesco ad avviare la fotocamera.'**
  String get scannerCameraError;

  /// No description provided for @scannerRetry.
  ///
  /// In it, this message translates to:
  /// **'Riprova'**
  String get scannerRetry;

  /// No description provided for @confirmSetAndNumber.
  ///
  /// In it, this message translates to:
  /// **'{set} · {number}'**
  String confirmSetAndNumber(String set, String number);

  /// No description provided for @confirmNoLocation.
  ///
  /// In it, this message translates to:
  /// **'Nessuna'**
  String get confirmNoLocation;

  /// No description provided for @confirmChooseLanguage.
  ///
  /// In it, this message translates to:
  /// **'Lingua della carta'**
  String get confirmChooseLanguage;

  /// No description provided for @confirmPageTitle.
  ///
  /// In it, this message translates to:
  /// **'Pagina del binder'**
  String get confirmPageTitle;

  /// No description provided for @confirmPageHint.
  ///
  /// In it, this message translates to:
  /// **'Numero di pagina (facoltativo)'**
  String get confirmPageHint;

  /// No description provided for @confirmPageNone.
  ///
  /// In it, this message translates to:
  /// **'Nessuna pagina'**
  String get confirmPageNone;

  /// No description provided for @confirmPageSave.
  ///
  /// In it, this message translates to:
  /// **'Salva'**
  String get confirmPageSave;

  /// No description provided for @confirmEmpty.
  ///
  /// In it, this message translates to:
  /// **'Nessuna carta da confermare'**
  String get confirmEmpty;

  /// No description provided for @confirmRemaining.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 carta resta da confermare: la ritrovi in Home.} other{{count} carte restano da confermare: le ritrovi in Home.}}'**
  String confirmRemaining(int count);

  /// No description provided for @confirmClose.
  ///
  /// In it, this message translates to:
  /// **'Chiudi'**
  String get confirmClose;

  /// No description provided for @confirmNoPrice.
  ///
  /// In it, this message translates to:
  /// **'Prezzo non disponibile'**
  String get confirmNoPrice;
}

class _ScannerL10nDelegate extends LocalizationsDelegate<ScannerL10n> {
  const _ScannerL10nDelegate();

  @override
  Future<ScannerL10n> load(Locale locale) {
    return SynchronousFuture<ScannerL10n>(lookupScannerL10n(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['it'].contains(locale.languageCode);

  @override
  bool shouldReload(_ScannerL10nDelegate old) => false;
}

ScannerL10n lookupScannerL10n(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'it':
      return ScannerL10nIt();
  }

  throw FlutterError(
    'ScannerL10n.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
