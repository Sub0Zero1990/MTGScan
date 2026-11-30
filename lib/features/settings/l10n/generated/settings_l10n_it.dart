// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'settings_l10n.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class SettingsL10nIt extends SettingsL10n {
  SettingsL10nIt([String locale = 'it']) : super(locale);

  @override
  String get settingsTitle => 'Impostazioni';

  @override
  String get settingsSectionAccounts => 'Account collegati';

  @override
  String get settingsCardTrader => 'CardTrader';

  @override
  String get settingsOpenRouter => 'OpenRouter';

  @override
  String get settingsSectionCollection => 'Collezione';

  @override
  String get settingsLocations => 'Posizioni';

  @override
  String get settingsBackup => 'Backup e ripristino';

  @override
  String get settingsSectionSelling => 'Vendita';

  @override
  String get settingsFees => 'Commissioni e prezzi';

  @override
  String get settingsSectionAbout => 'Informazioni';

  @override
  String settingsVersion(String version) {
    return 'Versione $version';
  }

  @override
  String get settingsConnected => 'Collegato';

  @override
  String get settingsNotConnected => 'Non collegato';

  @override
  String get settingsUserName => 'Il tuo nome';

  @override
  String get settingsUserNameHint => 'Per il saluto in Home';

  @override
  String get settingsUserNameDialogTitle => 'Come ti chiami?';

  @override
  String get settingsUserNameSave => 'Salva';

  @override
  String get settingsUserNameCancel => 'Annulla';

  @override
  String get settingsSectionPrices => 'Prezzi';

  @override
  String get settingsPriceGuide => 'Listino prezzi Cardmarket';

  @override
  String get settingsPriceGuideNever => 'Mai scaricato';

  @override
  String settingsPriceGuideUpdated(String date) {
    return 'Aggiornato il $date';
  }

  @override
  String get settingsPriceGuideFailed => 'Ultimo tentativo non riuscito';

  @override
  String get settingsPriceGuideRefresh => 'Aggiorna ora';

  @override
  String get settingsPriceGuideRefreshed => 'Listino prezzi aggiornato';

  @override
  String get settingsPriceGuideNotModified =>
      'Il listino prezzi è già aggiornato';

  @override
  String get settingsPriceGuideRefreshFailed =>
      'Aggiornamento non riuscito. Controlla la connessione.';

  @override
  String get settingsMobileData => 'Consenti download su rete mobile';

  @override
  String get settingsMobileDataHint =>
      'Il listino (circa 27 MB) si aggiorna da solo una volta al giorno, di norma solo con il Wi-Fi.';

  @override
  String get settingsQuickConfirm => 'Swipe a destra / conferma rapida';

  @override
  String get settingsQuickConfirmHint =>
      'Dove vanno le carte da confermare con lo swipe a destra e con «Conferma tutte» dello scanner.';
}
