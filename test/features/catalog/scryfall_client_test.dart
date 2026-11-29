import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_scanner/features/catalog/data/scryfall/rate_limiter.dart';
import 'package:mtg_scanner/features/catalog/data/scryfall/scryfall_client.dart';

import 'support/scryfall_fakes.dart';

void main() {
  late FakeTime time;
  late FakeScryfall server;
  late ScryfallClient client;

  setUp(() {
    time = FakeTime();
    server = FakeScryfall(time: time);
    client = fakeClient(server, time);
  });

  tearDown(() => expect(server.unmatched, isEmpty));

  group('header e richieste', () {
    test('GET con User-Agent, Accept e base URL di Scryfall', () async {
      server.get('/cards/wot/25/it', 'card_wot_25_it.json');

      final json = await client.cardBySetAndNumber('WOT', '25', lang: 'it');

      expect(json['printed_name'], 'Studio Ristico');
      final r = server.requests.single;
      expect(r.options.uri.host, 'api.scryfall.com');
      expect(r.options.uri.scheme, 'https');
      expect(r.headers['User-Agent'], 'MTGScanner/0.1');
      expect(r.headers['Accept'], 'application/json');
    });

    test('POST cards/collection con JSON e gli stessi header', () async {
      server.post('/cards/collection', fixture('collection.json'));

      final page = await client.collection([
        {'name': 'Rhystic Study'},
      ]);

      final r = server.requests.single;
      expect(r.method, 'POST');
      expect(r.headers['User-Agent'], 'MTGScanner/0.1');
      expect(r.headers['Accept'], 'application/json');
      expect(r.options.contentType, startsWith('application/json'));
      expect(r.body, {
        'identifiers': [
          {'name': 'Rhystic Study'},
        ],
      });
      expect(page.data, hasLength(4));
      expect(page.notFound.map((m) => m['name']), contains('Fire // Ice'));
    });

    test(
      'collector number con caratteri speciali codificato nel path',
      () async {
        server.get('/cards/sld/1638%E2%98%85', 'card_wot_25.json');
        await client.cardBySetAndNumber('sld', '1638★');
        expect(
          server.requests.single.options.uri.toString(),
          contains('1638%E2%98%85'),
        );
      },
    );

    test('cards/collection a blocchi da 75 identificatori', () async {
      server.post('/cards/collection', listOf([fixture('card_wot_25.json')]));

      final ids = [
        for (var i = 0; i < 80; i++) {'id': 'id-$i'},
      ];
      final page = await client.collection(ids);

      final posts = server.to('/cards/collection');
      expect(posts, hasLength(2));
      expect((posts[0].body! as Map)['identifiers'], hasLength(75));
      expect((posts[1].body! as Map)['identifiers'], hasLength(5));
      expect(page.data, hasLength(2));
    });

    test('search segue next_page finché has_more', () async {
      final page1 = fixture('search_llanowar_page1_trimmed.json');
      server.get(
        '/cards/search',
        'search_llanowar_page1_trimmed.json',
        query: {
          'q': '!"Llanowar Elves"',
          'unique': 'prints',
          'order': 'released',
          'dir': 'desc',
          'include_multilingual': 'true',
        },
      );
      server.get(
        '/cards/search',
        'search_llanowar_page2_trimmed.json',
        query: Uri.parse(page1['next_page']! as String).queryParameters,
      );

      final all = await client.searchAll(
        '!"Llanowar Elves"',
        includeMultilingual: true,
      );

      expect(page1['has_more'], isTrue);
      expect(server.to('/cards/search'), hasLength(2));
      expect(server.requests.last.query['page'], '2');
      expect(all, hasLength(5));
      expect(all.every((c) => c['name'] == 'Llanowar Elves'), isTrue);
    });

    test('search senza risultati (404) → lista vuota', () async {
      server.get('/cards/search', 'error_search_no_match.json');
      expect(await client.searchAll('!"Nonexistent Cardname Zzz"'), isEmpty);
    });

    test('catalog/card-names → lista di nomi', () async {
      server.get('/catalog/card-names', 'card_names_trimmed.json');
      final names = await client.cardNames();
      expect(names, contains('Rhystic Study'));
      expect(names.length, fixture('card_names_trimmed.json')['total_values']);
    });
  });

  group('oggetti errore di Scryfall', () {
    test('404 not_found → ScryfallException, nessun retry', () async {
      server.get('/cards/fca/31/it', 'error_not_found.json');

      final error = await client
          .cardBySetAndNumber('fca', '31', lang: 'it')
          .then<ScryfallException?>((_) => null)
          .catchError((Object e) => e as ScryfallException);

      expect(error!.status, 404);
      expect(error.code, 'not_found');
      expect(error.isNotFound, isTrue);
      expect(error.details, contains('No card found'));
      expect(server.requests, hasLength(1));
    });

    test('nome ambiguo: type = ambiguous', () async {
      server.get(
        '/cards/named',
        'error_ambiguous.json',
        query: {'fuzzy': 'bolt'},
      );
      await expectLater(
        client.namedFuzzy('bolt'),
        throwsA(
          isA<ScryfallException>()
              .having((e) => e.isAmbiguous, 'isAmbiguous', isTrue)
              .having((e) => e.isNotFound, 'isNotFound', isTrue),
        ),
      );
    });

    test('400 bad_request non viene ritentato', () async {
      server.post(
        '/cards/collection',
        fixture('error_collection_too_many.json'),
        status: 400,
      );
      await expectLater(
        client.collection([
          {'name': 'x'},
        ]),
        throwsA(
          isA<ScryfallException>()
              .having((e) => e.code, 'code', 'bad_request')
              .having((e) => e.isTransient, 'isTransient', isFalse),
        ),
      );
      expect(server.requests, hasLength(1));
    });
  });

  group('retry con backoff', () {
    const serverError = FakeReply(503, {
      'object': 'error',
      'code': 'service_unavailable',
      'status': 503,
      'details': 'Try again',
    });

    test('5xx: ritenta con backoff esponenziale e poi riesce', () async {
      server.on('GET', '/cards/wot/25', [
        serverError,
        serverError,
        FakeReply(200, fixture('card_wot_25.json')),
      ]);

      final json = await client.cardBySetAndNumber('wot', '25');

      expect(json['name'], 'Rhystic Study');
      expect(server.requests, hasLength(3));
      expect(time.sleeps.where((d) => d >= const Duration(milliseconds: 500)), [
        const Duration(milliseconds: 500),
        const Duration(seconds: 1),
      ]);
    });

    test('5xx persistente: dopo maxRetries lancia l\'errore', () async {
      server.on('GET', '/cards/wot/25', [serverError]);
      await expectLater(
        client.cardBySetAndNumber('wot', '25'),
        throwsA(
          isA<ScryfallException>().having((e) => e.status, 'status', 503),
        ),
      );
      expect(server.requests, hasLength(4));
    });

    test('errore di rete: ritenta, poi ScryfallException.isNetwork', () async {
      server.on('GET', '/cards/wot/25', [
        const FakeReply.offline(),
        FakeReply(200, fixture('card_wot_25.json')),
      ]);
      expect((await client.cardBySetAndNumber('wot', '25'))['set'], 'wot');

      server.offline = true;
      await expectLater(
        client.cardBySetAndNumber('wot', '25'),
        throwsA(
          isA<ScryfallException>().having((e) => e.isNetwork, 'net', isTrue),
        ),
      );
    });

    test(
      '429: pausa globale di Retry-After secondi, poi un nuovo tentativo',
      () async {
        server.on('GET', '/cards/wot/25', [
          const FakeReply(
            429,
            {
              'object': 'error',
              'code': 'too_many_requests',
              'status': 429,
              'details': 'Slow down',
            },
            headers: {'retry-after': '2'},
          ),
          FakeReply(200, fixture('card_wot_25.json')),
        ]);

        await client.cardBySetAndNumber('wot', '25');

        final [first, second] = server.requests;
        expect(
          second.at - first.at,
          greaterThanOrEqualTo(const Duration(seconds: 2)),
        );
      },
    );

    test(
      '429 senza Retry-After: pausa di 30 s; un secondo 429 lancia',
      () async {
        const tooMany = FakeReply(429, {
          'object': 'error',
          'code': 'too_many_requests',
          'status': 429,
          'details': 'Slow down',
        });
        server.on('GET', '/cards/wot/25', [tooMany]);

        await expectLater(
          client.cardBySetAndNumber('wot', '25'),
          throwsA(
            isA<ScryfallException>().having((e) => e.status, 'status', 429),
          ),
        );
        final [first, second] = server.requests;
        expect(
          second.at - first.at,
          greaterThanOrEqualTo(const Duration(seconds: 30)),
        );
      },
    );
  });

  group('rate limiter (orologio finto)', () {
    test('token bucket 10/s: richieste distanziate di 100 ms', () async {
      final bucket = TokenBucket(
        interval: const Duration(milliseconds: 100),
        now: time.now,
        sleep: time.sleep,
      );
      final at = <Duration>[];
      for (var i = 0; i < 10; i++) {
        await bucket.acquire();
        at.add(time.now());
      }
      expect(at, [
        for (var i = 0; i < 10; i++) Duration(milliseconds: 100 * i),
      ]);
    });

    test('richieste concorrenti servite in coda, 10 in 900 ms', () async {
      final bucket = TokenBucket(
        interval: const Duration(milliseconds: 100),
        now: time.now,
        sleep: time.sleep,
      );
      await Future.wait([for (var i = 0; i < 10; i++) bucket.acquire()]);
      expect(time.now(), const Duration(milliseconds: 900));
      expect(time.sleeps, hasLength(9));
    });

    test('mai più di 10 richieste in una finestra di 1 s', () async {
      final bucket = TokenBucket(
        interval: const Duration(milliseconds: 100),
        now: time.now,
        sleep: time.sleep,
      );
      final at = <Duration>[];
      for (var i = 0; i < 35; i++) {
        await bucket.acquire();
        at.add(time.now());
        if (i % 7 == 0) time.elapsed += const Duration(milliseconds: 230);
      }
      for (final start in at) {
        final inWindow = at.where(
          (t) => t >= start && t < start + const Duration(seconds: 1),
        );
        expect(inWindow.length, lessThanOrEqualTo(10));
      }
    });

    test('dopo una pausa il secchio non accumula più di un gettone', () async {
      final bucket = TokenBucket(
        interval: const Duration(milliseconds: 100),
        now: time.now,
        sleep: time.sleep,
      );
      await bucket.acquire();
      time.elapsed += const Duration(seconds: 5);
      final start = time.now();
      await bucket.acquire();
      await bucket.acquire();
      expect(time.now() - start, const Duration(milliseconds: 100));
    });

    test('pauseFor blocca tutte le richieste', () async {
      final bucket = TokenBucket(
        interval: const Duration(milliseconds: 100),
        now: time.now,
        sleep: time.sleep,
      )..pauseFor(const Duration(seconds: 30));
      await bucket.acquire();
      expect(time.now(), greaterThanOrEqualTo(const Duration(seconds: 30)));
    });

    test('pauseFor durante l\'attesa di un gettone vale anche per chi è '
        'già in coda', () async {
      // Orologio manuale: le attese finiscono solo quando il test lo decide.
      var nowUs = 0;
      final waits = <(Duration, Completer<void>)>[];
      Future<void> sleep(Duration d) {
        final c = Completer<void>();
        waits.add((d, c));
        return c.future;
      }

      void wakeAll() {
        for (final (d, c) in [...waits]) {
          waits.remove((d, c));
          nowUs += d.inMicroseconds;
          c.complete();
        }
      }

      final bucket = TokenBucket(
        interval: const Duration(milliseconds: 100),
        now: () => Duration(microseconds: nowUs),
        sleep: sleep,
      );
      await bucket.acquire();
      var second = false;
      unawaited(bucket.acquire().then((_) => second = true));
      await pumpEventQueue();
      expect(waits, hasLength(1)); // in attesa del gettone (100 ms)

      // Arriva un 429 mentre la seconda richiesta aspetta.
      bucket.pauseFor(const Duration(seconds: 30));
      wakeAll();
      await pumpEventQueue();
      expect(second, isFalse, reason: 'non deve partire durante la pausa');
      while (!second) {
        wakeAll();
        await pumpEventQueue();
      }
      expect(nowUs, greaterThanOrEqualTo(30 * 1000 * 1000));
    });

    test('client: search/named/collection a 2/s, il resto a 10/s', () async {
      server
        ..get('/cards/search', 'search_rhystic_study_it.json')
        ..get('/cards/wot/25', 'card_wot_25.json');

      for (var i = 0; i < 3; i++) {
        await client.search('!"Rhystic Study" lang:it');
      }
      final searches = server.to('/cards/search').map((r) => r.at).toList();
      expect(
        searches[1] - searches[0],
        greaterThanOrEqualTo(const Duration(milliseconds: 500)),
      );
      expect(
        searches[2] - searches[1],
        greaterThanOrEqualTo(const Duration(milliseconds: 500)),
      );

      final before = time.now();
      for (var i = 0; i < 5; i++) {
        await client.cardBySetAndNumber('wot', '25');
      }
      final cards = server.to('/cards/wot/25').map((r) => r.at).toList();
      for (var i = 1; i < cards.length; i++) {
        expect(
          cards[i] - cards[i - 1],
          greaterThanOrEqualTo(const Duration(milliseconds: 100)),
        );
      }
      expect(
        time.now() - before,
        lessThanOrEqualTo(const Duration(milliseconds: 500)),
      );
    });

    test('isSlowPath', () {
      expect(ScryfallRateLimiter.isSlowPath('/cards/search'), isTrue);
      expect(ScryfallRateLimiter.isSlowPath('/cards/collection'), isTrue);
      expect(ScryfallRateLimiter.isSlowPath('/cards/named'), isTrue);
      expect(ScryfallRateLimiter.isSlowPath('/cards/wot/25'), isFalse);
      expect(ScryfallRateLimiter.isSlowPath('/catalog/card-names'), isFalse);
    });
  });
}
