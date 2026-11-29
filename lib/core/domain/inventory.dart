import 'package:freezed_annotation/freezed_annotation.dart';

import 'card_print.dart';
import 'enums.dart';
import 'money.dart';

part 'inventory.freezed.dart';
part 'inventory.g.dart';

/// Binder, scatola o altro contenitore fisico.
@freezed
abstract class StorageLocation with _$StorageLocation {
  const factory StorageLocation({
    required int id,
    required String name,
    @Default(StorageLocationKind.binder) StorageLocationKind kind,
    @Default(0) int sortOrder,
  }) = _StorageLocation;

  factory StorageLocation.fromJson(Map<String, dynamic> json) =>
      _$StorageLocationFromJson(json);
}

/// Marketplace su cui una carta è in vendita di default.
const Set<Marketplace> kDefaultSellOn = {
  Marketplace.cardtrader,
  Marketplace.cardmarket,
};

/// Una riga dell'inventario: N copie identiche della stessa stampa.
///
/// Due righe vengono unite (merge delle quantità) quando coincidono
/// [mergeKey]: stampa, lingua, foil, condizione, posizione + pagina, stato e
/// mazzo. Prezzo, marketplace e note **non** fanno parte della chiave: nel
/// merge restano quelli della riga che sopravvive.
@freezed
abstract class InventoryItem with _$InventoryItem {
  const factory InventoryItem({
    required int id,
    required CardPrint cardPrint,

    /// Lingua fisica della copia (di norma uguale a `cardPrint.lang`).
    required CardLanguage language,
    @Default(false) bool foil,
    @Default(Condition.nearMint) Condition condition,
    StorageLocation? location,

    /// Pagina del binder (`Binder 2, p. 14`), se applicabile.
    int? page,
    @Default(1) int quantity,
    required ItemStatus status,

    /// Prezzo scelto dall'utente (schermata Prezzo). `null` = segue la
    /// strategia di prezzo corrente.
    Money? askingPrice,

    /// Marketplace su cui pubblicarla (interruttori "Dove la vendi").
    @Default(kDefaultSellOn) Set<Marketplace> sellOn,

    /// Mazzo a cui è assegnata (stato [ItemStatus.inDeck]).
    int? deckId,
    String? notes,
    required DateTime addedAt,
  }) = _InventoryItem;

  const InventoryItem._();

  factory InventoryItem.fromJson(Map<String, dynamic> json) =>
      _$InventoryItemFromJson(json);

  /// Chiave di merge (vedi WP-C).
  String get mergeKey => inventoryMergeKey(
    scryfallId: cardPrint.scryfallId,
    language: language,
    foil: foil,
    condition: condition,
    locationId: location?.id,
    page: page,
    status: status,
    deckId: deckId,
  );
}

/// Dati per creare una riga d'inventario (senza id).
@freezed
abstract class InventoryItemDraft with _$InventoryItemDraft {
  const factory InventoryItemDraft({
    required CardPrint cardPrint,
    required CardLanguage language,
    @Default(false) bool foil,
    @Default(Condition.nearMint) Condition condition,
    int? locationId,
    int? page,
    @Default(1) int quantity,
    required ItemStatus status,
    Money? askingPrice,
    @Default(kDefaultSellOn) Set<Marketplace> sellOn,
    int? deckId,
    String? notes,

    /// Se `null` il repository usa l'ora corrente.
    DateTime? addedAt,
  }) = _InventoryItemDraft;

  const InventoryItemDraft._();

  factory InventoryItemDraft.fromJson(Map<String, dynamic> json) =>
      _$InventoryItemDraftFromJson(json);

  String get mergeKey => inventoryMergeKey(
    scryfallId: cardPrint.scryfallId,
    language: language,
    foil: foil,
    condition: condition,
    locationId: locationId,
    page: page,
    status: status,
    deckId: deckId,
  );
}

/// Chiave di merge condivisa tra [InventoryItem] e [InventoryItemDraft].
String inventoryMergeKey({
  required String scryfallId,
  required CardLanguage language,
  required bool foil,
  required Condition condition,
  required int? locationId,
  required int? page,
  required ItemStatus status,
  required int? deckId,
}) =>
    '$scryfallId|${language.code}|${foil ? 'F' : 'N'}|${condition.code}|'
    '${locationId ?? '-'}|${page ?? '-'}|${status.name}|${deckId ?? '-'}';

/// Filtro per le query d'inventario.
@freezed
abstract class InventoryFilter with _$InventoryFilter {
  const factory InventoryFilter({
    /// `null` = tutti gli stati posseduti ([ItemStatus.owned]).
    Set<ItemStatus>? statuses,

    /// Ricerca testuale su nome oracle/stampato, set, posizione.
    @Default('') String query,
    int? locationId,
    int? deckId,
  }) = _InventoryFilter;

  const InventoryFilter._();

  static const InventoryFilter all = InventoryFilter();

  Set<ItemStatus> get effectiveStatuses => statuses ?? ItemStatus.owned;
}

/// Conteggi per la Home (somma delle quantità, non delle righe).
@freezed
abstract class InventoryStats with _$InventoryStats {
  const factory InventoryStats({
    @Default(<ItemStatus, int>{}) Map<ItemStatus, int> quantityByStatus,

    /// Righe distinte possedute.
    @Default(0) int distinctItems,
  }) = _InventoryStats;

  const InventoryStats._();

  int count(ItemStatus status) => quantityByStatus[status] ?? 0;

  /// Totale copie possedute (esclude le vendute).
  int get totalCards => ItemStatus.owned.fold(0, (sum, s) => sum + count(s));
}
