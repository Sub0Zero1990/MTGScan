// Revisione WP-E: sicurezza della pubblicazione reale su CardTrader
// (niente doppioni, esiti incerti, abbinamento dei blueprint senza
// indovinare).
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:mtg_scanner/core/db/app_database.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/features/marketplace/application/listing_publisher.dart';
import 'package:mtg_scanner/features/marketplace/data/cardmarket_csv_exporter.dart';
import 'package:mtg_scanner/features/marketplace/data/cardtrader_mapping.dart';
import 'package:mtg_scanner/features/marketplace/data/drift_marketplace_repositories.dart';

import 'cardtrader_test_utils.dart';

const String _job = '6f1d2a9e-1c3b-4d5e-9f00-0a1b2c3d4e5f';

Map<String, Object?> _product(
  int id,
  int blueprintId,
  int itemId, {
  int priceCents = 3850,
  int quantity = 1,
}) => {
  'id': id,
  'blueprint_id': blueprintId,
  'quantity': quantity,
  'price_cents': priceCents,
  'price_currency': 'EUR',
  'properties_hash': {
    'condition': 'Near Mint',
    'mtg_language': 'en',
    'mtg_foil': false,
  },
  'user_data_field': CardTraderMapping.userDataFor(itemId),
};

void main() {
  late CardTraderHarness h;

  setUp(() => h = CardTraderHarness());
  tearDown(() => h.close());

  /// `/products/export`: [before] fino al primo `bulk_create`, poi [after].
  void mockOwnProducts(
    List<Object?> before, {
    List<Object?>? after,
    bool Function()? created,
  }) {
    h.adapter.onGet(
      '/products/export',
      (s) => s.replyCallback(
        200,
        (_) => created != null && created() ? (after ?? before) : before,
      ),
    );
  }

  /// `bulk_create` + job con gli stati indicati (l'ultimo si ripete).
  ({bool Function() created, int Function() posts}) mockCreate(
    List<String> jobStates,
  ) {
    var posts = 0;
    var call = 0;
    h.adapter
      ..onPost('/products/bulk_create', (s) {
        s.replyCallback(200, (_) {
          posts++;
          return ctFixture('bulk_create');
        });
      }, data: Matchers.any)
      ..onGet(
        '/jobs/$_job',
        (s) => s.replyCallback(200, (_) {
          final state = jobStates[call.clamp(0, jobStates.length - 1)];
          call++;
          return {'uuid': _job, 'state': state};
        }),
      );
    return (created: () => posts > 0, posts: () => posts);
  }

  int bulkPosts() => h.requests
      .where((r) => r.method == 'POST' && r.path == '/products/bulk_create')
      .length;

  group('nessun doppione su CardTrader', () {
    test('carta già online (stesso tag): niente bulk_create, id esistente, '
        'anche nell\'anteprima', () async {
      h.mockCatalog();
      mockOwnProducts([
        _product(777001, 260001, 1, priceCents: 3900, quantity: 1),
      ]);
      final create = mockCreate(['completed']);

      final preview = await h.client.previewListings([
        ctRequest(ctRhystic, itemId: 1),
      ]);
      expect(jsonDecode(preview.payload), {'products': <Object?>[]});
      expect(preview.warnings.single, contains('già presente su CardTrader'));

      final results = await h.client.publishListings([
        ctRequest(ctRhystic, itemId: 1),
      ]);
      expect(create.posts(), 0);
      expect(results.single.success, isTrue);
      expect(results.single.externalId, '777001');
      // L'annuncio salvato rispecchia CardTrader (prezzo reale).
      expect(results.single.request.price, const Money(3900));
      expect(results.single.errorMessage, contains('Già presente'));
    });

    test('impossibile leggere i propri product: nessuna creazione', () async {
      h.mockCatalog();
      h.adapter.onGet(
        '/products/export',
        (s) => s.reply(500, {'error': 'boom'}),
      );
      final create = mockCreate(['completed']);
      final results = await h.client.publishListings([
        ctRequest(ctRhystic, itemId: 1),
      ]);
      expect(create.posts(), 0);
      expect(results.single.success, isFalse);
      expect(CardTraderMapping.isPending(results.single.externalId), isFalse);
      expect(results.single.errorMessage, contains('doppioni'));
    });

    test('non collegato: nessuna chiamata, errore chiaro', () async {
      final offline = CardTraderHarness(token: null);
      addTearDown(offline.close);
      final results = await offline.client.publishListings([
        ctRequest(ctRhystic, itemId: 1),
      ]);
      expect(offline.requests, isEmpty);
      expect(results.single.success, isFalse);
      expect(results.single.errorMessage, 'CardTrader non è collegato');
    });
  });

  group('esiti incerti → da verificare', () {
    test('job che non finisce: esito incerto con l\'uuid del job', () async {
      h.mockCatalog();
      mockOwnProducts(const []);
      mockCreate(['running']);
      final results = await h.client.publishListings([
        ctRequest(ctRhystic, itemId: 1),
      ]);
      final r = results.single;
      expect(r.success, isFalse);
      expect(r.externalId, CardTraderMapping.pendingExternalId(_job));
      expect(r.errorMessage, contains('da verificare'));
    });

    test(
      'rete assente durante bulk_create: esito incerto senza uuid',
      () async {
        h.mockCatalog();
        mockOwnProducts(const []);
        h.adapter.onPost(
          '/products/bulk_create',
          (s) => s.throws(
            0,
            DioException.receiveTimeout(
              timeout: const Duration(seconds: 60),
              requestOptions: RequestOptions(path: '/products/bulk_create'),
            ),
          ),
          data: Matchers.any,
        );
        final r = (await h.client.publishListings([
          ctRequest(ctRhystic, itemId: 1),
        ])).single;
        expect(r.success, isFalse);
        expect(r.externalId, CardTraderMapping.pendingExternalId(null));
      },
    );

    test('422 su bulk_create: fallita (nulla creato), non incerta', () async {
      h.mockCatalog();
      mockOwnProducts(const []);
      h.adapter.onPost(
        '/products/bulk_create',
        (s) => s.reply(422, {
          'error_code': 'missing_parameter',
          'errors': <Object>[],
          'extra': {'message': 'price is missing'},
        }),
        data: Matchers.any,
      );
      final r = (await h.client.publishListings([
        ctRequest(ctRhystic, itemId: 1),
      ])).single;
      expect(r.success, isFalse);
      expect(r.externalId, isNull);
      expect(r.errorMessage, contains('price is missing'));
    });

    test('ripubblicare dopo un timeout: il job è finito e la carta è online '
        '→ collegata, nessun doppione', () async {
      final repo = DriftListingRepository(h.dao, clock: () => h.now);
      final publisher = ListingPublisher(
        client: h.client,
        exporter: CardmarketCsvExporter(),
        listings: repo,
        clock: () => h.now,
      );
      await _insertItem(h.db, 1);
      h.mockCatalog();
      var jobDone = false;
      h.adapter
        ..onPost(
          '/products/bulk_create',
          (s) => s.reply(200, ctFixture('bulk_create')),
          data: Matchers.any,
        )
        ..onGet(
          '/jobs/$_job',
          (s) => s.replyCallback(
            200,
            (_) => {'uuid': _job, 'state': jobDone ? 'completed' : 'running'},
          ),
        )
        ..onGet(
          '/products/export',
          (s) => s.replyCallback(
            200,
            (_) => jobDone ? [_product(888001, 260001, 1)] : <Object>[],
          ),
        );

      final first = await publisher.publish([ctRequest(ctRhystic, itemId: 1)]);
      expect(first.single.success, isFalse);
      var saved = (await repo.listingsForItem(1)).single;
      expect(saved.status, ListingStatus.draft);
      expect(saved.externalId, CardTraderMapping.pendingExternalId(_job));

      // Subito dopo: job ancora in corso → nessun nuovo bulk_create.
      final second = await publisher.publish([ctRequest(ctRhystic, itemId: 1)]);
      expect(bulkPosts(), 1);
      expect(second.single.success, isFalse);
      expect(second.single.errorMessage, contains('ancora elaborando'));
      saved = (await repo.listingsForItem(1)).single;
      expect(saved.status, ListingStatus.draft);
      expect(saved.externalId, CardTraderMapping.pendingExternalId(_job));

      // Il job finisce: la ripubblicazione collega il product esistente.
      jobDone = true;
      final third = await publisher.publish([ctRequest(ctRhystic, itemId: 1)]);
      expect(bulkPosts(), 1);
      expect(third.single.success, isTrue);
      saved = (await repo.listingsForItem(1)).single;
      expect(saved.status, ListingStatus.published);
      expect(saved.externalId, '888001');
    });

    test('esito incerto senza uuid: attesa prima di riprovare', () async {
      final repo = DriftListingRepository(h.dao, clock: () => h.now);
      await _insertItem(h.db, 1);
      await repo.saveListing(
        Listing(
          id: 0,
          inventoryItemId: 1,
          marketplace: Marketplace.cardtrader,
          price: const Money(3850),
          status: ListingStatus.draft,
          externalId: CardTraderMapping.pendingExternalId(null),
          createdAt: h.now,
          updatedAt: h.now,
        ),
      );
      h.mockCatalog();
      mockOwnProducts(const []);
      final create = mockCreate(['completed']);

      h.now = h.now.add(const Duration(minutes: 2));
      final soon = (await h.client.publishListings([
        ctRequest(ctRhystic, itemId: 1),
      ])).single;
      expect(create.posts(), 0);
      expect(CardTraderMapping.isPending(soon.externalId), isTrue);

      // Passata l'attesa, il controllo dei propri product basta.
      h.now = h.now.add(const Duration(minutes: 30));
      await h.client.publishListings([ctRequest(ctRhystic, itemId: 1)]);
      expect(create.posts(), 1);
    });
  });

  group('pubblicazioni concorrenti', () {
    test('doppio tocco: la seconda attende la prima e non ricrea', () async {
      final repo = DriftListingRepository(h.dao, clock: () => h.now);
      final publisher = ListingPublisher(
        client: h.client,
        exporter: CardmarketCsvExporter(),
        listings: repo,
        clock: () => h.now,
      );
      await _insertItem(h.db, 1);
      h.mockCatalog();
      final create = mockCreate(['completed']);
      mockOwnProducts(
        const [],
        after: [_product(999001, 260001, 1)],
        created: create.created,
      );
      final results = await Future.wait([
        publisher.publish([ctRequest(ctRhystic, itemId: 1)]),
        publisher.publish([ctRequest(ctRhystic, itemId: 1)]),
      ]);
      expect(create.posts(), 1);
      expect(results.map((r) => r.single.externalId), ['999001', '999001']);
      expect(await repo.listingsForItem(1), hasLength(1));
    });
  });

  group('blueprint: meglio fallire che indovinare', () {
    test('stampa non inglese con numero diverso: nessun ripiego sul solo '
        'nome', () async {
      h.mockCatalog();
      const rhysticIt = CardPrint(
        scryfallId: 'it-rhystic-other-number',
        oracleName: 'Rhystic Study',
        setCode: 'wot',
        setName: 'Enchanting Tales',
        collectorNumber: '99',
        lang: CardLanguage.it,
      );
      expect(await h.client.resolveBlueprint(rhysticIt), isNull);
    });

    test('stampa non inglese: abbinata per id Cardmarket', () async {
      h.mockCatalog();
      const boltIt = CardPrint(
        scryfallId: 'it-bolt-showcase',
        oracleName: 'Lightning Bolt',
        setCode: 'clb',
        setName: "Commander Legends: Battle for Baldur's Gate",
        collectorNumber: '401',
        lang: CardLanguage.it,
        cardmarketId: 650401,
      );
      expect((await h.client.resolveBlueprint(boltIt))?.id, 210188);
    });

    test('id Cardmarket e numero in conflitto: nessun abbinamento', () async {
      h.mockCatalog();
      const conflicting = CardPrint(
        scryfallId: 'it-bolt-conflict',
        oracleName: 'Lightning Bolt',
        setCode: 'clb',
        setName: "Commander Legends: Battle for Baldur's Gate",
        collectorNumber: '187',
        lang: CardLanguage.it,
        cardmarketId: 650401,
      );
      expect(await h.client.resolveBlueprint(conflicting), isNull);
    });

    test('stesso numero ma id Cardmarket diverso (set sbagliato?): nessun '
        'abbinamento', () async {
      h.mockCatalog();
      const otherPrint = CardPrint(
        scryfallId: 'it-bolt-other-set',
        oracleName: 'Lightning Bolt',
        setCode: 'clb',
        setName: "Commander Legends: Battle for Baldur's Gate",
        collectorNumber: '187',
        lang: CardLanguage.it,
        cardmarketId: 999999,
      );
      expect(await h.client.resolveBlueprint(otherPrint), isNull);
    });

    test(
      'più blueprint con lo stesso scryfall_id: ambiguo, nessuna cache',
      () async {
        h.adapter
          ..onGet('/expansions', (s) => s.reply(200, ctFixture('expansions')))
          ..onGet(
            '/blueprints/export',
            (s) => s.reply(200, [
              {
                'id': 1,
                'name': 'Rhystic Study',
                'expansion_id': 4102,
                'scryfall_id': ctRhystic.scryfallId,
                'fixed_properties': {'collector_number': '23'},
              },
              {
                'id': 2,
                'name': 'Rhystic Study',
                'expansion_id': 4102,
                'scryfall_id': ctRhystic.scryfallId,
                'fixed_properties': {'collector_number': '23'},
              },
            ]),
            queryParameters: {'expansion_id': 4102},
          );
        expect(await h.client.resolveBlueprint(ctRhystic), isNull);
        expect(await h.dao.blueprintFor(ctRhystic.scryfallId), isNull);
      },
    );

    test(
      'richieste concorrenti: /expansions e blueprint scaricati una volta',
      () async {
        h.mockCatalog();
        await Future.wait([
          h.client.resolveBlueprint(ctRhystic),
          h.client.resolveBlueprint(ctTithe),
          h.client.resolveBlueprint(ctRhystic),
        ]);
        expect(h.paths.where((p) => p == '/expansions'), hasLength(1));
        expect(h.paths.where((p) => p == '/blueprints/export'), hasLength(1));
      },
    );
  });

  test(
    'marketQuote: trend = mediana, robusta a un\'offerta fuori scala',
    () async {
      h.mockCatalog();
      Map<String, Object?> offer(int id, int cents) => {
        'id': id,
        'blueprint_id': 260001,
        'quantity': 1,
        'price': {'cents': cents, 'currency': 'EUR'},
        'properties_hash': {
          'condition': 'Near Mint',
          'mtg_language': 'en',
          'mtg_foil': false,
        },
        'graded': false,
      };
      h.adapter.onGet(
        '/marketplace/products',
        (s) => s.reply(200, {
          '260001': [offer(1, 3600), offer(2, 3800), offer(3, 50000)],
        }),
        queryParameters: {
          'blueprint_id': 260001,
          'foil': false,
          'language': 'en',
        },
      );
      final quote = await h.client.marketQuote(ctRhystic);
      expect(quote?.low, const Money(3600));
      expect(quote?.trend, const Money(3800));
    },
  );
}

Future<void> _insertItem(AppDatabase db, int id) => db
    .into(db.inventoryItems)
    .insert(
      InventoryItemsCompanion.insert(
        id: Value(id),
        scryfallId: ctRhystic.scryfallId,
        cardName: ctRhystic.oracleName,
        printJson: '{}',
        language: CardLanguage.en,
        condition: Condition.nearMint,
        status: ItemStatus.toSell,
        addedAt: DateTime.utc(2026),
        updatedAt: DateTime.utc(2026),
      ),
    );
