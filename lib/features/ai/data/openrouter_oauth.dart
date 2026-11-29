import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';

import 'ai_exception.dart';
import 'pkce.dart';

/// Schema registrato da WP0 per `flutter_web_auth_2` (`CallbackActivity`
/// in `AndroidManifest.xml`; su iOS `ASWebAuthenticationSession` non
/// richiede registrazioni in `Info.plist`).
const String kOAuthCallbackScheme = 'mtgscanner';

/// URL custom su cui torna il browser a fine flusso.
const String kOAuthAppCallback = '$kOAuthCallbackScheme://openrouter-callback';

/// Pagina di autorizzazione OpenRouter.
const String kOpenRouterAuthUrl = 'https://openrouter.ai/auth';

/// Etichetta precompilata per la chiave creata (`key_label`).
const String kOpenRouterKeyLabel = 'MTG Scanner';

/// Pagina delle chiavi su OpenRouter (revoca).
final Uri kOpenRouterKeysPage = Uri.parse(
  'https://openrouter.ai/settings/keys',
);

/// Come la pagina di OpenRouter restituisce il codice all'app.
enum OpenRouterCallbackMode {
  /// `callback_url = http://localhost:<porta>/callback` servito da un
  /// piccolo server HTTP dell'app sul loopback (documentato da OpenRouter:
  /// "Localhost callbacks are supported on any port"). Il server riceve il
  /// codice e risponde con un redirect a [kOAuthAppCallback], che chiude il
  /// browser di `flutter_web_auth_2`. Il codice non passa mai dallo schema
  /// custom (che altre app potrebbero registrare). **Default.**
  loopback,

  /// `callback_url = mtgscanner://openrouter-callback`. Non documentato da
  /// OpenRouter: da usare solo se verificato funzionante.
  customScheme,
}

/// URL di autorizzazione:
/// `https://openrouter.ai/auth?callback_url=…&code_challenge=…&code_challenge_method=S256`
/// più `state` (CSRF, restituito tale e quale) e `key_label`.
Uri buildOpenRouterAuthUrl({
  required String callbackUrl,
  required String codeChallenge,
  String? state,
  String? keyLabel = kOpenRouterKeyLabel,
}) => Uri.parse(kOpenRouterAuthUrl).replace(
  queryParameters: {
    'callback_url': callbackUrl,
    'code_challenge': codeChallenge,
    'code_challenge_method': PkcePair.method,
    'state': ?state,
    'key_label': ?keyLabel,
  },
);

/// Estrae il codice dalla callback. Se la callback porta `state` deve
/// coincidere con [expectedState] (se assente è tollerato: con PKCE un
/// codice estraneo fallisce comunque allo scambio). Lancia [AiException]
/// `authFailed` se manca il codice o `state` non corrisponde, `cancelled`
/// se OpenRouter riporta un rifiuto.
String codeFromCallback(Uri callback, {String? expectedState}) {
  final params = callback.queryParameters;
  final state = params['state'];
  if (expectedState != null && state != null && state != expectedState) {
    throw const AiException(AiErrorKind.authFailed, 'state non valido');
  }
  final code = params['code'];
  if (code == null || code.isEmpty) {
    final error = params['error'];
    throw AiException(
      error == 'access_denied' ? AiErrorKind.cancelled : AiErrorKind.authFailed,
      error ?? 'callback senza code',
    );
  }
  return code;
}

/// Apre la pagina di autorizzazione e restituisce l'URL di callback
/// (con schema [callbackUrlScheme]) che chiude il browser.
typedef WebAuthenticator = Future<String> Function({
  required String url,
  required String callbackUrlScheme,
});

/// Implementazione reale su `flutter_web_auth_2` (Custom Tabs /
/// ASWebAuthenticationSession). Annullamento → [AiErrorKind.cancelled].
Future<String> flutterWebAuthenticator({
  required String url,
  required String callbackUrlScheme,
}) async {
  try {
    return await FlutterWebAuth2.authenticate(
      url: url,
      callbackUrlScheme: callbackUrlScheme,
    );
  } on PlatformException catch (e) {
    throw AiException(
      e.code == 'CANCELED' ? AiErrorKind.cancelled : AiErrorKind.authFailed,
      e.message ?? e.code,
    );
  }
}

/// Server HTTP sul loopback che riceve la callback di OpenRouter.
///
/// Ascolta su `127.0.0.1` e, se possibile, `::1` sulla stessa porta
/// (`localhost` può risolversi in entrambi). Accetta solo `GET /callback`
/// con `state` corretto; risponde con un redirect a [redirectTo] **senza**
/// il codice.
class LoopbackCallbackServer {
  LoopbackCallbackServer._(this._servers, this.expectedState, this.redirectTo) {
    // L'errore della callback arriva di norma prima che `connect()` attenda
    // il codice (il browser è ancora aperto): senza un ascoltatore sarebbe
    // un errore asincrono non gestito. Chi legge [code] lo riceve comunque.
    _code.future.ignore();
  }

  static Future<LoopbackCallbackServer> start({
    required String expectedState,
    String redirectTo = kOAuthAppCallback,
  }) async {
    final v4 = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final servers = [v4];
    try {
      servers.add(await HttpServer.bind(InternetAddress.loopbackIPv6, v4.port));
    } on SocketException {
      // IPv6 non disponibile: basta IPv4.
    }
    final server = LoopbackCallbackServer._(servers, expectedState, redirectTo);
    for (final s in servers) {
      s.listen(server._handle);
    }
    return server;
  }

  final List<HttpServer> _servers;
  final String expectedState;
  final String redirectTo;
  final Completer<String> _code = Completer<String>();

  static const String path = '/callback';

  int get port => _servers.first.port;

  /// Valore di `callback_url` per OpenRouter.
  String get callbackUrl => 'http://localhost:$port$path';

  /// Il codice ricevuto (o l'errore della callback).
  Future<String> get code => _code.future;

  bool get hasResult => _code.isCompleted;

  Future<void> _handle(HttpRequest request) async {
    final response = request.response;
    if (request.method != 'GET' || request.uri.path != path) {
      response.statusCode = HttpStatus.notFound;
      await response.close();
      return;
    }
    // Una richiesta con state sbagliato non chiude il flusso: potrebbe
    // essere un'altra pagina che prova a indovinare la porta. `state`
    // assente è tollerato (OpenRouter non lo rimanda in caso di rifiuto, e
    // con PKCE un codice estraneo fallisce comunque allo scambio).
    final state = request.uri.queryParameters['state'];
    if (state != null && state != expectedState) {
      response.statusCode = HttpStatus.badRequest;
      await response.close();
      return;
    }
    var location = redirectTo;
    try {
      final code = codeFromCallback(request.uri);
      if (!_code.isCompleted) _code.complete(code);
    } on AiException catch (e) {
      if (!_code.isCompleted) _code.completeError(e);
      location = '$redirectTo?error=${Uri.encodeQueryComponent(e.kind.name)}';
    }
    response
      ..statusCode = HttpStatus.found
      ..headers.set(HttpHeaders.locationHeader, location)
      ..headers.set(HttpHeaders.cacheControlHeader, 'no-store');
    await response.close();
  }

  Future<void> close() async {
    for (final s in _servers) {
      await s.close(force: true);
    }
  }
}
