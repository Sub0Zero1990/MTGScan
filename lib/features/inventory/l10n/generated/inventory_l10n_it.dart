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
  String get inventoryEmptyCollection =>
      'L\'inventario è vuoto. Tocca Scansiona per aggiungere le prime carte.';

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
  String get inventoryItemNotFound =>
      'Questa carta non è più nell\'inventario.';

  @override
  String get inventoryItemPage => 'Pagina';

  @override
  String get inventoryItemPageHint => 'Nessuna';

  @override
  String get inventoryItemDeck => 'Mazzo';

  @override
  String get inventoryItemChooseDeck => 'In quale mazzo?';

  @override
  String get inventoryItemNoDecks =>
      'Nessun mazzo: importane uno dalla sezione Mazzi.';

  @override
  String get inventoryItemNotes => 'Note';

  @override
  String get inventoryItemNotesHint => 'Es. angolo rovinato';

  @override
  String get inventoryItemPriceCustom => 'Prezzo personalizzato';

  @override
  String get inventoryItemPriceTrend => 'Trend di mercato';

  @override
  String get inventoryItemPriceNone => 'Prezzo non disponibile';

  @override
  String inventoryItemPrintLine(String set, String setName, String number) {
    return '$set · $setName · n. $number';
  }

  @override
  String get inventoryItemSaved => 'Modifiche salvate';

  @override
  String get inventoryItemDeleted => 'Carta eliminata';

  @override
  String get inventoryItemDecrease => 'Diminuisci';

  @override
  String get inventoryItemIncrease => 'Aumenta';

  @override
  String get locationsTitle => 'Posizioni';

  @override
  String get locationsSelectTitle => 'Scegli la posizione';

  @override
  String get locationsAdd => 'Aggiungi posizione';

  @override
  String get locationsEdit => 'Modifica posizione';

  @override
  String get locationsEmpty =>
      'Nessuna posizione. Aggiungi un binder o una scatola per ritrovare le tue carte.';

  @override
  String get locationsName => 'Nome';

  @override
  String get locationsNameHint => 'Es. Binder 3';

  @override
  String get locationsKind => 'Tipo';

  @override
  String get locationsKindBinder => 'Binder';

  @override
  String get locationsKindBox => 'Scatola';

  @override
  String get locationsKindDeck => 'Mazzo';

  @override
  String get locationsKindOther => 'Altro';

  @override
  String locationsDeleteConfirm(String name) {
    return 'Eliminare «$name»? Le carte che contiene resteranno senza posizione.';
  }

  @override
  String locationsSubtitle(String kind, String cards) {
    return '$kind · $cards';
  }

  @override
  String get backupTitle => 'Backup';

  @override
  String get backupDescription =>
      'Il backup è un file JSON con inventario, posizioni, mazzi, annunci, vendite e impostazioni. Catalogo e prezzi non sono inclusi: si riscaricano da soli. I token di CardTrader e OpenRouter non vengono mai esportati.';

  @override
  String get backupExport => 'Esporta backup';

  @override
  String get backupExportSubtitle => 'Condividi o salva il file JSON';

  @override
  String get backupImport => 'Importa backup';

  @override
  String get backupImportSubtitle => 'Sostituisce i dati attuali';

  @override
  String get backupImportConfirm =>
      'L\'import sostituisce tutti i dati attuali. Continuare?';

  @override
  String get backupExportDone => 'Backup esportato';

  @override
  String get backupImportDone => 'Backup importato';

  @override
  String get backupInvalidFile => 'Il file non è un backup valido';

  @override
  String get backupFailed => 'Operazione non riuscita. Riprova.';

  @override
  String get backupShareSubject => 'Backup MTG Scanner';

  @override
  String get inventorySelect => 'Seleziona più carte';

  @override
  String inventorySelectionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count selezionate',
      one: '1 selezionata',
      zero: 'Nessuna selezionata',
    );
    return '$_temp0';
  }

  @override
  String get inventorySelectAll => 'Seleziona tutte';

  @override
  String get inventoryDeselectAll => 'Deseleziona';

  @override
  String get inventoryExitSelection => 'Esci dalla selezione';

  @override
  String get inventoryActionRemove => 'Rimuovi';

  @override
  String inventoryRemoveConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Rimuovere $count carte dall\'inventario?',
      one: 'Rimuovere 1 carta dall\'inventario?',
    );
    return '$_temp0';
  }

  @override
  String get inventoryRemoveConfirmBody => 'Potrai annullare subito dopo.';

  @override
  String inventoryRemovedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count carte rimosse',
      one: '1 carta rimossa',
    );
    return '$_temp0';
  }

  @override
  String inventoryRemovedCard(String name) {
    return '$name rimossa';
  }

  @override
  String inventoryRemovedCards(String name, int count) {
    return '$name ×$count rimosse';
  }

  @override
  String inventoryStatusChanged(int count, String status) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count carte: $status',
      one: '1 carta: $status',
    );
    return '$_temp0';
  }

  @override
  String inventoryCardStatusChanged(String name, String status) {
    return '$name: $status';
  }

  @override
  String inventorySkippedInDeck(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count carte in mazzo non modificate (si gestiscono dal mazzo)',
      one: '1 carta in mazzo non modificata (si gestisce dal mazzo)',
    );
    return '$_temp0';
  }

  @override
  String get inventoryNothingChanged => 'Nessuna carta modificata';

  @override
  String get inventoryUndo => 'Annulla';

  @override
  String inventorySwipeRemove(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Rimuovi tutte ($count)',
      one: 'Rimuovi',
    );
    return '$_temp0';
  }

  @override
  String inventorySwipeRemoveCopies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Rimuovi $count copie',
      one: 'Rimuovi 1 copia',
    );
    return '$_temp0';
  }

  @override
  String inventoryPendingBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count carte da confermare',
      one: '1 carta da confermare',
    );
    return '$_temp0';
  }

  @override
  String get inventoryPendingShow => 'Mostra';

  @override
  String inventoryPendingActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Da confermare: $count',
      zero: 'Nessuna carta da confermare',
    );
    return '$_temp0';
  }

  @override
  String get inventoryPendingReview => 'Rivedi';

  @override
  String get inventoryPendingShowAll => 'Mostra tutte le carte';

  @override
  String inventoryA11yConfirm(String status) {
    return 'Conferma come $status';
  }
}
