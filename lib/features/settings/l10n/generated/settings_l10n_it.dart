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
}
