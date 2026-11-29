import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:material_ui/material_ui.dart';

import '../../features/ai/l10n/generated/ai_l10n.dart';
import '../../features/catalog/l10n/generated/catalog_l10n.dart';
import '../../features/decks/l10n/generated/decks_l10n.dart';
import '../../features/home/l10n/generated/home_l10n.dart';
import '../../features/inventory/l10n/generated/inventory_l10n.dart';
import '../../features/marketplace/l10n/generated/marketplace_l10n.dart';
import '../../features/pricing/l10n/generated/pricing_l10n.dart';
import '../../features/scanner/l10n/generated/scanner_l10n.dart';
import '../../features/settings/l10n/generated/settings_l10n.dart';
import 'generated/core_l10n.dart';

/// Unica lingua supportata.
const Locale kAppLocale = Locale('it');

const List<Locale> kSupportedLocales = [kAppLocale];

/// Tutti i delegate dell'app: core + uno per feature (già registrati, i
/// package non devono toccare questo file) + quelli di Flutter.
const List<LocalizationsDelegate<Object>> kLocalizationsDelegates = [
  CoreL10n.delegate,
  AiL10n.delegate,
  CatalogL10n.delegate,
  DecksL10n.delegate,
  HomeL10n.delegate,
  InventoryL10n.delegate,
  MarketplaceL10n.delegate,
  PricingL10n.delegate,
  ScannerL10n.delegate,
  SettingsL10n.delegate,
  GlobalMaterialLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
];
