import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:mtg_scanner/core/contracts/contracts.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/features/marketplace/data/cardtrader_api.dart';

import 'cardtrader_test_utils.dart';

void main() {
  late CardTraderHarness h;

  setUp(() => h = CardTraderHarness());
  tearDown(() => h.close());

  group('connessione', () {
    test('connect verifica il token con /info e lo salva', () async {
      final fresh = CardTraderHarness(token: null);
      addTearDown(fresh.close);
      fresh.adapter.onGet(
        '/info',
        (s) => s.reply(200, ctFixture('info')),
        headers: {'Authorization': 'Bearer nuovo-token'},
      );
      expect(await fresh.client.isConnected(), isFalse);

      final account = await fresh.client.connect('  nuovo-token  ');

      expect(account.id, 98765);
      expect(account.username, 'MTG Scanner');
      expect(
        await fresh.secure.read(SecureKeys.cardTraderToken),
        'nuovo-token',
      );
      expect(await fresh.client.isConnected(), isTrue);
    });

    test('token non valido (401 reale): errore e nessun salvataggio', () async {
      final fresh = CardTraderHarness(token: null);
      addTearDown(fresh.close);
      fresh.adapter.onGet(
        '/info',
        (s) => s.reply(401, ctFixture('error_unauthorized')),
      );
      await expectLater(
        fresh.client.connect('sbagliato'),
        throwsA(
          isA<CardTraderException>()
              .having((e) => e.kind, 'kind', CardTraderErrorKind.unauthorized)
              .having(
                (e) => e.message,
                'message',
                'You are not authorized to access this page',
              ),
        ),
      );
      expect(await fresh.secure.read(SecureKeys.cardTraderToken), isNull);
    });

    test('token vuoto: nessuna chiamata', () async {
      await expectLater(
        h.client.connect('   '),
        throwsA(isA<CardTraderException>()),
      );
      expect(h.requests, isEmpty);
    });

    test('info usa il token salvato; disconnect lo cancella', () async {
      h.adapter.onGet(
        '/info',
        (s) => s.reply(200, ctFixture('info')),
        headers: h.auth,
      );
      expect((await h.client.info()).username, 'MTG Scanner');
      await h.client.disconnect();
      expect(await h.client.isConnected(), isFalse);
      await expectLater(
        h.client.info(),
        throwsA(
          isA<CardTraderException>().having(
            (e) => e.kind,
            'kind',
            CardTraderErrorKind.unauthorized,
          ),
        ),
      );
    });

    test('errore di rete → network', () async {
      h.adapter.onGet(
        '/info',
        (s) => s.throws(
          0,
          DioException.connectionError(
            requestOptions: RequestOptions(path: '/info'),
            reason: 'offline',
          ),
        ),
      );
      await expectLater(
        h.client.info(),
        throwsA(
          isA<CardTraderException>().having(
            (e) => e.kind,
            'kind',
            CardTraderErrorKind.network,
          ),
        ),
      );
    });
  });

  group('blueprint', () {
    test(
      'per scryfall_id via codice set; la cache evita nuove chiamate',
      () async {
        h.mockCatalog();
        final bp = await h.client.resolveBlueprint(ctRhystic);
        expect(bp?.id, 260001);
        expect(
          bp?.details?.possibleValues('condition'),
          isNot(contains('Mint')),
        );
        // Tutti i blueprint con scryfall_id dell'espansione sono in cache.
        final rows = await h.db.select(h.db.cardTraderBlueprints).get();
        expect(
          rows.map((r) => r.blueprintId),
          unorderedEquals([260001, 260002]),
        );
        expect(rows.first.expansionId, 4102);

        final calls = h.requests.length;
        expect((await h.client.resolveBlueprint(ctTithe))?.id, 260002);
        expect(h.requests.length, calls);
      },
    );

    test(
      'stampa non inglese: numero da collezione + nome, poi in cache',
      () async {
        h.mockCatalog();
        final bp = await h.client.resolveBlueprint(ctBoltIt);
        expect(bp?.id, 210187);
        final row = await h.dao.blueprintFor(ctBoltIt.scryfallId);
        expect(row?.blueprintId, 210187);
      },
    );

    test('set sconosciuto → null', () async {
      h.mockCatalog();
      expect(await h.client.resolveBlueprint(ctUnknownSet), isNull);
    });

    test('espansioni di altri giochi ignorate', () async {
      h.mockCatalog();
      final expansions = await h.api.expansions();
      expect(expansions.map((e) => e.id), isNot(contains(9001)));
    });
  });

  group('marketQuote', () {
    test(
      'NM/Mint, stessa lingua e foil, niente firmate/gradate/altre valute',
      () async {
        h.mockCatalog();
        h.adapter.onGet(
          '/marketplace/products',
          (s) => s.reply(200, ctFixture('marketplace_products')),
          queryParameters: {
            'blueprint_id': 260001,
            'foil': false,
            'language': 'en',
          },
        );
        final quote = await h.client.marketQuote(ctRhystic);
        expect(quote, isNotNull);
        expect(quote!.source, PriceSource.cardtrader);
        expect(quote.scryfallId, ctRhystic.scryfallId);
        expect(quote.foil, isFalse);
        // Valide: 36,00 + 38,00 + 40,01 (Mint). Media half-up: 38,00.
        expect(quote.low, const Money(3600));
        expect(quote.trend, const Money(3800));
        expect(quote.fetchedAt, h.now);
      },
    );

    test('foil: solo le offerte foil', () async {
      h.mockCatalog();
      h.adapter.onGet(
        '/marketplace/products',
        (s) => s.reply(200, ctFixture('marketplace_products')),
        queryParameters: {'blueprint_id': 260001, 'foil': true},
      );
      final quote = await h.client.marketQuote(ctRhystic, foil: true);
      expect(quote?.low, const Money(5200));
      expect(quote?.trend, const Money(5200));
    });

    test('senza token o con errori → null', () async {
      final offline = CardTraderHarness(token: null);
      addTearDown(offline.close);
      expect(await offline.client.marketQuote(ctRhystic), isNull);
      expect(offline.requests, isEmpty);

      h.adapter.onGet('/expansions', (s) => s.reply(500, {'error': 'boom'}));
      expect(await h.client.marketQuote(ctRhystic), isNull);
    });
  });

  group('anteprima (dry-run)', () {
    // Nessun product già online.
    setUp(
      () =>
          h.adapter.onGet('/products/export', (s) => s.reply(200, <Object>[])),
    );

    test('payload esatto di bulk_create, nessuna scrittura', () async {
      h.mockCatalog();
      final preview = await h.client.previewListings([
        ctRequest(ctRhystic, itemId: 1),
        ctRequest(
          ctBoltIt,
          itemId: 4,
          quantity: 2,
          price: const Money(120),
          condition: Condition.excellent,
        ),
      ]);
      expect(preview.marketplace, Marketplace.cardtrader);
      expect(preview.warnings, isEmpty);
      expect(jsonDecode(preview.payload), {
        'products': [
          {
            'blueprint_id': 260001,
            'price': 38.5,
            'quantity': 1,
            'error_mode': 'strict',
            'user_data_field': 'mtgscanner:item:1',
            'properties': {
              'condition': 'Near Mint',
              'mtg_language': 'en',
              'mtg_foil': false,
            },
          },
          {
            'blueprint_id': 210187,
            'price': 1.2,
            'quantity': 2,
            'error_mode': 'strict',
            'user_data_field': 'mtgscanner:item:4',
            'properties': {
              'condition': 'Slightly Played',
              'mtg_language': 'it',
              'mtg_foil': false,
            },
          },
        ],
      });
      expect(h.requests.every((r) => r.method == 'GET'), isTrue);
    });

    test('vincoli del blueprint: condizione declassata, lingua/foil esclusi', () async {
      h.mockCatalog();
      final preview = await h.client.previewListings([
        // Rhystic non ammette Mint → Near Mint (mai una condizione migliore).
        ctRequest(ctRhystic, itemId: 1, condition: Condition.mint),
        // Rhystic non ammette Heavily Played → Poor.
        ctRequest(ctRhystic, itemId: 2, condition: Condition.played),
        // Tithe: solo inglese.
        ctRequest(ctTithe, itemId: 3, language: CardLanguage.it),
        // Tithe: niente foil.
        ctRequest(ctTithe, itemId: 5, foil: true),
        ctRequest(ctUnknownSet, itemId: 6),
      ]);
      final products = (jsonDecode(preview.payload) as Map)['products'] as List;
      expect(products, hasLength(2));
      expect(
        [
          for (final p in products)
            ((p as Map)['properties'] as Map)['condition'],
        ],
        ['Near Mint', 'Poor'],
      );
      expect(preview.warnings, [
        'Rhystic Study: condizione Mint non disponibile, verrà pubblicata come '
            'Near Mint',
        'Rhystic Study: condizione Heavily Played non disponibile, verrà '
            'pubblicata come Poor',
        'Smothering Tithe: lingua IT non disponibile su CardTrader',
        'Smothering Tithe: versione foil non disponibile su CardTrader',
        'Mystery Card: carta non trovata su CardTrader',
      ]);
    });

    test('non collegato: avviso e blueprint da risolvere', () async {
      final offline = CardTraderHarness(token: null);
      addTearDown(offline.close);
      final preview = await offline.client.previewListings([
        ctRequest(ctRhystic, itemId: 1),
      ]);
      expect(offline.requests, isEmpty);
      expect(preview.warnings.single, contains('non è collegato'));
      final p =
          ((jsonDecode(preview.payload) as Map)['products'] as List).single
              as Map;
      expect(p['blueprint_id'], isNull);
      expect(p['price'], 38.5);
    });
  });

  group('pubblicazione', () {
    var created = false;
    setUp(() {
      created = false;
      // Prima del bulk_create nessun product dell'app è online.
      h.adapter.onGet(
        '/products/export',
        (s) => s.replyCallback(
          200,
          (_) => created ? ctFixture('products_export') : <Object>[],
        ),
      );
    });

    void mockJob(List<String> states) {
      var call = 0;
      h.adapter
        ..onPost(
          '/products/bulk_create',
          (s) => s.replyCallback(200, (_) {
            created = true;
            return ctFixture('bulk_create');
          }),
          data: Matchers.any,
        )
        ..onGet(
          '/jobs/6f1d2a9e-1c3b-4d5e-9f00-0a1b2c3d4e5f',
          (s) => s.replyCallback(200, (_) {
            final state = states[call.clamp(0, states.length - 1)];
            call++;
            return {
              'uuid': '6f1d2a9e-1c3b-4d5e-9f00-0a1b2c3d4e5f',
              'state': state,
            };
          }),
        );
    }

    test('bulk_create → job → export: id dei product per richiesta', () async {
      h.mockCatalog();
      mockJob(['pending', 'running', 'completed']);
      final results = await h.client.publishListings([
        ctRequest(ctRhystic, itemId: 1),
        ctRequest(ctBoltIt, itemId: 4, quantity: 2, price: const Money(120)),
        ctRequest(ctUnknownSet, itemId: 9),
      ]);

      expect(results.map((r) => r.success), [true, true, false]);
      // Tra due product con lo stesso tag vince quello con prezzo uguale.
      expect(results[0].externalId, '555001');
      expect(results[1].externalId, '555002');
      expect(results[2].errorMessage, contains('non trovata su CardTrader'));

      final post = h.requests.singleWhere((r) => r.method == 'POST');
      final body = post.data as Map<String, Object?>;
      expect(body['products']! as List, hasLength(2));
      expect(post.headers['Authorization'], 'Bearer $kTestToken');
      // Polling del job con attesa tra un tentativo e l'altro.
      expect(h.paths.where((p) => p.startsWith('/jobs/')), hasLength(3));
      expect(h.sleeps, contains(const Duration(seconds: 2)));
    });

    test('job unprocessable → tutte fallite con il messaggio', () async {
      h.mockCatalog();
      mockJob(['unprocessable']);
      final results = await h.client.publishListings([
        ctRequest(ctRhystic, itemId: 1),
      ]);
      expect(results.single.success, isFalse);
      expect(
        results.single.errorMessage,
        startsWith('Pubblicazione non riuscita'),
      );
      // Solo la lettura di controllo prima della creazione.
      expect(h.paths.where((p) => p == '/products/export'), hasLength(1));
    });

    test('job che non finisce → esito incerto (da verificare)', () async {
      h.mockCatalog();
      mockJob(['running']);
      final results = await h.client.publishListings([
        ctRequest(ctRhystic, itemId: 1),
      ]);
      expect(results.single.success, isFalse);
      expect(results.single.errorMessage, contains('ancora elaborando'));
      expect(results.single.externalId, startsWith('pending:'));
      expect(h.paths.where((p) => p.startsWith('/jobs/')), hasLength(5));
    });

    test(
      'product non ritrovato dopo il job → errore per quella carta',
      () async {
        h.mockCatalog();
        mockJob(['completed']);
        h.adapter.onGet('/products/export', (s) => s.reply(200, <Object>[]));
        final results = await h.client.publishListings([
          ctRequest(ctRhystic, itemId: 1),
        ]);
        expect(results.single.success, isFalse);
        expect(results.single.errorMessage, contains('non trovato'));
      },
    );
  });

  group('ordini', () {
    test('solo vendite dopo since, annullati esclusi, righe mappate', () async {
      h.adapter.onGet(
        '/orders',
        (s) => s.reply(200, ctFixture('orders')),
        queryParameters: {
          'order_as': 'seller',
          'from': '2026-11-27',
          'page': 1,
          'limit': 100,
        },
      );
      final orders = await h.client.ordersSince(DateTime.utc(2026, 11, 27, 18));
      expect(orders.map((o) => o.externalId), ['733001', '733003']);
      final first = orders.first;
      expect(first.marketplace, Marketplace.cardtrader);
      expect(first.createdAt, DateTime.utc(2026, 11, 28, 10));
      expect(first.lines, hasLength(2));
      expect(
        first.lines.first,
        const OrderLine(
          cardName: 'Rhystic Study',
          scryfallId: '0b7c1a3e-0000-4000-8000-00000000a001',
          blueprintId: 260001,
          externalProductId: '555001',
          unitPrice: Money(3850),
        ),
      );
      // hub_pending senza paid_at: data di creazione.
      expect(orders.last.createdAt, DateTime.utc(2026, 11, 28, 12, 30));
      expect(h.paths.where((p) => p == '/orders'), hasLength(1));
    });

    test('paginazione: continua finché la pagina è piena', () async {
      final full = [
        for (var i = 0; i < 100; i++)
          {
            'id': 800000 + i,
            'order_as': 'seller',
            'state': 'paid',
            'paid_at': '2026-11-28T10:00:00.000Z',
            'order_items': <Object>[],
          },
      ];
      h.adapter
        ..onGet(
          '/orders',
          (s) => s.reply(200, full),
          queryParameters: {'page': 1},
        )
        ..onGet(
          '/orders',
          (s) => s.reply(200, ctFixture('orders')),
          queryParameters: {'page': 2},
        );
      final orders = await h.client.ordersSince(DateTime.utc(2026, 11, 27));
      expect(orders, hasLength(102));
      expect(h.paths.where((p) => p == '/orders'), hasLength(2));
    });

    test('senza token: lista vuota, nessuna chiamata', () async {
      final offline = CardTraderHarness(token: null);
      addTearDown(offline.close);
      expect(await offline.client.ordersSince(DateTime.utc(2026)), isEmpty);
      expect(offline.requests, isEmpty);
    });
  });

  group('limiti di frequenza', () {
    test('429 → attesa (Retry-After) e nuovo tentativo', () async {
      var calls = 0;
      h.adapter.onGet(
        '/info',
        (s) => s.replyCallback(200, (_) {
          calls++;
          if (calls == 1) {
            throw DioException(
              requestOptions: RequestOptions(path: '/info'),
              response: Response(
                requestOptions: RequestOptions(path: '/info'),
                statusCode: 429,
                headers: Headers.fromMap({
                  'retry-after': ['3'],
                }),
                data: {
                  'error': 'Too many requests: max 200 requests per 10 seconds',
                },
              ),
              type: DioExceptionType.badResponse,
            );
          }
          return ctFixture('info');
        }),
      );
      expect((await h.client.info()).id, 98765);
      expect(h.sleeps, [const Duration(seconds: 3)]);
    });

    test('429 persistente → rateLimited dopo i tentativi', () async {
      h.adapter.onGet(
        '/info',
        (s) => s.reply(429, {'error': 'Too many requests'}),
      );
      await expectLater(
        h.client.info(),
        throwsA(
          isA<CardTraderException>().having(
            (e) => e.kind,
            'kind',
            CardTraderErrorKind.rateLimited,
          ),
        ),
      );
      expect(h.sleeps, [
        const Duration(seconds: 1),
        const Duration(seconds: 2),
        const Duration(seconds: 4),
      ]);
    });

    test('finestra scorrevole: l\'11ª richiesta al secondo attende', () async {
      var now = DateTime.utc(2026);
      final waits = <Duration>[];
      final limiter = SlidingWindowLimiter(
        maxRequests: 10,
        window: const Duration(seconds: 1),
        clock: () => now,
        sleep: (d) async {
          waits.add(d);
          now = now.add(d);
        },
      );
      for (var i = 0; i < 10; i++) {
        await limiter.acquire();
      }
      expect(waits, isEmpty);
      now = now.add(const Duration(milliseconds: 400));
      await limiter.acquire();
      expect(waits, [const Duration(milliseconds: 600)]);
    });
  });
}
