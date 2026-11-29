import 'package:freezed_annotation/freezed_annotation.dart';

import 'card_print.dart';
import 'enums.dart';
import 'inventory.dart';
import 'money.dart';

part 'marketplace.freezed.dart';
part 'marketplace.g.dart';

/// Un annuncio (tabella `listings`).
@freezed
abstract class Listing with _$Listing {
  const factory Listing({
    required int id,
    required int inventoryItemId,
    required Marketplace marketplace,

    /// Prezzo unitario.
    required Money price,
    @Default(1) int quantity,
    @Default(ListingStatus.draft) ListingStatus status,

    /// Id del product su CardTrader (o riferimento export per Cardmarket).
    String? externalId,
    String? errorMessage,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _Listing;

  factory Listing.fromJson(Map<String, dynamic> json) =>
      _$ListingFromJson(json);
}

/// Richiesta di pubblicazione/export di una carta.
@freezed
abstract class ListingRequest with _$ListingRequest {
  const factory ListingRequest({
    required int inventoryItemId,
    required CardPrint cardPrint,
    required CardLanguage language,
    @Default(false) bool foil,
    required Condition condition,
    required int quantity,

    /// Prezzo unitario.
    required Money price,
  }) = _ListingRequest;

  factory ListingRequest.fromJson(Map<String, dynamic> json) =>
      _$ListingRequestFromJson(json);
}

@freezed
abstract class ListingResult with _$ListingResult {
  const factory ListingResult({
    required ListingRequest request,
    required bool success,
    String? externalId,
    String? errorMessage,
  }) = _ListingResult;

  factory ListingResult.fromJson(Map<String, dynamic> json) =>
      _$ListingResultFromJson(json);
}

/// Anteprima (dry-run) di una pubblicazione.
@freezed
abstract class ListingPreview with _$ListingPreview {
  const factory ListingPreview({
    required Marketplace marketplace,
    required List<ListingRequest> requests,

    /// Payload esatto che verrebbe inviato (JSON indentato).
    required String payload,
    @Default(<String>[]) List<String> warnings,
  }) = _ListingPreview;

  factory ListingPreview.fromJson(Map<String, dynamic> json) =>
      _$ListingPreviewFromJson(json);
}

/// File prodotto da [CardmarketExporter].
@freezed
abstract class ExportFile with _$ExportFile {
  const factory ExportFile({
    required String fileName,
    required String mimeType,
    required String content,
    @Default(0) int rowCount,
  }) = _ExportFile;

  factory ExportFile.fromJson(Map<String, dynamic> json) =>
      _$ExportFileFromJson(json);
}

/// Una riga del piano annunci (schermata Annunci).
@freezed
abstract class SellPlanLine with _$SellPlanLine {
  const factory SellPlanLine({
    required InventoryItem item,

    /// Prezzo unitario proposto (strategia o prezzo personalizzato).
    required Money unitPrice,

    /// Copie effettivamente pubblicabili (al netto della protezione mazzi).
    required int sellableQuantity,

    /// Copie della riga trattenute per i mazzi protetti
    /// (`item.quantity - sellableQuantity` per le righe `toSell`/`bulk`).
    @Default(0) int reservedQuantity,

    /// Mazzi che trattengono copie di questa riga (anche se solo in parte).
    @Default(<String>[]) List<String> reservedForDecks,
    @Default(false) bool customPrice,

    /// Valorizzato solo quando la riga è **interamente** esclusa
    /// ("Esclusa – Serve ad X"): riga `inDeck` o tutte le copie trattenute.
    String? excludedForDeck,
  }) = _SellPlanLine;

  const SellPlanLine._();

  factory SellPlanLine.fromJson(Map<String, dynamic> json) =>
      _$SellPlanLineFromJson(json);

  bool get excluded => excludedForDeck != null || sellableQuantity <= 0;
  Money get total => excluded ? Money.zero : unitPrice * sellableQuantity;
}

/// Piano annunci completo per una strategia.
///
/// - [lines]: righe `toSell` sopra soglia + righe `inDeck` (mostrate come
///   escluse); [bulkLines]: righe `bulk` o con prezzo unitario sotto
///   [bulkThreshold] (`Lotto bulk – N carte sotto 0,10 €`).
/// - [total] = somma di `SellPlanLine.total` di righe e bulk non escluse.
/// - [estimatedNet] = somma, riga per riga, del netto migliore tra i
///   marketplace abilitati della riga (`item.sellOn`), calcolato con
///   `FeeCalculator.estimate` sul totale della riga.
@freezed
abstract class SellPlan with _$SellPlan {
  const factory SellPlan({
    required PricingStrategy strategy,
    @Default(<SellPlanLine>[]) List<SellPlanLine> lines,

    /// Carte raggruppate nel "Lotto bulk" (sotto soglia, es. 0,10 €).
    @Default(<SellPlanLine>[]) List<SellPlanLine> bulkLines,
    @Default(Money(10)) Money bulkThreshold,
    required Money total,
    required Money estimatedNet,
  }) = _SellPlan;

  const SellPlan._();

  factory SellPlan.fromJson(Map<String, dynamic> json) =>
      _$SellPlanFromJson(json);

  /// Copie pronte da vendere (righe non escluse + bulk).
  int get readyCount => [
    ...lines,
    ...bulkLines,
  ].where((l) => !l.excluded).fold(0, (s, l) => s + l.sellableQuantity);

  /// Copie **singole** pronte da vendere: righe non escluse, **senza** il
  /// lotto bulk (che non si pubblica carta per carta). È il numero della
  /// card "Pronte da vendere", del contatore "Da vendere" in Home e di
  /// "N carte pronte" in Annunci.
  int get singlesCount =>
      lines.where((l) => !l.excluded).fold(0, (s, l) => s + l.sellableQuantity);

  /// Valore delle copie di [singlesCount].
  Money get singlesTotal => Money.sum(lines.map((l) => l.total));

  /// Copie nel lotto bulk (mostrate a parte: "Lotto bulk: N carte").
  int get bulkCount => bulkLines.fold(0, (s, l) => s + l.sellableQuantity);

  /// Valore del lotto bulk.
  Money get bulkTotal => Money.sum(bulkLines.map((l) => l.total));
}

/// Vendita registrata (tabella `sale_events`), fonte dei to-do
/// "venduta su X, rimuovila da Y".
@freezed
abstract class SaleEvent with _$SaleEvent {
  const factory SaleEvent({
    required int id,
    required Marketplace marketplace,
    String? externalOrderId,
    int? inventoryItemId,
    required String cardName,
    @Default(1) int quantity,
    Money? unitPrice,
    required DateTime soldAt,

    /// `true` quando l'utente ha rimosso la copia dall'altro marketplace.
    @Default(false) bool resolved,
  }) = _SaleEvent;

  factory SaleEvent.fromJson(Map<String, dynamic> json) =>
      _$SaleEventFromJson(json);
}

/// Ordine letto da un marketplace (polling CardTrader).
@freezed
abstract class MarketplaceOrder with _$MarketplaceOrder {
  const factory MarketplaceOrder({
    required String externalId,
    required Marketplace marketplace,
    required DateTime createdAt,
    @Default(<OrderLine>[]) List<OrderLine> lines,
  }) = _MarketplaceOrder;

  factory MarketplaceOrder.fromJson(Map<String, dynamic> json) =>
      _$MarketplaceOrderFromJson(json);
}

@freezed
abstract class OrderLine with _$OrderLine {
  const factory OrderLine({
    required String cardName,
    String? scryfallId,
    int? blueprintId,

    /// Id del product venduto (corrisponde a `Listing.externalId`).
    String? externalProductId,
    @Default(1) int quantity,
    Money? unitPrice,
  }) = _OrderLine;

  factory OrderLine.fromJson(Map<String, dynamic> json) =>
      _$OrderLineFromJson(json);
}

/// Account CardTrader restituito da `/info`.
@freezed
abstract class CardTraderAccount with _$CardTraderAccount {
  const factory CardTraderAccount({
    required int id,
    required String username,
    String? email,
  }) = _CardTraderAccount;

  factory CardTraderAccount.fromJson(Map<String, dynamic> json) =>
      _$CardTraderAccountFromJson(json);
}
