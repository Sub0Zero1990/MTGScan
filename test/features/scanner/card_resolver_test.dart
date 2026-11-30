import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/features/scanner/application/card_resolver.dart';
import 'package:mtg_scanner/features/scanner/application/ocr_parser.dart';
import 'package:mtg_scanner/features/scanner/application/title_verifier.dart';

import '../../fakes/fakes.dart';

/// Catalogo senza elenco dei set (es. offline al primo avvio).
class _NoSetsCatalog extends FakeCatalogRepository {
  int lookups = 0;

  @override
  Future<List<MtgSet>> sets() async => const [];

  @override
  Future<CardPrint?> printBySetAndNumber(
    String setCode,
    String collectorNumber, {
    CardLanguage? language,
  }) {
    lookups++;
    return super.printBySetAndNumber(
      setCode,
      collectorNumber,
      language: language,
    );
  }
}

/// Catalogo che fallisce sempre (rete assente, 5xx).
class _BrokenCatalog extends FakeCatalogRepository {
  @override
  Future<CardPrint?> printBySetAndNumber(
    String setCode,
    String collectorNumber, {
    CardLanguage? language,
  }) => throw StateError('rete');

  @override
  Future<List<String>> suggestNames(String query, {int limit = 10}) =>
      throw StateError('rete');

  @override
  Future<List<MtgSet>> sets() => throw StateError('rete');
}

/// Ricerca per nome permissiva come una fuzzy reale: restituisce sempre
/// qualcosa, anche per un "titolo" che non è un nome di carta.
class _LooseNamesCatalog extends FakeCatalogRepository {
  @override
  Future<List<String>> suggestNames(String query, {int limit = 10}) async {
    final found = await super.suggestNames(query, limit: limit);
    return found.isNotEmpty ? found : ['Lightning Bolt'];
  }
}

/// Conta le chiamate al catalogo; con [fail] la prossima ricerca per
/// set+numero fallisce una volta.
class _CountingCatalog extends FakeCatalogRepository {
  int bySet = 0;
  int suggest = 0;
  int prints = 0;
  int setsCalls = 0;
  bool fail = false;

  @override
  Future<CardPrint?> printBySetAndNumber(
    String setCode,
    String collectorNumber, {
    CardLanguage? language,
  }) async {
    bySet++;
    if (fail) {
      fail = false;
      throw StateError('rete');
    }
    return super.printBySetAndNumber(
      setCode,
      collectorNumber,
      language: language,
    );
  }

  @override
  Future<List<String>> suggestNames(String query, {int limit = 10}) {
    suggest++;
    return super.suggestNames(query, limit: limit);
  }

  @override
  Future<List<CardPrint>> printsOfName(String name, {CardLanguage? language}) {
    prints++;
    return super.printsOfName(name, language: language);
  }

  @override
  Future<List<MtgSet>> sets() {
    setsCalls++;
    return super.sets();
  }
}

