// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'catalog_l10n.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class CatalogL10nIt extends CatalogL10n {
  CatalogL10nIt([String locale = 'it']) : super(locale);

  @override
  String get catalogSearchTitle => 'Cerca carta';

  @override
  String get catalogSearchHint => 'Nome della carta';

  @override
  String get catalogNoResults => 'Nessuna carta trovata';

  @override
  String get catalogPrints => 'Stampe';

  @override
  String get catalogSelectPrint => 'Scegli la stampa';

  @override
  String get catalogOffline =>
      'Sei offline: mostro solo le carte già in cache.';

  @override
  String get catalogIndexUpdating => 'Aggiornamento dell\'indice dei nomi…';
}
