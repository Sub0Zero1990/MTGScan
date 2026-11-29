import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_scanner/core/contracts/contracts.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/core/fakes/fakes.dart';
import 'package:mtg_scanner/features/ai/data/ai_exception.dart';
import 'package:mtg_scanner/features/ai/data/openrouter_client.dart';
import 'package:mtg_scanner/features/ai/data/openrouter_connection_service.dart';
import 'package:mtg_scanner/features/ai/data/openrouter_oauth.dart';
import 'package:mtg_scanner/features/ai/data/pkce.dart';

import 'ai_test_utils.dart';

void main() {
  late FakeSecureStore secure;
  late FakeSettingsStore settings;
  late ScriptedAdapter http;
  late HttpClient browser;

  setUp(() {
    secure = FakeSecureStore();
    settings = FakeSettingsStore();
    http = ScriptedAdapter([(200, fixtureJson('auth_keys_response.json'))]);
    // HttpClient vero (il binding dei test lo sostituisce con uno finto).
    final saved = HttpOverrides.current;
    HttpOverrides.global = null;
    addTearDown(() => HttpOverrides.global = saved);
    browser = HttpClient()..findProxy = (_) => 'DIRECT';
    addTearDown(() => browser.close(force: true));
  });

  OpenRouterConnectionService service({
    WebAuthenticator? authenticator,
    OpenRouterCallbackMode mode = OpenRouterCallbackMode.loopback,
  }) => OpenRouterConnectionService(
    secureStore: secure,
    settings: settings,
    client: OpenRouterClient(dio: scriptedDio(http)),
    authenticator: authenticator ?? _fail,
    callbackMode: mode,
    clock: () => DateTime(2026, 11, 29),
  );

  test('stato iniziale da SecureStore e SettingsStore', () async {
    expect(await service().status(), const AiConnectionStatus());
    secure = FakeSecureStore({SecureKeys.openRouterKey: 'sk-or-v1-x'});
    settings = FakeSettingsStore({
      SettingsKeys.aiModelId: 'openai/gpt-4.1-mini',
    });
    expect(
      await service().status(),
      const AiConnectionStatus(connected: true, modelId: 'openai/gpt-4.1-mini'),
    );
  });

  test('connect (loopback): OpenRouter richiama localhost, la chiave '
      'finisce solo nel SecureStore', () async {
    late Uri opened;
    final s = service(
      authenticator: ({required url, required callbackUrlScheme}) async {
        opened = Uri.parse(url);
        expect(callbackUrlScheme, 'mtgscanner');
        // Simula OpenRouter: redirect a callback_url con code e state.
        final cb = Uri.parse(opened.queryParameters['callback_url']!);
        expect(cb.host, 'localhost');
        final hit = cb.replace(
          host: '127.0.0.1',
          queryParameters: {
            'code': 'AUTH-CODE',
            'state': opened.queryParameters['state'],
          },
        );
        final req = await browser.getUrl(hit);
        req.followRedirects = false;
        final res = await req.close();
        expect(res.statusCode, HttpStatus.found);
        return res.headers.value(HttpHeaders.locationHeader)!;
      },
    );
    final statuses = <AiConnectionStatus>[];
    final sub = s.watchStatus().listen(statuses.add);
    addTearDown(sub.cancel);

    await s.connect();

    expect(opened.host, 'openrouter.ai');
    expect(opened.queryParameters['code_challenge_method'], 'S256');
    expect(
      await secure.read(SecureKeys.openRouterKey),
      startsWith('sk-or-v1-'),
    );
    expect(await settings.getString(SettingsKeys.aiModelId), isNull);
    // Lo scambio usa il verifier che corrisponde al challenge inviato.
    final body = requestBody(http.requests.single);
    expect(body['code'], 'AUTH-CODE');
    expect(
      codeChallengeS256(body['code_verifier'] as String),
      opened.queryParameters['code_challenge'],
    );
    await pumpEventQueue();
    expect(statuses.last.connected, isTrue);

    await s.disconnect();
    expect(await secure.read(SecureKeys.openRouterKey), isNull);
    await pumpEventQueue();
    expect(statuses.last.connected, isFalse);
  });

  test('connect (schema custom): codice dalla URL di ritorno', () async {
    final s = service(
      mode: OpenRouterCallbackMode.customScheme,
      authenticator: ({required url, required callbackUrlScheme}) async {
        final q = Uri.parse(url).queryParameters;
        expect(q['callback_url'], 'mtgscanner://openrouter-callback');
        return 'mtgscanner://openrouter-callback?code=C9&state=${q['state']}';
      },
    );
    await s.connect();
    expect(requestBody(http.requests.single)['code'], 'C9');
    expect((await s.status()).connected, isTrue);
  });

  test('annullato dall\'utente: nessuna chiave, nessuno scambio', () async {
    final s = service(
      authenticator: ({required url, required callbackUrlScheme}) async =>
          throw const AiException(AiErrorKind.cancelled),
    );
    await expectLater(
      s.connect(),
      throwsA(
        isA<AiException>().having((e) => e.kind, 'kind', AiErrorKind.cancelled),
      ),
    );
    expect(await secure.read(SecureKeys.openRouterKey), isNull);
    expect(http.requests, isEmpty);
    expect((await s.status()).connected, isFalse);
  });

  test('scambio rifiutato (403) → authFailed e nessuna chiave', () async {
    http = ScriptedAdapter([(403, fixtureJson('auth_keys_403.json'))]);
    final s = service(
      mode: OpenRouterCallbackMode.customScheme,
      authenticator: ({required url, required callbackUrlScheme}) async =>
          'mtgscanner://openrouter-callback?code=OLD',
    );
    await expectLater(
      s.connect(),
      throwsA(
        isA<AiException>().having(
          (e) => e.kind,
          'kind',
          AiErrorKind.authFailed,
        ),
      ),
    );
    expect(await secure.read(SecureKeys.openRouterKey), isNull);
  });

  test('modelli e scelta persistita (null = consigliato)', () async {
    http = ScriptedAdapter([(200, fixtureJson('models.json'))]);
    final s = service();
    final models = await s.models();
    expect(models.first.recommended, isTrue);
    expect((await s.resolveModel()).id, 'anthropic/claude-haiku-5.5');

    await s.selectModel('openai/gpt-4.1-mini');
    expect(
      await settings.getString(SettingsKeys.aiModelId),
      'openai/gpt-4.1-mini',
    );
    expect((await s.status()).modelId, 'openai/gpt-4.1-mini');
    final chosen = await s.resolveModel();
    expect(chosen.id, 'openai/gpt-4.1-mini');
    expect(chosen.supportsJsonSchema, isTrue);

    await s.selectModel(null);
    expect(await settings.getString(SettingsKeys.aiModelId), isNull);
    // Lista in cache: una sola richiesta.
    expect(http.requests, hasLength(1));
  });

  test(
    'modelli non raggiungibili: resolveModel ripiega sul candidato',
    () async {
      http = ScriptedAdapter([
        (
          503,
          {
            'error': {'code': 503, 'message': 'down'},
          },
        ),
      ]);
      final s = service();
      expect((await s.resolveModel()).id, 'anthropic/claude-haiku-5.5');
    },
  );
}

Future<String> _fail({
  required String url,
  required String callbackUrlScheme,
}) => throw StateError('authenticator non previsto');
