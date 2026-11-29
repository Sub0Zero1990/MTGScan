import 'package:freezed_annotation/freezed_annotation.dart';

import 'deck.dart';
import 'enums.dart';
import 'money.dart';

part 'ai.freezed.dart';
part 'ai.g.dart';

/// Modello OpenRouter (`/api/v1/models`).
@freezed
abstract class AiModelInfo with _$AiModelInfo {
  const factory AiModelInfo({
    required String id,
    required String name,
    int? contextLength,
    @Default(false) bool recommended,
  }) = _AiModelInfo;

  factory AiModelInfo.fromJson(Map<String, dynamic> json) =>
      _$AiModelInfoFromJson(json);
}

@freezed
abstract class AiConnectionStatus with _$AiConnectionStatus {
  const factory AiConnectionStatus({
    @Default(false) bool connected,

    /// Modello scelto; `null` = "Consigliato".
    String? modelId,
  }) = _AiConnectionStatus;

  factory AiConnectionStatus.fromJson(Map<String, dynamic> json) =>
      _$AiConnectionStatusFromJson(json);
}

/// Parametri di una richiesta di idee (filtri + campo "Chiedi…").
@freezed
abstract class DeckIdeaRequest with _$DeckIdeaRequest {
  const factory DeckIdeaRequest({
    @Default(DeckFormat.commander) DeckFormat format,

    /// Filtro "Fino a 30 €" sul costo per completare.
    Money? maxCostToComplete,

    /// Testo libero dell'utente ("draghi sotto i 20 €").
    String? prompt,
    @Default(3) int count,
  }) = _DeckIdeaRequest;

  factory DeckIdeaRequest.fromJson(Map<String, dynamic> json) =>
      _$DeckIdeaRequestFromJson(json);
}

/// Un'idea di mazzo. Possesso e costo sono calcolati **localmente**.
@freezed
abstract class DeckIdea with _$DeckIdea {
  const factory DeckIdea({
    required String id,

    /// Titolo della card (`Tatyova, Benthic Druid`).
    required String title,
    String? commanderName,
    @Default(DeckFormat.commander) DeckFormat format,
    @Default(<MtgColor>[]) List<MtgColor> colors,

    /// Tema breve (`Terre e pescate`).
    required String theme,

    /// Nota dell'IA o calcolata (`Hai già 68 carte…`).
    String? note,
    @Default(<DeckEntryDraft>[]) List<DeckEntryDraft> cards,

    /// Completamento calcolato localmente (WP-G usa i dati inventario).
    required DeckCompletion completion,
  }) = _DeckIdea;

  factory DeckIdea.fromJson(Map<String, dynamic> json) =>
      _$DeckIdeaFromJson(json);
}
