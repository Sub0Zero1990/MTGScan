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
