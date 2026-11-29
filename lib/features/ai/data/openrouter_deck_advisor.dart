import 'dart:math';

import '../../../core/contracts/contracts.dart';
import '../../../core/domain/domain.dart';
import 'ai_exception.dart';
import 'deck_idea_parser.dart';
import 'deck_idea_prompt.dart';
import 'deck_idea_store.dart';
import 'deck_idea_validator.dart';
import 'openrouter_client.dart';
import 'openrouter_connection_service.dart';
import 'openrouter_models.dart';

/// [AiDeckAdvisor] reale su OpenRouter.
///
/// 1. riepilogo della collezione (solo nomi e quantità);
/// 2. chat completion con `response_format: json_schema` se il modello lo
///    supporta (altrimenti, o se il provider lo rifiuta, solo prompt +
///    estrazione tollerante del JSON);
/// 3. validazione dei nomi sul catalogo e calcolo locale di possesso, carte
///    negli annunci e costo per completare ([DeckIdeaValidator]);
/// 4. salvataggio in `ai_deck_ideas` ([DeckIdeaStore]).
///
/// Con 401 la chiave viene cancellata (revocata su OpenRouter): la UI torna
/// a "Collega OpenRouter".
class OpenRouterDeckAdvisor implements AiDeckAdvisor {
  OpenRouterDeckAdvisor({
    required this.connection,
    required this.client,
    required this.inventory,
    required this.validator,
    required this.store,
    this._clock = DateTime.now,
    this.maxTokens = 12000,
  });

  final OpenRouterConnectionService connection;
  final OpenRouterClient client;
  final InventoryRepository inventory;
  final DeckIdeaValidator validator;
  final DeckIdeaStore store;
  final DateTime Function() _clock;

  /// Limite di token in uscita (tre liste da 100 carte ≈ 4-6k token).
  final int maxTokens;

  @override
  Future<List<DeckIdea>> suggestIdeas(DeckIdeaRequest request) async {
    final key = await connection.apiKey();
    if (key == null) throw const AiException(AiErrorKind.notConnected);
    final model = await connection.resolveModel();
    final summary = await CollectionSummary.fromInventory(inventory);
    final messages = buildDeckIdeaMessages(request, summary);
    final String content;
    try {
      content = await _complete(key, model, messages);
    } on AiException catch (e) {
      if (e.kind == AiErrorKind.unauthorized) await connection.disconnect();
      rethrow;
    }
    final raw = parseDeckIdeasResponse(content);
    final ideas = await validator.validate(raw, request);
    if (ideas.isEmpty) return const [];
    return store.save(request, ideas, modelId: model.id, createdAt: _clock());
  }

  Future<String> _complete(
    String key,
    OpenRouterModel model,
    List<Map<String, String>> messages,
  ) async {
    Future<ChatCompletionResult> send(Map<String, Object?>? format) =>
        client.chat(
          apiKey: key,
          model: model.id,
          messages: messages,
          responseFormat: format,
          maxTokens: model.maxCompletionTokens == null
              ? maxTokens
              : min(maxTokens, model.maxCompletionTokens!),
          temperature: 0.7,
        );

    ChatCompletionResult result;
    final structured = model.supportsJsonSchema
        ? kDeckIdeasResponseFormat
        : (model.supportsResponseFormat ? const {'type': 'json_object'} : null);
    if (structured == null) {
      result = await send(null);
    } else {
      try {
        result = await send(structured);
      } on AiException catch (e) {
        // Nessun provider accetta response_format / schema rifiutato:
        // si riprova con il solo prompt.
        if (e.kind != AiErrorKind.badRequest &&
            e.kind != AiErrorKind.modelUnavailable) {
          rethrow;
        }
        result = await send(null);
      }
    }
    if (result.content.trim().isEmpty) {
      throw AiException(
        AiErrorKind.invalidResponse,
        result.truncated ? 'risposta troncata' : 'risposta vuota',
      );
    }
    return result.content;
  }
}
