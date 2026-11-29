import 'package:dio/dio.dart';

import 'ai_exception.dart';
import 'openrouter_models.dart';
import 'pkce.dart';

/// Client HTTP minimale per OpenRouter (verificato su
/// https://openrouter.ai/docs, vedi `docs/ai-openrouter.md`).
class OpenRouterClient {
  OpenRouterClient({Dio? dio}) : _dio = dio ?? Dio(defaultOptions);

  static const String baseUrl = 'https://openrouter.ai/api/v1';

  static BaseOptions get defaultOptions => BaseOptions(
    baseUrl: baseUrl,
    connectTimeout: const Duration(seconds: 15),
    sendTimeout: const Duration(seconds: 30),
    // Tre liste da ~100 carte possono richiedere più di un minuto.
    receiveTimeout: const Duration(seconds: 150),
    headers: {'Accept': 'application/json', 'X-Title': 'MTG Scanner'},
  );

  final Dio _dio;

  /// Passo 2 del PKCE: `POST /auth/keys` → chiave API dell'utente.
  Future<String> exchangeCode({
    required String code,
    required String codeVerifier,
  }) async {
    final response = await _send(
      () => _dio.post<Object?>(
        '/auth/keys',
        data: {
          'code': code,
          'code_verifier': codeVerifier,
          'code_challenge_method': PkcePair.method,
        },
        options: Options(contentType: Headers.jsonContentType),
      ),
      authExchange: true,
    );
    final body = response.data;
    final key = body is Map ? body['key'] : null;
    if (key is! String || key.trim().isEmpty) {
      throw const AiException(AiErrorKind.authFailed, 'risposta senza key');
    }
    return key.trim();
  }

  /// `GET /models` (pubblico, senza chiave).
  Future<List<OpenRouterModel>> fetchModels() async {
    final response = await _send(() => _dio.get<Object?>('/models'));
    final models = parseOpenRouterModels(response.data);
    if (models.isEmpty) {
      throw const AiException(AiErrorKind.invalidResponse, 'lista vuota');
    }
    return models;
  }

  /// `POST /chat/completions` (non in streaming). Restituisce il testo del
  /// primo messaggio dell'assistente.
  Future<ChatCompletionResult> chat({
    required String apiKey,
    required String model,
    required List<Map<String, String>> messages,
    Map<String, Object?>? responseFormat,
    int? maxTokens,
    double? temperature,
  }) async {
    final response = await _send(
      () => _dio.post<Object?>(
        '/chat/completions',
        data: {
          'model': model,
          'messages': messages,
          'response_format': ?responseFormat,
          // Con response_format: solo provider che lo supportano davvero.
          if (responseFormat != null) 'provider': {'require_parameters': true},
          'max_tokens': ?maxTokens,
          'temperature': ?temperature,
        },
        options: Options(
          contentType: Headers.jsonContentType,
          headers: {'Authorization': 'Bearer $apiKey'},
        ),
      ),
    );
    return ChatCompletionResult.fromBody(response.data);
  }

  Future<Response<Object?>> _send(
    Future<Response<Object?>> Function() request, {
    bool authExchange = false,
  }) async {
    try {
      return await request();
    } on DioException catch (e) {
      throw mapDioException(e, authExchange: authExchange);
    }
  }
}

/// Esito di una chat completion.
class ChatCompletionResult {
  const ChatCompletionResult({required this.content, this.finishReason});

  /// Accetta `content` come stringa o come lista di parti `{type, text}`.
  /// Un oggetto `error` nel corpo (anche con HTTP 200) diventa
  /// [AiException].
  factory ChatCompletionResult.fromBody(Object? body) {
    if (body is! Map) {
      throw const AiException(AiErrorKind.invalidResponse, 'corpo non JSON');
    }
    final error = body['error'];
    if (error is Map) {
      throw aiExceptionForStatus(
        (error['code'] as num?)?.toInt() ?? 500,
        error['message']?.toString(),
      );
    }
    final choices = body['choices'];
    if (choices is! List || choices.isEmpty || choices.first is! Map) {
      throw const AiException(AiErrorKind.invalidResponse, 'nessuna scelta');
    }
    final choice = choices.first as Map;
    final choiceError = choice['error'];
    if (choiceError is Map) {
      throw aiExceptionForStatus(
        (choiceError['code'] as num?)?.toInt() ?? 500,
        choiceError['message']?.toString(),
      );
    }
    final message = choice['message'];
    final content = message is Map ? message['content'] : null;
    final text = switch (content) {
      final String s => s,
      final List<Object?> parts =>
        parts
            .map((p) => p is Map ? p['text'] : (p is String ? p : null))
            .whereType<String>()
            .join(),
      _ => '',
    };
    return ChatCompletionResult(
      content: text,
      finishReason: choice['finish_reason'] as String?,
    );
  }

  final String content;
  final String? finishReason;

  /// La risposta è stata troncata per il limite di token.
  bool get truncated => finishReason == 'length';
}

/// Mappa un errore HTTP di OpenRouter su [AiErrorKind].
AiException aiExceptionForStatus(
  int status,
  String? message, {
  bool authExchange = false,
}) {
  final kind = switch (status) {
    401 => authExchange ? AiErrorKind.authFailed : AiErrorKind.unauthorized,
    402 => AiErrorKind.noCredit,
    400 || 403 || 405 when authExchange => AiErrorKind.authFailed,
    // In chat 403 = moderazione, guardrail o permessi: la chiave è valida
    // (https://openrouter.ai/docs/api_reference/errors-and-debugging).
    403 => AiErrorKind.forbidden,
    404 => AiErrorKind.modelUnavailable,
    // 503 = nessun provider soddisfa i requisiti (es. require_parameters).
    503 => AiErrorKind.modelUnavailable,
    408 => AiErrorKind.timeout,
    429 => AiErrorKind.rateLimited,
    400 || 405 || 422 => AiErrorKind.badRequest,
    >= 500 => AiErrorKind.server,
    _ => AiErrorKind.server,
  };
  return AiException(kind, message == null ? '$status' : '$status $message');
}

AiException mapDioException(DioException e, {bool authExchange = false}) {
  switch (e.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.transformTimeout:
      return AiException(AiErrorKind.timeout, e.message);
    case DioExceptionType.connectionError:
      return AiException(AiErrorKind.network, e.message);
    case DioExceptionType.cancel:
      return AiException(AiErrorKind.cancelled, e.message);
    case DioExceptionType.badResponse:
      final data = e.response?.data;
      final error = data is Map ? data['error'] : null;
      final message = error is Map
          ? error['message']?.toString()
          : (error is String ? error : null);
      return aiExceptionForStatus(
        e.response?.statusCode ?? 500,
        message,
        authExchange: authExchange,
      );
    case DioExceptionType.badCertificate:
    case DioExceptionType.unknown:
      return AiException(AiErrorKind.network, e.message);
  }
}