void main() {
  final clock = DemoData.now;
  late CardResolver resolver;

  setUp(() {
    resolver = CardResolver(FakeCatalogRepository(), clock: () => clock);
  });

  test(
    'set + numero + lingua: stampa esatta, altre stampe come candidate',
    () async {
      final r = await resolver.resolve(
        const OcrReading(
          title: 'Rhystic Study',
          setCode: 'wot',
          collectorNumber: '25',
          language: CardLanguage.en,
        ),
      );
      expect(r.best, DemoData.rhysticStudy);
      expect(r.candidates.map((p) => p.setCode), ['wot', 'j22', 'pcy']);
      expect(r.confidence, 0.95);
      expect(r.recognizedAt, clock);
    },
  );

  test('set + numero senza titolo: confidenza un po\' più bassa', () async {
    final r = await resolver.resolve(
      const OcrReading(setCode: 'cmm', collectorNumber: '280'),
    );
    expect(r.best, DemoData.beastWithin);
    expect(r.confidence, 0.85);
  });

  test(
    'set code con confusione OCR (W0T) corretto con l\'elenco dei set',
    () async {
      final r = await resolver.resolve(
        const OcrParser().parseText('Rhystic Study\n025/271 R\nW0T • EN'),
      );
      expect(r.best, DemoData.rhysticStudy);
    },
  );

  test('senza elenco dei set prova comunque poche varianti', () async {
    final catalog = _NoSetsCatalog();
    final r = await CardResolver(catalog)
        .resolve(const OcrReading(setCode: 'w0t', collectorNumber: '25'));
    expect(r.best, DemoData.rhysticStudy);
    expect(catalog.lookups, lessThanOrEqualTo(4));
  });

  test(
    'stampa nella lingua letta assente: ripiega sulla stampa del set',
    () async {
      final r = await resolver.resolve(
        const OcrReading(
          title: 'Rhystic Study',
          setCode: 'wot',
          collectorNumber: '25',
          language: CardLanguage.it,
        ),
      );
      expect(r.best, DemoData.rhysticStudy);
      // La lingua fisica resta quella letta.
      expect(r.reading.language, CardLanguage.it);
    },
  );

  test('solo titolo (cornice vecchia): ricerca fuzzy del nome', () async {
    final r = await resolver.resolve(const OcrReading(title: 'Rhystic Studv'));
    expect(r.best?.oracleName, 'Rhystic Study');
    expect(r.candidates, hasLength(3));
    expect(r.confidence, 0.7);
  });

  test('titolo + numero (8th–M14): il numero sceglie la stampa', () async {
    final r = await resolver.resolve(
      const OcrParser().parseText(
        'Rhystic Study\nEnchantment\n'
        '™ & © 2000 Wizards of the Coast, Inc. 45/143',
      ),
    );
    expect(r.best, DemoData.rhysticStudyPcy);
    expect(r.confidence, 0.8);
  });

  test('nome stampato in italiano', () async {
    final r = await resolver.resolve(
      const OcrReading(title: 'Fulmine', language: CardLanguage.it),
    );
    expect(r.best, DemoData.lightningBoltIt);
  });

  test('titolo e numero in contrasto: vince il titolo', () async {
    final r = await resolver.resolve(
      const OcrReading(
        title: 'Rhystic Study',
        setCode: 'cmm',
        collectorNumber: '81',
      ),
    );
    expect(r.best?.oracleName, 'Rhystic Study');
    expect(r.candidates.last, DemoData.cyclonicRift);
    expect(r.confidence, 0.6);
  });

  test(
    'set + numero noti ma titolo sconosciuto: resta la stampa del set',
    () async {
      final r = await resolver.resolve(
        const OcrReading(
          title: 'Qwxzv Blorp',
          setCode: 'cmm',
          collectorNumber: '81',
        ),
      );
      expect(r.best, DemoData.cyclonicRift);
      expect(r.confidence, 0.6);
    },
  );

  test('niente di riconoscibile: nessuna stampa', () async {
    final r = await resolver.resolve(const OcrReading(title: 'Qwxzv Blorp'));
    expect(r.best, isNull);
    expect(r.candidates, isEmpty);
    expect(r.confidence, 0);
  });

  test('errori del catalogo: nessuna eccezione, carta non risolta', () async {
    final r = await CardResolver(_BrokenCatalog()).resolve(
      const OcrReading(
        title: 'Rhystic Study',
        setCode: 'wot',
        collectorNumber: '25',
      ),
    );
    expect(r.best, isNull);
  });

  test('candidate senza duplicati e limitate', () async {
    final r = await CardResolver(FakeCatalogRepository(), maxCandidates: 2)
        .resolve(
          const OcrReading(
            title: 'Rhystic Study',
            setCode: 'pcy',
            collectorNumber: '45',
          ),
        );
    expect(r.candidates, [DemoData.rhysticStudyPcy, DemoData.rhysticStudy]);
  });

  test('varianti del set code: prima quella letta', () async {
    final variants = await CardResolver(_NoSetsCatalog())
        .setCodeVariants('W0T');
    expect(variants.first, 'w0t');
    expect(variants, contains('wot'));
  });

  test(
    'riga sbagliata presa per titolo: la ricerca fuzzy non batte set+numero',
    () async {
      final r = await CardResolver(_LooseNamesCatalog()).resolve(
        const OcrReading(
          title: 'Destroy target permanent',
          setCode: 'cmm',
          collectorNumber: '280',
        ),
      );
      expect(r.best, DemoData.beastWithin);
      expect(r.confidence, 0.6);
    },
  );

  test(
    'titolo rumoroso della stessa carta: set+numero confermati dal nome',
    () async {
      final r = await resolver.resolve(
        const OcrReading(
          title: 'Rhvstlc Stuoy',
          setCode: 'wot',
          collectorNumber: '25',
        ),
      );
      expect(r.best, DemoData.rhysticStudy);
      expect(r.confidence, 0.9);
    },
  );

  group('cache e prefetch', () {
    const full = OcrReading(
      title: 'Rhystic Study',
      setCode: 'wot',
      collectorNumber: '25',
      language: CardLanguage.en,
    );

    test('la stessa lettura non interroga di nuovo il catalogo', () async {
      final catalog = _CountingCatalog();
      final r = CardResolver(catalog, clock: () => clock);
      final first = await r.resolve(full);
      final calls = (catalog.bySet, catalog.prints, catalog.setsCalls);
      final second = await r.resolve(full);
      expect(second.best, first.best);
      expect(second.candidates, first.candidates);
      expect((catalog.bySet, catalog.prints, catalog.setsCalls), calls);
    });

    test('titolo con rumore diverso: suggerimento in cache per titolo, '
        'stampe in cache per nome', () async {
      final catalog = _CountingCatalog();
      final r = CardResolver(catalog, clock: () => clock);
      await r.resolve(const OcrReading(title: 'Rhystic Study'));
      final prints = catalog.prints;
      await r.resolve(const OcrReading(title: 'Rhystic Study'));
      expect(catalog.suggest, 1);
      final noisy = await r.resolve(const OcrReading(title: 'Rhystic Studv'));
      expect(noisy.best?.oracleName, 'Rhystic Study');
      expect(catalog.suggest, 2);
      expect(catalog.prints, prints);
    });

    test(
      'prefetch: la risoluzione dopo l\'accettazione è già pronta',
      () async {
        final catalog = _CountingCatalog();
        final r = CardResolver(catalog, clock: () => clock)..prefetch(full);
        await pumpEventQueue();
        final calls = catalog.bySet + catalog.prints;
        expect(calls, greaterThan(0));
        final card = await r.resolve(full);
        expect(card.best, DemoData.rhysticStudy);
        expect(catalog.bySet + catalog.prints, calls);
      },
    );

    test('richieste in corso condivise (prefetch + resolve insieme)', () async {
      final catalog = _CountingCatalog();
      final r = CardResolver(catalog, clock: () => clock)..prefetch(full);
      await r.resolve(full);
      await pumpEventQueue();
      final once = catalog.bySet;
      expect(once, lessThanOrEqualTo(2)); // localizzata + senza lingua
    });

    test('un errore del catalogo non resta in cache', () async {
      final catalog = _CountingCatalog()..fail = true;
      final r = CardResolver(catalog, clock: () => clock);
      const noTitle = OcrReading(setCode: 'wot', collectorNumber: '25');
      final failed = await r.resolve(noTitle);
      expect(failed.best, isNull);
      final retried = await r.resolve(noTitle);
      expect(retried.best, DemoData.rhysticStudy);
    });

    test('warmUp carica elenco dei set e indice dei nomi', () async {
      final catalog = _CountingCatalog();
      final r = CardResolver(catalog, clock: () => clock);
      await r.warmUp();
      expect(catalog.setsCalls, 1);
      expect(catalog.suggest, 1);
      await r.resolve(full);
      expect(catalog.setsCalls, 1);
    });

    test('warmUp con il catalogo rotto non lancia', () async {
      await CardResolver(_BrokenCatalog()).warmUp();
    });
  });

  group('prova delle carte vere', () {
    test('isKnownSet: falso finché l\'elenco dei set non è caricato, poi '
        'anche con le confusioni OCR', () async {
      expect(resolver.isKnownSet('wot'), isFalse);
      await resolver.warmUp();
      expect(resolver.isKnownSet('WOT'), isTrue);
      expect(resolver.isKnownSet('W0T'), isTrue);
      expect(resolver.isKnownSet('xyz'), isFalse);
    });

    test(
      'isKnownSet senza elenco dei set: falso, e lo ricarica dopo 30 s',
      () async {
        var now = DemoData.now;
        final catalog = _NoSetsCatalog();
        final r = CardResolver(catalog, clock: () => now);
        await r.warmUp();
        expect(r.isKnownSet('wot'), isFalse);
        now = now.add(const Duration(seconds: 31));
        expect(r.isKnownSet('wot'), isFalse);
        await pumpEventQueue();
        expect(r.isKnownSet('wot'), isFalse);
      },
    );

    test('titolo verificato: solo le stampe di quel nome, nessuna ricerca '
        'per nome né set+numero', () async {
      final catalog = _CountingCatalog();
      final r = CardResolver(catalog, clock: () => clock);
      final card = await r.resolve(
        const OcrReading(
          title: 'Rhystic Studv',
          setCode: 'xyz',
          collectorNumber: '9',
        ),
        verifiedName: 'Rhystic Study',
      );
      expect(card.best?.oracleName, 'Rhystic Study');
      expect(catalog.suggest, 0);
      expect(catalog.bySet, 0);
      expect(catalog.prints, greaterThan(0));
    });
  });

  group('LocalTitleVerifier', () {
    test('primo frame: verifica avviata; poi il nome; i titoli sconosciuti '
        'si ricontrollano dopo 2 s', () async {
      var now = DemoData.now;
      final verifier = LocalTitleVerifier(
        FakeCatalogRepository(),
        clock: () => now,
      );
      expect(verifier.verified('Rhystic Study'), isNull);
      await pumpEventQueue();
      expect(verifier.verified('Rhystic Study'), 'Rhystic Study');
      expect(verifier.verified('Crunchy Oats'), isNull);
      await pumpEventQueue();
      expect(verifier.verified('Crunchy Oats'), isNull);
      expect(verifier.checks, 2);
      now = now.add(const Duration(seconds: 3));
      expect(verifier.verified('Crunchy Oats'), isNull);
      await pumpEventQueue();
      expect(verifier.checks, 3);
      expect(await verifier.check('Rhystic Study'), 'Rhystic Study');
      expect(verifier.checks, 3);
    });

    test('indice locale non ancora pronto: il titolo si riconosce al '
        'controllo dopo 2 s; un errore vale "nessun match"', () async {
      var now = DemoData.now;
      final catalog = _LateIndexCatalog();
      final verifier = LocalTitleVerifier(catalog, clock: () => now);
      expect(verifier.verified('Rhystic Study'), isNull);
      await pumpEventQueue();
      catalog.ready = true;
      expect(verifier.verified('Rhystic Study'), isNull);
      now = now.add(const Duration(seconds: 2));
      expect(verifier.verified('Rhystic Study'), isNull);
      await pumpEventQueue();
      expect(verifier.verified('Rhystic Study'), 'Rhystic Study');
      catalog.fail = true;
      expect(await verifier.check('Sol Ring'), isNull);
    });

    test('check di un titolo non in cache (anche con la verifica già in '
        'corso) finisce: prima restava in attesa per sempre', () async {
      final verifier = LocalTitleVerifier(FakeCatalogRepository());
      expect(verifier.verified('Sol Ring'), isNull);
      await expectLater(
        verifier.check('Sol Ring').timeout(const Duration(seconds: 1)),
        completion('Sol Ring'),
      );
      await expectLater(
        verifier.check('Shock').timeout(const Duration(seconds: 1)),
        completion('Shock'),
      );
    });

    test('la cache dei titoli ha un limite', () async {
      final verifier = LocalTitleVerifier(
        FakeCatalogRepository(),
        cacheSize: 3,
      );
      for (final t in ['Rhystic Study', 'Sol Ring', 'Shock', 'Lava Spike']) {
        await verifier.check(t);
      }
      expect(verifier.checks, 4);
      await verifier.check('Lava Spike');
      expect(verifier.checks, 4);
      // La più vecchia è uscita dalla cache: si ricontrolla.
      await verifier.check('Rhystic Study');
      expect(verifier.checks, 5);
    });

    test('al più maxInFlight verifiche insieme', () async {
      final verifier = LocalTitleVerifier(
        FakeCatalogRepository(),
        maxInFlight: 2,
      );
      for (final t in ['Aaa Bbb', 'Ccc Ddd', 'Eee Fff', 'Ggg Hhh']) {
        verifier.verified(t);
      }
      expect(verifier.checks, 2);
      await pumpEventQueue();
    });
  });
}

/// Indice locale dei nomi che diventa pronto (o dà errore) a comando.
class _LateIndexCatalog extends FakeCatalogRepository {
  bool ready = false;
  bool fail = false;

  @override
  Future<String?> localCardName(String title) async {
    if (fail) throw StateError('db');
    return ready ? super.localCardName(title) : null;
  }
}
