import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_scanner/features/ai/data/ai_exception.dart';
import 'package:mtg_scanner/features/ai/data/openrouter_oauth.dart';
import 'package:mtg_scanner/features/ai/data/pkce.dart';

void main() {
  group('PKCE (RFC 7636)', () {
    test('challenge S256 del vettore di test dell\'Appendice B', () {
      expect(
        codeChallengeS256('dBjftJeZ4CVP-mB92K27uhbUJU1p1r_wW1gFWFOEjXk'),
        'E9Melhoa2OwvFrEMTJguCHaoeK1t8URWbuGJSstw-cM',
      );
    });

    test('il verifier dai byte dell\'Appendice B è quello della RFC', () {
      const octets = [
        116, 24, 223, 180, 151, 153, 224, 37, 79, 250, 96, 125, 216, 173, //
        187, 186, 22, 212, 37, 77, 105, 214, 191, 240, 91, 88, 5, 88, 83, //
        132, 141, 121,
      ];
      expect(
        base64UrlNoPadding(octets),
        'dBjftJeZ4CVP-mB92K27uhbUJU1p1r_wW1gFWFOEjXk',
      );
    });

    test('verifier: 43..128 caratteri non riservati, sempre diverso', () {
      final seen = <String>{};
      for (var i = 0; i < 200; i++) {
        final v = generateCodeVerifier();
        expect(v.length, inInclusiveRange(43, 128));
        expect(kPkceVerifierPattern.hasMatch(v), isTrue, reason: v);
        expect(v.contains('='), isFalse);
        seen.add(v);
      }
      expect(seen, hasLength(200));
      expect(generateCodeVerifier(byteLength: 96).length, 128);
    });

    test('PkcePair.generate: challenge coerente e metodo S256', () {
      final pair = PkcePair.generate(random: Random(7));
      expect(pair.challenge, codeChallengeS256(pair.verifier));
      expect(pair.challenge, isNot(contains('=')));
      expect(pair.challenge.length, 43);
      expect(PkcePair.method, 'S256');
    });
  });

  group('URL di autorizzazione', () {
    test('parametri documentati da OpenRouter, codificati', () {
      final url = buildOpenRouterAuthUrl(
        callbackUrl: 'http://localhost:51423/callback',
        codeChallenge: 'E9Melhoa2OwvFrEMTJguCHaoeK1t8URWbuGJSstw-cM',
        state: 'abc',
      );
      expect(url.scheme, 'https');
      expect(url.host, 'openrouter.ai');
      expect(url.path, '/auth');
      expect(url.queryParameters, {
        'callback_url': 'http://localhost:51423/callback',
        'code_challenge': 'E9Melhoa2OwvFrEMTJguCHaoeK1t8URWbuGJSstw-cM',
        'code_challenge_method': 'S256',
        'state': 'abc',
        'key_label': 'MTG Scanner',
      });
      expect(
        url.toString(),
        startsWith(
          'https://openrouter.ai/auth?callback_url=http%3A%2F%2Flocalhost%3A51423%2Fcallback'
          '&code_challenge=E9Melhoa2OwvFrEMTJguCHaoeK1t8URWbuGJSstw-cM'
          '&code_challenge_method=S256',
        ),
      );
    });

    test('senza state e key_label', () {
      final url = buildOpenRouterAuthUrl(
        callbackUrl: kOAuthAppCallback,
        codeChallenge: 'x',
        keyLabel: null,
      );
      expect(url.queryParameters.keys, [
        'callback_url',
        'code_challenge',
        'code_challenge_method',
      ]);
      expect(
        url.queryParameters['callback_url'],
        'mtgscanner://openrouter-callback',
      );
    });
  });

  group('codeFromCallback', () {
    test('codice con state corretto o assente', () {
      expect(
        codeFromCallback(
          Uri.parse('mtgscanner://openrouter-callback?code=C1&state=S'),
          expectedState: 'S',
        ),
        'C1',
      );
      expect(
        codeFromCallback(
          Uri.parse('mtgscanner://openrouter-callback?code=C2'),
          expectedState: 'S',
        ),
        'C2',
      );
    });

    test('state diverso, codice mancante, rifiuto', () {
      expect(
        () => codeFromCallback(
          Uri.parse('x://y?code=C&state=other'),
          expectedState: 'S',
        ),
        throwsA(
          isA<AiException>().having(
            (e) => e.kind,
            'kind',
            AiErrorKind.authFailed,
          ),
        ),
      );
      expect(
        () => codeFromCallback(Uri.parse('x://y')),
        throwsA(
          isA<AiException>().having(
            (e) => e.kind,
            'kind',
            AiErrorKind.authFailed,
          ),
        ),
      );
      expect(
        () => codeFromCallback(Uri.parse('x://y?error=access_denied')),
        throwsA(
          isA<AiException>().having(
            (e) => e.kind,
            'kind',
            AiErrorKind.cancelled,
          ),
        ),
      );
    });
  });

  group('LoopbackCallbackServer', () {
    late HttpClient http;
    setUp(() {
      // Il binding dei test sostituisce HttpClient con un finto che
      // risponde sempre 400: qui serve quello vero, sul solo loopback.
      final saved = HttpOverrides.current;
      HttpOverrides.global = null;
      addTearDown(() => HttpOverrides.global = saved);
      http = HttpClient()..findProxy = (_) => 'DIRECT';
    });
    tearDown(() => http.close(force: true));

    Future<HttpClientResponse> get(Uri uri) async {
      final req = await http.getUrl(uri);
      req.followRedirects = false;
      return req.close();
    }

    test(
      'riceve il codice e reindirizza allo schema senza il codice',
      () async {
        final server = await LoopbackCallbackServer.start(expectedState: 'S1');
        addTearDown(server.close);
        expect(server.callbackUrl, 'http://localhost:${server.port}/callback');

        final res = await get(
          Uri.parse(
            'http://127.0.0.1:${server.port}/callback?code=CODE&state=S1',
          ),
        );
        expect(res.statusCode, HttpStatus.found);
        final location = res.headers.value(HttpHeaders.locationHeader)!;
        expect(location, 'mtgscanner://openrouter-callback');
        expect(location, isNot(contains('CODE')));
        expect(await server.code, 'CODE');
      },
    );

    test(
      'state sbagliato → 400 e il flusso resta aperto; altri path 404',
      () async {
        final server = await LoopbackCallbackServer.start(expectedState: 'S1');
        addTearDown(server.close);
        final wrong = await get(
          Uri.parse(
            'http://127.0.0.1:${server.port}/callback?code=X&state=BAD',
          ),
        );
        expect(wrong.statusCode, HttpStatus.badRequest);
        final other = await get(
          Uri.parse('http://127.0.0.1:${server.port}/favicon.ico'),
        );
        expect(other.statusCode, HttpStatus.notFound);
        expect(server.hasResult, isFalse);

        final ok = await get(
          Uri.parse(
            'http://127.0.0.1:${server.port}/callback?code=GOOD&state=S1',
          ),
        );
        expect(ok.statusCode, HttpStatus.found);
        expect(await server.code, 'GOOD');
      },
    );

    test('callback senza codice → errore e redirect con error', () async {
      final server = await LoopbackCallbackServer.start(expectedState: 'S1');
      addTearDown(server.close);
      final codeFuture = server.code;
      final expectation = expectLater(codeFuture, throwsA(isA<AiException>()));
      final res = await get(
        Uri.parse(
          'http://127.0.0.1:${server.port}/callback?error=access_denied',
        ),
      );
      expect(res.statusCode, HttpStatus.found);
      expect(
        res.headers.value(HttpHeaders.locationHeader),
        'mtgscanner://openrouter-callback?error=cancelled',
      );
      await expectation;
    });
  });
}
