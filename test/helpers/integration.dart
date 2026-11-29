import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show SizedBox;
import 'package:mtg_scanner/core/contracts/contracts.dart';
import 'package:mtg_scanner/core/db/app_database.dart';
import 'package:mtg_scanner/core/di/providers.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/core/fakes/fakes.dart';
import 'package:mtg_scanner/features/ai/data/openrouter_client.dart';
import 'package:mtg_scanner/features/catalog/data/scryfall/rate_limiter.dart';
import 'package:mtg_scanner/features/catalog/data/scryfall/scryfall_client.dart';
import 'package:mtg_scanner/features/marketplace/application/listing_publisher.dart';
import 'package:mtg_scanner/features/marketplace/data/cardtrader_api.dart';
import 'package:mtg_scanner/features/marketplace/data/cardtrader_client_impl.dart';
import 'package:mtg_scanner/features/marketplace/data/marketplace_dao.dart';
import 'package:mtg_scanner/features/pricing/data/cardmarket_price_guide_client.dart';

import 'test_app.dart';

/// Risposta di [RoutedHttpAdapter]: corpo JSON (già decodificato) e stato.
class HttpReply {
  const HttpReply(this.body, {this.status = 200});

  final Object? body;
  final int status;
}

/// `HttpClientAdapter` per i test d'integrazione: risponde alle route
/// registrate (metodo + **suffisso** del percorso, query ignorata), registra
/// ogni richiesta e simula l'assenza di rete per tutto il resto. Nessuna
/// richiesta esce dal processo.
class RoutedHttpAdapter implements HttpClientAdapter {
  RoutedHttpAdapter(this.name);

  final String name;
  final List<RequestOptions> requests = [];
  final Map<String, HttpReply Function(RequestOptions)> _routes = {};

  void on(
    String method,
    String pathSuffix,
    HttpReply Function(RequestOptions) reply,
  ) => _routes['$method $pathSuffix'] = reply;

  List<RequestOptions> to(String pathSuffix) => [
    for (final r in requests)
      if (r.uri.path.endsWith(pathSuffix)) r,
  ];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    for (final MapEntry(:key, :value) in _routes.entries) {
      final space = key.indexOf(' ');
      if (key.substring(0, space) == options.method &&
          options.uri.path.endsWith(key.substring(space + 1))) {
        final reply = value(options);
        return ResponseBody.fromString(
          jsonEncode(reply.body),
          reply.status,
          headers: {
            Headers.contentTypeHeader: ['application/json; charset=utf-8'],
          },
        );
      }
    }
    throw DioException.connectionError(
      requestOptions: options,
      reason: 'nessuna rete nei test d\'integrazione ($name)',
    );
  }

  @override
  void close({bool force = false}) {}
}

/// Condivisione finta dei file esportati (CSV Cardmarket).
class RecordingSharer implements FileSharer {
  final List<ExportFile> shared = [];

  @override
  Future<void> share(ExportFile file, {String? subject}) async =>
      shared.add(file);
}

Future<void> _noSleep(Duration _) async {}

/// Ambiente dei test d'integrazione (WP-H): grafo dei provider **reale**
/// (`fakeServices: false`) su un database Drift in memoria, con i soli
/// client HTTP sostituiti (Scryfall, price guide Cardmarket, CardTrader,
/// OpenRouter, import da link) da [RoutedHttpAdapter] e `SecureStore`
/// finto (il Keystore non esiste nei test). Le attese di rate limiter e
/// retry sono istantanee.
class IntegrationEnv {
  IntegrationEnv({String? cardTraderToken})
    : secure = FakeSecureStore({SecureKeys.cardTraderToken: ?cardTraderToken});

  final AppDatabase db = createTestDatabase();
  final FakeSecureStore secure;
  final RoutedHttpAdapter scryfall = RoutedHttpAdapter('Scryfall');
  final RoutedHttpAdapter priceGuide = RoutedHttpAdapter('price guide');
  final RoutedHttpAdapter cardTrader = RoutedHttpAdapter('CardTrader');
  final RoutedHttpAdapter openRouter = RoutedHttpAdapter('OpenRouter');
  final RoutedHttpAdapter links = RoutedHttpAdapter('import da link');
  final RecordingSharer sharer = RecordingSharer();

  /// Tutte le richieste HTTP fatte dall'app durante il test.
  List<RequestOptions> get allRequests => [
    ...scryfall.requests,
    ...priceGuide.requests,
    ...cardTrader.requests,
    ...openRouter.requests,
    ...links.requests,
  ];

  /// Dio sull'adapter finto. `SyncTransformer`: il transformer di default
  /// decodifica le risposte > 50 KB in un isolate (`compute`), che nella
  /// zona FakeAsync dei widget test non completerebbe mai.
  Dio _dio(RoutedHttpAdapter adapter) => Dio()
    ..httpClientAdapter = adapter
    ..transformer = SyncTransformer();

  List<Override> overrides() => [
    appDatabaseProvider.overrideWith((ref) {
      ref.onDispose(db.close);
      return db;
    }),
    secureStoreProvider.overrideWithValue(secure),
    scryfallClientProvider.overrideWith(
      (ref) => ScryfallClient(
        dio: _dio(scryfall),
        rateLimiter: ScryfallRateLimiter(sleep: _noSleep),
        sleep: _noSleep,
        maxRetries: 0,
        maxRateLimitRetries: 0,
      ),
    ),
    cardmarketPriceGuideClientProvider.overrideWith(
      (ref) => CardmarketPriceGuideClient(_dio(priceGuide)),
    ),
    cardTraderClientProvider.overrideWith((ref) {
      final clock = ref.watch(clockProvider);
      return CardTraderApiClient(
        secureStore: secure,
        dao: MarketplaceDao(ref.watch(appDatabaseProvider)),
        api: CardTraderApi(
          token: () => secure.read(SecureKeys.cardTraderToken),
          dio: _dio(cardTrader),
          clock: clock,
          sleep: _noSleep,
          maxRetries: 0,
        ),
        clock: clock,
        sleep: _noSleep,
      );
    }),
    openRouterClientProvider.overrideWith(
      (ref) => OpenRouterClient(dio: _dio(openRouter)),
    ),
    deckHttpClientProvider.overrideWith((ref) => _dio(links)),
    fileSharerProvider.overrideWithValue(sharer),
  ];

  /// Container sul grafo reale (unit test d'integrazione, niente UI).
  ProviderContainer container({List<Override> extra = const []}) =>
      createTestContainer(
        fakeServices: false,
        overrides: [...overrides(), ...extra],
      );

  /// App completa sul grafo reale.
  Future<void> pumpApp(
    WidgetTester tester, {
    String? initialLocation,
    List<Override> extra = const [],
  }) async {
    usePhoneSurface(tester);
    await pumpTestApp(
      tester,
      fakeServices: false,
      initialLocation: initialLocation,
      overrides: [...overrides(), ...extra],
    );
  }

  /// Smonta l'app (il container chiude il database). Gli stream Drift
  /// lasciano un timer a durata zero alla chiusura: va smontato l'albero
  /// prima della fine del `testWidgets` (vedi docs/requests/F.md §4).
  Future<void> dispose(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 1));
    }
  }
}

/// Bozza d'inventario minima per preparare i dati dei test.
InventoryItemDraft draftOf(
  CardPrint p, {
  ItemStatus status = ItemStatus.toSell,
  int quantity = 1,
  Condition condition = Condition.nearMint,
}) => InventoryItemDraft(
  cardPrint: p,
  language: p.lang,
  status: status,
  quantity: quantity,
  condition: condition,
);
