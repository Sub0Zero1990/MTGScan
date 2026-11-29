// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'inventory_l10n.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class InventoryL10nIt extends InventoryL10n {
  InventoryL10nIt([String locale = 'it']) : super(locale);

  @override
  String get inventoryTitle => 'Inventario';

  @override
  String inventoryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count carte',
      one: '1 carta',
    );
    return '$_temp0';
  }

  @override
  String get inventorySearchHint => 'Cerca una carta';

  @override
  String get inventoryFilterAll => 'Tutte';

  @override
  String get inventoryFilterToSell => 'Da vendere';

  @override
  String get inventoryFilterToKeep => 'Da tenere';

  @override
  String get inventoryFilterInDeck => 'In mazzo';

  @override
  String get inventoryEmpty => 'Nessuna carta trovata';

  @override
  String get inventoryItemTitle => 'Dettaglio carta';

  @override
  String get inventoryItemQuantity => 'Quantità';

  @override
  String get inventoryItemCondition => 'Condizione';

  @override
  String get inventoryItemLanguage => 'Lingua';

  @override
  String get inventoryItemLocation => 'Posizione';

  @override
  String get inventoryItemStatus => 'Stato';

  @override
  String get inventoryItemPrice => 'Prezzo';

  @override
  String get inventoryItemNoLocation => 'Nessuna posizione';

  @override
  String get inventoryItemDeleteConfirm =>
      'Eliminare questa carta dall\'inventario?';

  @override
  String get locationsTitle => 'Posizioni';

  @override
  String get locationsAdd => 'Aggiungi posizione';

  @override
  String get locationsKindBinder => 'Binder';

  @override
  String get locationsKindBox => 'Scatola';

  @override
  String get locationsKindDeck => 'Mazzo';

  @override
  String get locationsKindOther => 'Altro';

  @override
  String get backupTitle => 'Backup';

  @override
  String get backupExport => 'Esporta backup';

  @override
  String get backupImport => 'Importa backup';

  @override
  String get backupImportConfirm =>
      'L\'import sostituisce tutti i dati attuali. Continuare?';

  @override
  String get backupExportDone => 'Backup esportato';

  @override
  String get backupImportDone => 'Backup importato';

  @override
  String get backupInvalidFile => 'Il file non è un backup valido';
}
