import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_scanner/core/db/app_database.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/features/catalog/data/catalog_dao.dart';
import 'package:mtg_scanner/features/catalog/data/scryfall_catalog_repository.dart';

import '../../fakes/fakes.dart';
import 'support/scryfall_fakes.dart';

const _rhysticWot25 = '043b2d30-a40f-4d47-933b-80544512f9c2';

void main() {
  late AppDatabase db;
  late FakeTime time;
  late FakeScryfall server;
  late FakeSettingsStore settings;
  late DateTime now;
  late ScryfallCatalogRepository repo;

  ScryfallCatalogRepository newRepo() => ScryfallCatalogRepository(
    db: db,
    client: fakeClient(server, time),
    settings: settings,
    clock: () => now,
  );

  setUp(() {
    db = createTestDatabase();
    time = FakeTime();
    server = FakeScryfall(time: time)
      ..get('/catalog/card-names', 'card_names_trimmed.json');
    settings = FakeSettingsStore();
    now = DateTime.utc(2026, 11, 29, 12);
    repo = newRepo();
  });

  tearDown(() async {
    expect(server.unmatched, isEmpty);
    await db.close();
  });

  group('printBySetAndNumber', () {
    test('scarica, mette in cache e rispetta il TTL di 24 ore', () async {
      server.get('/cards/wot/25/en', 'card_wot_25.json');

      final p = await repo.printBySetAndNumber('WOT', '25');
      expect(p!.oracleName, 'Rhystic Study');
      expect(p.gameChanger, isTrue);
      expect(p.cardmarketId, 728403);
      expect(p.priceEur, const Money(5949));

      // Cache valida: nessuna nuova richiesta (anche con un nuovo repository).
      now = now.add(const Duration(hours: 23));
      expect(
        (await newRepo().printBySetAndNumber('wot', '25'))!.scryfallId,
        _rhysticWot25,
      );
      expect(server.to('/cards/wot/25/en'), hasLength(1));

      // Scaduta: nuova richiesta.
      now = now.add(const Duration(hours: 2));
      await repo.printBySetAndNumber('wot', '25');
      expect(server.to('/cards/wot/25/en'), hasLength(2));
    });

    test('cache scaduta e rete assente → copia scaduta', () async {
      server.get('/cards/wot/25/en', 'card_wot_25.json');
      await repo.printBySetAndNumber('wot', '25');

      now = now.add(const Duration(days: 3));
      server.offline = true;
      final p = await repo.printBySetAndNumber('wot', '25');
      expect(p!.scryfallId, _rhysticWot25);
    });

    test('rete assente senza cache → ScryfallException', () async {
      server.offline = true;
      await expectLater(
        repo.printBySetAndNumber('wot', '25'),
        throwsA(isA<Exception>()),
      );
    });

    test(
      'lingua italiana: nome stampato e dati Cardmarket dalla stampa EN',
      () async {
        server
          ..get('/cards/wot/25/it', 'card_wot_25_it.json')
          ..post(
            '/cards/collection',
            listOf([fixture('card_wot_25.json')]),
            body: {
              'identifiers': [
                {'set': 'wot', 'collector_number': '25'},
              ],
            },
          );

        final p = await repo.printBySetAndNumber(
          'wot',
          '25',
          language: CardLanguage.it,
        );

        expect(p!.lang, CardLanguage.it);
        expect(p.printedName, 'Studio Ristico');
        expect(p.cardmarketId, 728403);
        expect(p.priceEur, const Money(5949));
        expect(p.priceEurFoil, const Money(10947));

        // Il nome stampato entra nell'indice (chiave nome+lingua, oracle_name).
        final names = await CatalogDao(db).allNames();
        final printed = names.where((n) => n.lang == CardLanguage.it).single;
        expect(printed.name, 'Studio Ristico');
        expect(printed.oracleName, 'Rhystic Study');
        expect(await repo.suggestNames('Studio Rist1co'), ['Rhystic Study']);

        // La stampa inglese usata per i prezzi è in cache.
        expect(
          (await repo.printBySetAndNumber('wot', '25'))!.scryfallId,
          _rhysticWot25,
        );
        expect(server.to('/cards/wot/25/en'), isEmpty);
      },
    );

    test('lingua non disponibile → ripiego sull\'inglese', () async {
      server
        ..get('/cards/fca/31/it', 'error_not_found.json')
        ..get('/cards/fca/31/en', 'card_fca_31.json');

      final p = await repo.printBySetAndNumber(
        'FCA',
        '31',
        language: CardLanguage.it,
      );
      expect(p!.lang, CardLanguage.en);
      expect(p.setCode, 'fca');
      expect(p.oracleName, 'Rhystic Study');
    });

    test('numero con zeri iniziali (come stampato sulla carta)', () async {
      server.get('/cards/wot/25/en', 'card_wot_25.json');
      final p = await repo.printBySetAndNumber('wot', '025');
      expect(p!.scryfallId, _rhysticWot25);
      expect(server.to('/cards/wot/025/en'), isEmpty);
    });

    test(
      'dati Cardmarket copiati solo se la stampa EN è la stessa carta',
      () async {
        final other = fixture('card_isd_51_dfc.json')
          ..['set'] = 'wot'
          ..['collector_number'] = '25';
        server
          ..get('/cards/wot/25/it', 'card_wot_25_it.json')
          ..post('/cards/collection', listOf([other]));

        final p = await repo.printBySetAndNumber(
          'wot',
          '25',
          language: CardLanguage.it,
        );
        expect(p!.printedName, 'Studio Ristico');
        expect(p.cardmarketId, isNull);
        expect(p.priceEur, isNull);
      },
    );

    test('carta inesistente → null', () async {
      server
        ..get('/cards/wot/9999/en', 'error_not_found.json')
        ..get('/cards/wot/9999', 'error_not_found.json');
      expect(await repo.printBySetAndNumber('wot', '9999'), isNull);
      expect(
        await repo.printBySetAndNumber(
          'wot',
          '9999',
          language: CardLanguage.en,
        ),
        isNull,
      );
    });
  });

  group('printById / printsByIds', () {
    test('printById: cache, 404 → null', () async {
      server
        ..get('/cards/$_rhysticWot25', 'card_wot_25.json')
        ..get(
          '/cards/00000000-dead-4bee-8000-000000000000',
          'error_not_found.json',
        );

      expect((await repo.printById(_rhysticWot25))!.setCode, 'wot');
      expect((await repo.printById(_rhysticWot25))!.setCode, 'wot');
      expect(server.to('/cards/$_rhysticWot25'), hasLength(1));
      expect(
        await repo.printById('00000000-dead-4bee-8000-000000000000'),
        isNull,
      );
    });

    test('printsByIds: cache + cards/collection solo per le mancanti, '
        'nell\'ordine richiesto', () async {
      final delver = fixture('card_isd_51_dfc.json');
      server
        ..get('/cards/$_rhysticWot25', 'card_wot_25.json')
        ..post(
          '/cards/collection',
          listOf(
            [delver],
            notFound: [
              {'id': '0b1c2d3e-4f50-4617-8899-aabbccddeeff'},
            ],
          ),
          body: {
            'identifiers': [
              {'id': delver['id']},
              {'id': '0b1c2d3e-4f50-4617-8899-aabbccddeeff'},
            ],
          },
        );
      await repo.printById(_rhysticWot25);

      final prints = await repo.printsByIds([
        delver['id']! as String,
        _rhysticWot25,
        '0b1c2d3e-4f50-4617-8899-aabbccddeeff',
      ]);

      expect(prints.map((p) => p.setCode), ['isd', 'wot']);
      expect(server.to('/cards/collection'), hasLength(1));
      expect(prints.first.imageNormal, contains('/front/'));
    });
  });

  group('printsOfName', () {
    test(
      'cards/search con unique=prints, dalla più recente, in cache',
      () async {
        server.get(
          '/cards/search',
          'search_rhystic_study.json',
          query: printsQuery('Rhystic Study'),
        );

        final prints = await repo.printsOfName('rhystic study');

        expect(prints, hasLength(11));
        expect(prints.first.setCode, 'fca');
        expect(prints.map((p) => p.releasedAt!).toList(), isSorted());
        expect(prints.every((p) => p.oracleName == 'Rhystic Study'), isTrue);

        await repo.printsOfName('Rhystic Study');
        expect(server.to('/cards/search'), hasLength(1));

        // Dopo il TTL si riscarica.
        now = now.add(const Duration(days: 2));
        await repo.printsOfName('Rhystic Study');
        expect(server.to('/cards/search'), hasLength(2));
      },
    );

    test(
      'con lingua: lang: nella query, prezzi presi dalle stampe EN',
      () async {
        server
          ..get(
            '/cards/search',
            'search_rhystic_study.json',
            query: printsQuery('Rhystic Study'),
          )
          ..get(
            '/cards/search',
            'search_rhystic_study_it.json',
            query: printsQuery('Rhystic Study', lang: 'it'),
          );
        await repo.printsOfName('Rhystic Study');

        final it = await repo.printsOfName(
          'Rhystic Study',
          language: CardLanguage.it,
        );

        expect(it.map((p) => '${p.setCode} ${p.collectorNumber}'), [
          'wot 25',
          'j22 114',
          'pcy 45',
        ]);
        expect(it.every((p) => p.lang == CardLanguage.it), isTrue);
        expect(it.first.printedName, 'Studio Ristico');
        expect(it.first.cardmarketId, 728403);
        expect(it[1].cardmarketId, 686810);
        expect(server.to('/cards/collection'), isEmpty);

        // Il nome stampato ora porta alle stesse stampe.
        final viaPrinted = await repo.printsOfName(
          'Studio Ristico',
          language: CardLanguage.it,
        );
        expect(viaPrinted.first.scryfallId, it.first.scryfallId);
        expect(server.to('/cards/search'), hasLength(2));
      },
    );

    test('nessun risultato → lista vuota', () async {
      server.get('/cards/search', 'error_search_no_match.json');
      expect(await repo.printsOfName('Nonexistent Cardname Zzz'), isEmpty);
    });

    test('offline dopo il TTL → stampe in cache', () async {
      server.get(
        '/cards/search',
        'search_rhystic_study.json',
        query: printsQuery('Rhystic Study'),
      );
      await repo.printsOfName('Rhystic Study');
      now = now.add(const Duration(days: 2));
      server.offline = true;

      final prints = await newRepo().printsOfName('Rhystic Study');
      expect(prints, hasLength(11));
      expect(prints.first.setCode, 'fca');
    });
  });

  group('indice dei nomi e suggestNames', () {
    test(
      'primo uso: scarica catalog/card-names e trova "Rhystic Studv"',
      () async {
        final names = await repo.suggestNames('Rhystic Studv');

        expect(names.first, 'Rhystic Study');
        expect(server.to('/catalog/card-names'), hasLength(1));
        expect(
          await settings.getString(
            ScryfallCatalogRepository.nameIndexUpdatedAtKey,
          ),
          now.toIso8601String(),
        );
        final rows = await CatalogDao(db).allNames();
        expect(rows.every((r) => r.lang == CardLanguage.en), isTrue);
        expect(rows.every((r) => r.oracleName == null), isTrue);
        final rhystic = rows.singleWhere((r) => r.name == 'Rhystic Study');
        expect(rhystic.normalized, 'rhystic study');

        // Indice fresco: nessun nuovo download, anche da un nuovo repository.
        expect(await newRepo().suggestNames('lightning bo1t'), isNotEmpty);
        expect(server.to('/catalog/card-names'), hasLength(1));
      },
    );

    test('suggerimenti: OCR rumoroso, prefissi, limite', () async {
      expect(
        (await repo.suggestNames('Smothering Tlthe')).first,
        'Smothering Tithe',
      );
      expect((await repo.suggestNames('Cyc1onic Rift')).first, 'Cyclonic Rift');
      expect(await repo.suggestNames('light', limit: 3), hasLength(3));
      expect(await repo.suggestNames(''), isEmpty);
    });

    test('indice scaduto: aggiornato in background', () async {
      await repo.suggestNames('sol ring');
      now = now.add(const Duration(days: 8));

      final fresh = newRepo();
      expect((await fresh.suggestNames('sol ring')).first, 'Sol Ring');
      await fresh.backgroundRefresh;
      expect(server.to('/catalog/card-names'), hasLength(2));
    });

    test('refreshNameIndex(force) mantiene i nomi stampati', () async {
      await CatalogDao(db).upsertPrintedNames([
        const CardNameRow(
          name: 'Studio Ristico',
          normalized: 'studio ristico',
          lang: CardLanguage.it,
          oracleName: 'Rhystic Study',
        ),
      ]);
      await repo.refreshNameIndex();
      await repo.refreshNameIndex();
      expect(server.to('/catalog/card-names'), hasLength(1));

      await repo.refreshNameIndex(force: true);
      expect(server.to('/catalog/card-names'), hasLength(2));
      expect(await repo.suggestNames('Studio Ristico'), ['Rhystic Study']);
    });

    test(
      'nome stampato sconosciuto: cards/named?fuzzy (accetta altre lingue)',
      () async {
        server
          ..get(
            '/cards/named',
            'named_fuzzy_studio_ristico.json',
            query: {'fuzzy': 'Studio Ristico'},
          )
          ..post('/cards/collection', listOf([fixture('card_wot_25.json')]));

        expect(await repo.suggestNames('Studio Ristico'), ['Rhystic Study']);
        // Ora è nell'indice locale: nessuna nuova richiesta.
        expect(await repo.suggestNames('Studio Rist1co'), ['Rhystic Study']);
        expect(server.to('/cards/named'), hasLength(1));
      },
    );

    test('primo avvio offline: l\'indice si riscarica appena possibile, '
        'senza riavvio', () async {
      server.offline = true;
      expect(await repo.suggestNames('so'), isEmpty);
      final attempts = server.to('/catalog/card-names').length;

      // Entro un minuto nessun nuovo tentativo.
      server.offline = false;
      now = now.add(const Duration(seconds: 30));
      expect(await repo.suggestNames('so'), isEmpty);
      expect(repo.backgroundRefresh, isNull);
      expect(server.to('/catalog/card-names'), hasLength(attempts));

      now = now.add(const Duration(minutes: 1));
      await repo.suggestNames('so');
      await repo.backgroundRefresh;
      expect(server.to('/catalog/card-names'), hasLength(attempts + 1));
      expect((await repo.suggestNames('Rhystic Studv')).first, 'Rhystic Study');
    });

    test('indice completo (> 5000 nomi) costruito in un isolate', () async {
      final names = [
        for (var i = 0; i < 6000; i++) 'Token Card $i',
        'Rhystic Study',
      ];
      server.on('GET', '/catalog/card-names', [
        FakeReply(200, {'object': 'catalog', 'data': names}),
      ]);
      expect((await repo.suggestNames('Rhystic Studv')).first, 'Rhystic Study');
      expect(await repo.isKnownCardName('Token Card 5999'), isTrue);
    });

    test('localCardName: solo l\'indice locale, mai Scryfall', () async {
      // Indice non ancora in memoria: nessuna verifica, nessuna ricerca.
      expect(await repo.localCardName('Rhystic Study'), isNull);
      await repo.isKnownCardName('Rhystic Study'); // indice caricato
      await CatalogDao(db).upsertPrintedNames([
        const CardNameRow(
          name: 'Studio Ristico',
          normalized: 'studio ristico',
          lang: CardLanguage.it,
          oracleName: 'Rhystic Study',
        ),
      ]);
      await repo.refreshNameIndex(force: true);

      expect(await repo.localCardName('Rhystic Studv'), 'Rhystic Study');
      expect(await repo.localCardName('Studio Rist1co'), 'Rhystic Study');
      expect(await repo.localCardName('Booster Night Alpha'), isNull);
      expect(await repo.localCardName('Crunchy Oats'), isNull);
      expect(await repo.localCardName('So'), isNull);
      expect(server.to('/cards/named'), isEmpty);
      expect(server.to('/cards/search'), isEmpty);
    });

    test('isKnownCardName: solo nomi oracle esatti', () async {
      expect(await repo.isKnownCardName('Rhystic Study'), isTrue);
      expect(await repo.isKnownCardName('rhystic study'), isTrue);
      expect(await repo.isKnownCardName('Delver of Secrets'), isTrue);
      expect(await repo.isKnownCardName('Rhystic Studv'), isFalse);
      expect(await repo.isKnownCardName(''), isFalse);
    });
  });

  group('bestPrintForName', () {
    setUp(() {
      server
        ..get(
          '/cards/search',
          'search_rhystic_study.json',
          query: printsQuery('Rhystic Study'),
        )
        ..get(
          '/cards/search',
          'search_rhystic_study_it.json',
          query: printsQuery('Rhystic Study', lang: 'it'),
        );
    });

    test('nome con refuso → stampa più recente con prezzo', () async {
      final p = await repo.bestPrintForName('Rhystic Studv');
      expect(p!.oracleName, 'Rhystic Study');
      expect(p.setCode, 'fca');
      expect(p.priceEur, isNotNull);
      expect(server.to('/cards/named'), isEmpty);
    });

    test(
      'nome stampato mai visto, lingua italiana → stampa italiana',
      () async {
        server.get(
          '/cards/named',
          'named_fuzzy_studio_ristico.json',
          query: {'fuzzy': 'Studio Ristico'},
        );
        await repo.printsOfName('Rhystic Study');
        final p = await repo.bestPrintForName(
          'Studio Ristico',
          language: CardLanguage.it,
        );
        expect(p!.lang, CardLanguage.it);
        expect(p.printedName, 'Studio Ristico');
        expect(p.priceEur, const Money(5949));
        expect(server.to('/cards/named'), hasLength(1));

        // Ora il nome stampato è nell'indice: niente più cards/named.
        final again = await repo.bestPrintForName(
          'Studio Rist1co',
          language: CardLanguage.it,
        );
        expect(again!.setCode, 'wot');
        expect(server.to('/cards/named'), hasLength(1));
      },
    );

    test('indice nomi non scaricabile: ripiego su cards/named?fuzzy', () async {
      server
        ..on('GET', '/catalog/card-names', [
          const FakeReply(503, {
            'object': 'error',
            'code': 'service_unavailable',
            'status': 503,
            'details': 'Try again later',
          }),
        ])
        ..get(
          '/cards/named',
          'named_fuzzy_rhystic_studv.json',
          query: {'fuzzy': 'rhystic studv'},
        );

      final p = await repo.bestPrintForName('rhystic studv');

      expect(p!.oracleName, 'Rhystic Study');
      expect(p.setCode, 'j22');
      expect(server.to('/cards/named'), hasLength(1));
      expect(server.to('/catalog/card-names'), hasLength(4));
    });

    test('non trovata → null', () async {
      server.get(
        '/cards/named',
        'error_named_not_found.json',
        query: {'fuzzy': 'Xyzzy Qwerty'},
      );
      expect(await repo.bestPrintForName('Xyzzy Qwerty'), isNull);
    });

    test('pickDefaultPrint preferisce le stampe con prezzo non foil', () {
      const a = CardPrint(
        scryfallId: 'a',
        oracleName: 'X',
        setCode: 'aaa',
        setName: 'A',
        collectorNumber: '1',
      );
      final b = a.copyWith(scryfallId: 'b', priceEur: const Money(10));
      expect(ScryfallCatalogRepository.pickDefaultPrint([a, b]), b);
      expect(ScryfallCatalogRepository.pickDefaultPrint([a]), a);
      expect(ScryfallCatalogRepository.pickDefaultPrint([]), isNull);
    });
  });

  group('resolveNames', () {
    test(
      'cards/collection per nome (prima faccia), fuzzy, poi named',
      () async {
        server
          ..post(
            '/cards/collection',
            fixture('collection_names.json'),
            body: {
              'identifiers': [
                {'name': 'Rhystic Study'},
                {'name': 'Delver of Secrets'},
                {'name': 'Fire'},
                {'name': 'Sol Ring'},
                {'name': 'Rhystic Studv'},
                {'name': 'Xyzzy Qwerty'},
              ],
            },
          )
          ..get(
            '/cards/named',
            'error_named_not_found.json',
            query: {'fuzzy': 'Xyzzy Qwerty'},
          );

        final resolved = await repo.resolveNames([
          'Rhystic Study',
          'Delver of Secrets',
          'Fire // Ice',
          'Sol Ring',
          'Rhystic Studv',
          'Xyzzy Qwerty',
          '  ',
        ]);

        expect(resolved.keys, [
          'Rhystic Study',
          'Delver of Secrets',
          'Fire // Ice',
          'Sol Ring',
          'Rhystic Studv',
        ]);
        expect(resolved['Rhystic Studv']!.oracleName, 'Rhystic Study');
        expect(
          resolved['Delver of Secrets']!.oracleName,
          'Delver of Secrets // Insectile Aberration',
        );
        expect(resolved['Fire // Ice']!.setCode, 'dmr');
        expect(server.to('/cards/collection'), hasLength(1));
        expect(server.to('/cards/named'), hasLength(1));

        // Seconda volta: tutto dalla cache.
        final again = await repo.resolveNames(['Sol Ring', 'rhystic study']);
        expect(again.keys, ['Sol Ring', 'rhystic study']);
        expect(server.to('/cards/collection'), hasLength(1));
      },
    );

    test('nome parziale o ambiguo: nessuna carta "indovinata"', () async {
      server
        ..post(
          '/cards/collection',
          listOf(
            [],
            notFound: [
              {'name': 'Lightning'},
            ],
          ),
        )
        ..get(
          '/cards/named',
          'error_ambiguous.json',
          query: {'fuzzy': 'Lightning'},
        );

      expect(await repo.resolveNames(['Lightning']), isEmpty);
      expect(await repo.bestPrintForName('Lightning'), isNull);
      // Una sola collection: il fuzzy locale non ha proposto nulla.
      expect(server.to('/cards/collection'), hasLength(1));
    });

    test('offline: stampe scadute dalla cache, le altre assenti', () async {
      await repo.refreshNameIndex();
      await CatalogDao(db).upsertPrints([
        const CardPrint(
          scryfallId: 'sol',
          oracleName: 'Sol Ring',
          setCode: 'cmm',
          setName: 'Commander Masters',
          collectorNumber: '1',
        ),
      ], now.subtract(const Duration(days: 30)));
      server.offline = true;

      final resolved = await repo.resolveNames(['Sol Ring', 'Rhystic Study']);
      expect(resolved.keys, ['Sol Ring']);
      expect(resolved['Sol Ring']!.setCode, 'cmm');
    });
  });

  group('sets', () {
    test('scarica, esclude i set digitali, ordina e mette in cache', () async {
      server.get('/sets', 'sets_trimmed.json');

      final sets = await repo.sets();
      final codes = sets.map((s) => s.code).toList();
      expect(codes, ['fca', 'wot', 'dmr', 'j22', 'isd', 'pcy']);
      expect(sets.firstWhere((s) => s.code == 'wot').cardCount, greaterThan(0));

      expect((await newRepo().sets()).map((s) => s.code), codes);
      expect(server.to('/sets'), hasLength(1));

      now = now.add(const Duration(days: 8));
      await repo.sets();
      expect(server.to('/sets'), hasLength(2));

      now = now.add(const Duration(days: 8));
      server.offline = true;
      expect((await repo.sets()).map((s) => s.code), codes);
    });
  });

  test('DAO: righe salvate in UTC con fetched_at', () async {
    server.get('/cards/wot/25/en', 'card_wot_25.json');
    await repo.printBySetAndNumber('wot', '25');
    final row = await CatalogDao(db).printById(_rhysticWot25);
    expect(row!.fetchedAt, now);
    expect(row.print.legalities['commander'], 'legal');
    expect(row.print.colors, [MtgColor.blue]);
  });
}

Matcher isSorted() => predicate<List<DateTime>>((list) {
  for (var i = 1; i < list.length; i++) {
    if (list[i].isAfter(list[i - 1])) return false;
  }
  return true;
}, 'ordinata dalla più recente');
