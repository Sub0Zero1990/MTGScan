import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:mtg_scanner/features/catalog/data/scryfall/rate_limiter.dart';
import 'package:mtg_scanner/features/catalog/data/scryfall/scryfall_client.dart';

/// Fixture JSON registrata da api.scryfall.com (provenienza in docs/scryfall.md).
Map<String, Object?> fixture(String name) => (jsonDecode(
  File('test/features/catalog/fixtures/$name').readAsStringSync(),
) as Map).cast<String, Object?>();

/// Oggetto `list` costruito a partire da oggetti `card` registrati.
Map<String, Object?> listOf(
  List<Map<String, Object?>> cards, {
  List<Map<String, Object?>> notFound = const [],
}) => {'object': 'list', 'not_found': notFound, 'data': cards};

/// Orologio monotono finto: `sleep` fa avanzare il tempo all'istante.
class FakeTime {
  Duration elapsed = Duration.zero;
  final List<Duration> sleeps = [];

  Duration now() => elapsed;

  Future<void> sleep(Duration d) async {
    sleeps.add(d);
    if (d > Duration.zero) elapsed += d;
  }
}

/// Risposta finta di [FakeScryfall].
class FakeReply {
  const FakeReply(this.status, this.body, {this.headers = const {}});

  /// Errore di rete (nessuna risposta).
  const FakeReply.offline() : status = 0, body = null, headers = const {};

  final int status;
  final Object? body;
  final Map<String, String> headers;

  bool get isOffline => status == 0;
}

/// Richiesta ricevuta da [FakeScryfall] (con il tempo finto d'arrivo).
class RecordedRequest {
  RecordedRequest(this.options, this.at);

  final RequestOptions options;
  final Duration at;

  String get method => options.method;
  String get path => options.uri.path;
  Map<String, String> get query => options.uri.queryParameters;
  Object? get body => options.data;
  Map<String, dynamic> get headers => options.headers;
}

typedef _Route = ({
  String method,
  String path,
  Map<String, String>? query,
  Object? body,
  List<FakeReply> replies,
});

/// `HttpClientAdapter` per dio che risponde con fixture registrate e
/// registra tutte le richieste. Nessuna rete.
///
/// Ogni route ha una coda di risposte: l'ultima si ripete.
class FakeScryfall implements HttpClientAdapter {
  FakeScryfall({this.time});

  final FakeTime? time;
  final List<RecordedRequest> requests = [];
  final List<String> unmatched = [];
  final List<_Route> _routes = [];
  bool offline = false;

  void on(
    String method,
    String path,
    List<FakeReply> replies, {
    Map<String, String>? query,
    Object? body,
  }) => _routes.insert(0, (
    method: method,
    path: path,
    query: query,
    body: body,
    replies: [...replies],
  ));

  void get(String path, String fixtureName, {Map<String, String>? query}) {
    final json = fixture(fixtureName);
    final status = json['object'] == 'error'
        ? (json['status']! as num).toInt()
        : 200;
    on('GET', path, [FakeReply(status, json)], query: query);
  }

  void post(String path, Object? reply, {Object? body, int status = 200}) =>
      on('POST', path, [FakeReply(status, reply)], body: body);

  /// Richieste verso [path] (eventualmente filtrate per metodo).
  List<RecordedRequest> to(String path, {String? method}) => [
    for (final r in requests)
      if (r.path == path && (method == null || r.method == method)) r,
  ];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(RecordedRequest(options, time?.now() ?? Duration.zero));
    if (offline) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'offline (test)',
      );
    }
    final uri = options.uri;
    for (final route in _routes) {
      if (route.method != options.method || route.path != uri.path) continue;
      if (route.query != null &&
          !_mapEquals(route.query!, uri.queryParameters)) {
        continue;
      }
      if (route.body != null &&
          jsonEncode(route.body) != jsonEncode(options.data)) {
        continue;
      }
      final reply = route.replies.length > 1
          ? route.replies.removeAt(0)
          : route.replies.first;
      if (reply.isOffline) {
        throw DioException.connectionError(
          requestOptions: options,
          reason: 'offline (test)',
        );
      }
      return ResponseBody.fromString(
        jsonEncode(reply.body),
        reply.status,
        headers: {
          Headers.contentTypeHeader: ['application/json; charset=utf-8'],
          for (final h in reply.headers.entries) h.key: [h.value],
        },
      );
    }
    unmatched.add(
      '${options.method} $uri ${options.data == null ? '' : jsonEncode(options.data)}',
    );
    return ResponseBody.fromString(
      jsonEncode({
        'object': 'error',
        'code': 'no_route',
        'status': 418,
        'details': 'Nessuna fixture per ${options.method} $uri',
      }),
      418,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}

  static bool _mapEquals(Map<String, String> a, Map<String, String> b) =>
      a.length == b.length && a.entries.every((e) => b[e.key] == e.value);
}

/// Client Scryfall collegato a [server] con tempo finto.
ScryfallClient fakeClient(FakeScryfall server, FakeTime time, {int? retries}) {
  final dio = Dio()..httpClientAdapter = server;
  return ScryfallClient(
    dio: dio,
    rateLimiter: ScryfallRateLimiter(now: time.now, sleep: time.sleep),
    sleep: time.sleep,
    maxRetries: retries ?? 3,
  );
}

/// Query di `cards/search` usata da `printsOfName`.
Map<String, String> printsQuery(String name, {String? lang}) => {
  'q': '!"$name" game:paper${lang == null ? '' : ' lang:$lang'}',
  'unique': 'prints',
  'order': 'released',
  'dir': 'desc',
};
