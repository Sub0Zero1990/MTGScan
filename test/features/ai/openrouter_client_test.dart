import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart' hide Matcher;
import 'package:mtg_scanner/features/ai/data/ai_exception.dart';
import 'package:mtg_scanner/features/ai/data/openrouter_client.dart';
import 'package:mtg_scanner/features/ai/data/openrouter_models.dart';

import 'ai_test_utils.dart';

Matcher throwsAi(AiErrorKind kind) =>
    throwsA(isA<AiException>().having((e) => e.kind, 'kind', kind));

void main() {
  late Dio dio;
  late DioAdapter adapter;
  late OpenRouterClient client;
  late List<RequestOptions> sent;

  setUp(() {
    dio = Dio(OpenRouterClient.defaultOptions);
    adapter = DioAdapter(
      dio: dio,
      matcher: const UrlRequestMatcher(matchMethod: true),
    );
    sent = [];
    dio.interceptors.insert(
      0,
      InterceptorsWrapper(
        onRequest: (o, h) {
          sent.add(o);
          h.next(o);
        },
      ),
    );
    client = OpenRouterClient(dio: dio);
  });

  group('scambio del codice (POST /auth/keys)', () {
    test('invia code, code_verifier e S256 e restituisce la chiave', () async {
      adapter.onPost(
        '/auth/keys',
        (s) => s.reply(200, fixtureJson('auth_keys_response.json')),
      );
      final key = await client.exchangeCode(code: 'CODE', codeVerifier: 'VER');
      expect(key, startsWith('sk-or-v1-'));
      expect(
        sent.single.uri.toString(),
        'https://openrouter.ai/api/v1/auth/keys',
      );
      expect(sent.single.method, 'POST');
      expect(sent.single.contentType, Headers.jsonContentType);
      expect(requestBody(sent.single), {
        'code': 'CODE',
        'code_verifier': 'VER',
        'code_challenge_method': 'S256',
      });
      expect(sent.single.headers['Authorization'], isNull);
    });

    test('403 → authFailed, risposta senza key → authFailed', () async {
      adapter.onPost(
        '/auth/keys',
        (s) => s.reply(403, fixtureJson('auth_keys_403.json')),
      );
      await expectLater(
        client.exchangeCode(code: 'C', codeVerifier: 'V'),
        throwsAi(AiErrorKind.authFailed),
      );
      adapter.onPost(
        '/auth/keys',
        (s) => s.reply(400, {
          'error': {'code': 400, 'message': 'Invalid code_challenge_method'},
        }),
      );
      await expectLater(
        client.exchangeCode(code: 'C', codeVerifier: 'V'),
        throwsAi(AiErrorKind.authFailed),
      );
      adapter.onPost('/auth/keys', (s) => s.reply(200, {'user_id': 'x'}));
      await expectLater(
        client.exchangeCode(code: 'C', codeVerifier: 'V'),
        throwsAi(AiErrorKind.authFailed),
      );
    });
  });

  group('modelli (GET /models)', () {
    test('fixture reale ridotta', () async {
      adapter.onGet('/models', (s) => s.reply(200, fixtureJson('models.json')));
      final models = await client.fetchModels();
      expect(models, hasLength(8));
      final haiku = models.first;
      expect(haiku.id, 'anthropic/claude-haiku-5.5');
      expect(haiku.name, 'Anthropic: Claude Haiku 5.5');
      expect(haiku.contextLength, 1000000);
      expect(haiku.supportsJsonSchema, isTrue);
      expect(haiku.promptPrice, closeTo(0.0000001, 1e-12));
      final llama = models.firstWhere(
        (m) => m.id == 'meta-llama/llama-3.1-70b-instruct',
      );
      expect(llama.supportsResponseFormat, isFalse);
      final gemini25 = models.firstWhere(
        (m) => m.id == 'google/gemini-2.5-flash',
      );
      expect(gemini25.expirationDate, DateTime.parse('2026-12-01'));
      expect(llama.maxCompletionTokens, 8192);
    });

    test('lista vuota → invalidResponse; rete assente → network', () async {
      adapter.onGet('/models', (s) => s.reply(200, {'data': <Object>[]}));
      await expectLater(
        client.fetchModels(),
        throwsAi(AiErrorKind.invalidResponse),
      );
      adapter.onGet(
        '/models',
        (s) => s.throws(
          0,
          DioException.connectionError(
            requestOptions: RequestOptions(path: '/models'),
            reason: 'offline',
          ),
        ),
      );
      await expectLater(client.fetchModels(), throwsAi(AiErrorKind.network));
    });

    test('voci malformate ignorate', () {
      final models = parseOpenRouterModels({
        'data': [
          {
            'id': 'a/b',
            'name': 'AB',
            'pricing': {'prompt': 'x'},
          },
          {'name': 'senza id'},
          'stringa',
          {'id': 'c/d', 'context_length': 'non numero'},
        ],
      });
      expect(models.map((m) => m.id), ['a/b']);
      expect(models.single.promptPrice, isNull);
      expect(parseOpenRouterModels('boh'), isEmpty);
    });
  });

  group('chat completion', () {
    test('header, corpo e contenuto', () async {
      adapter.onPost(
        '/chat/completions',
        (s) => s.reply(200, fixtureJson('chat_commander_structured.json')),
      );
      final result = await client.chat(
        apiKey: 'sk-test',
        model: 'anthropic/claude-haiku-5.5',
        messages: const [
          {'role': 'user', 'content': 'ciao'},
        ],
        responseFormat: const {'type': 'json_object'},
        maxTokens: 100,
      );
      expect(result.content, contains('"ideas"'));
      expect(result.truncated, isFalse);
      final req = sent.single;
      expect(req.headers['Authorization'], 'Bearer sk-test');
      final body = requestBody(req);
      expect(body['model'], 'anthropic/claude-haiku-5.5');
      expect(body['response_format'], {'type': 'json_object'});
      expect(body['provider'], {'require_parameters': true});
      expect(body['max_tokens'], 100);
      expect(body.containsKey('temperature'), isFalse);
    });

    for (final (file, status, kind) in [
      ('error_401.json', 401, AiErrorKind.unauthorized),
      ('error_402.json', 402, AiErrorKind.noCredit),
      ('error_429.json', 429, AiErrorKind.rateLimited),
      ('error_400_response_format.json', 400, AiErrorKind.badRequest),
    ]) {
      test('HTTP $status → ${kind.name}', () async {
        adapter.onPost(
          '/chat/completions',
          (s) => s.reply(status, fixtureJson(file)),
        );
        await expectLater(
          client.chat(apiKey: 'k', model: 'm', messages: const []),
          throwsAi(kind),
        );
      });
    }

    test('timeout → timeout', () async {
      adapter.onPost(
        '/chat/completions',
        (s) => s.throws(
          0,
          DioException.receiveTimeout(
            timeout: const Duration(seconds: 1),
            requestOptions: RequestOptions(path: '/chat/completions'),
          ),
        ),
      );
      await expectLater(
        client.chat(apiKey: 'k', model: 'm', messages: const []),
        throwsAi(AiErrorKind.timeout),
      );
    });

    test('errore nel corpo con HTTP 200, contenuto a parti, troncato', () {
      expect(
        () => ChatCompletionResult.fromBody({
          'error': {'code': 402, 'message': 'no credit'},
        }),
        throwsAi(AiErrorKind.noCredit),
      );
      final parts = ChatCompletionResult.fromBody({
        'choices': [
          {
            'finish_reason': 'length',
            'message': {
              'content': [
                {'type': 'text', 'text': '{"ideas":'},
                {'type': 'text', 'text': '[]}'},
              ],
            },
          },
        ],
      });
      expect(parts.content, '{"ideas":[]}');
      expect(parts.truncated, isTrue);
      expect(
        () => ChatCompletionResult.fromBody({'choices': <Object>[]}),
        throwsAi(AiErrorKind.invalidResponse),
      );
    });
  });
}
