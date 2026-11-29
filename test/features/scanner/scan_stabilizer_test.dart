import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/features/scanner/application/scan_stabilizer.dart';

const _rhystic = OcrReading(
  title: 'Rhystic Study',
  setCode: 'wot',
  collectorNumber: '23',
  language: CardLanguage.en,
);
const _tithe = OcrReading(
  title: 'Smothering Tithe',
  setCode: 'rna',
  collectorNumber: '22',
  language: CardLanguage.en,
);
const _empty = OcrReading();

void main() {
  late DateTime t;
  late ScanStabilizer s;

  /// Un frame ogni 300 ms.
  OcrReading? feed(OcrReading r) {
    t = t.add(const Duration(milliseconds: 300));
    return s.add(r, t);
  }

  setUp(() {
    t = DateTime(2026, 11, 20, 18);
    // Parametri "classici" (una carta, nessuna scorciatoia per le letture
    // forti, nessun frame mancante tollerato): i comportamenti multi-carta
    // con i valori di default sono nel gruppo "più carte".
    s = ScanStabilizer(
      requiredAgreeingFrames: 3,
      strongAgreeingFrames: 3,
      missTolerance: 0,
      releaseFrames: 2,
      cooldown: const Duration(milliseconds: 500),
    );
  });

  test('accetta dopo N frame concordi, non prima', () {
    expect(feed(_rhystic), isNull);
    expect(feed(_rhystic), isNull);
    final accepted = feed(_rhystic);
    expect(accepted, isNotNull);
    expect(accepted!.title, 'Rhystic Study');
    expect(accepted.collectorNumber, '23');
  });

  test('un frame diverso nel mezzo azzera la sequenza', () {
    feed(_rhystic);
    feed(_rhystic);
    feed(_tithe);
    expect(feed(_rhystic), isNull);
    expect(feed(_rhystic), isNull);
    expect(feed(_rhystic), isNotNull);
  });

  test('la stessa carta tenuta ferma non viene accettata due volte', () {
    for (var i = 0; i < 3; i++) {
      feed(_rhystic);
    }
    for (var i = 0; i < 20; i++) {
      expect(feed(_rhystic), isNull, reason: 'frame $i');
    }
  });

  test('un solo frame vuoto (OCR fallito) non sblocca la carta', () {
    for (var i = 0; i < 3; i++) {
      feed(_rhystic);
    }
    feed(_empty);
    for (var i = 0; i < 5; i++) {
      expect(feed(_rhystic), isNull);
    }
    // Il frame vuoto isolato è stato "riassorbito".
    feed(_empty);
    for (var i = 0; i < 5; i++) {
      expect(feed(_rhystic), isNull);
    }
  });

  test(
    'seconda copia: dopo un cambio di frame la stessa carta si riaccetta',
    () {
      for (var i = 0; i < 3; i++) {
        feed(_rhystic);
      }
      expect(s.locked, isNotNull);
      feed(_empty);
      feed(_empty);
      expect(s.locked, isNull);
      expect(feed(_rhystic), isNull);
      expect(feed(_rhystic), isNull);
      expect(feed(_rhystic), isNotNull);
    },
  );

  test(
    'una carta diversa è un cambio: viene accettata subito dopo N frame',
    () {
      for (var i = 0; i < 3; i++) {
        feed(_rhystic);
      }
      expect(feed(_tithe), isNull);
      expect(feed(_tithe), isNull);
      final accepted = feed(_tithe);
      expect(accepted?.title, 'Smothering Tithe');
      expect(s.locked?.title, 'Smothering Tithe');
    },
  );

  test('cooldown per carta: la stessa carta non si riaccetta subito', () {
    s = ScanStabilizer(
      requiredAgreeingFrames: 2,
      strongAgreeingFrames: 2,
      releaseFrames: 1,
      missTolerance: 0,
      cooldown: const Duration(seconds: 2),
    );
    Duration ms(int v) => Duration(milliseconds: v);
    expect(s.add(_rhystic, t), isNull);
    expect(s.add(_rhystic, t.add(ms(100))), isNotNull);
    // Una carta diversa non aspetta il cooldown dell'altra.
    expect(s.add(_tithe, t.add(ms(200))), isNull);
    expect(s.add(_tithe, t.add(ms(300)))?.title, 'Smothering Tithe');
    // La prima, sbloccata (non più vista), torna subito: ancora in cooldown.
    expect(s.add(_rhystic, t.add(ms(400))), isNull);
    expect(s.add(_rhystic, t.add(ms(500))), isNull);
    expect(s.add(_rhystic, t.add(ms(1500))), isNull);
    expect(s.add(_rhystic, t.add(ms(2200)))?.title, 'Rhystic Study');
  });

  test('frame vuoti non accumulano niente', () {
    for (var i = 0; i < 10; i++) {
      expect(feed(_empty), isNull);
    }
    // Solo set senza numero o solo numero: lettura vuota.
    expect(
      ScanStabilizer.isEmptyReading(const OcrReading(setCode: 'wot')),
      isTrue,
    );
    expect(
      ScanStabilizer.isEmptyReading(const OcrReading(collectorNumber: '23')),
      isTrue,
    );
    expect(
      ScanStabilizer.isEmptyReading(const OcrReading(title: 'Sol Ring')),
      isFalse,
    );
  });

  test('titoli con piccoli errori OCR concordano', () {
    const a = OcrReading(title: 'Rhystic Study');
    const b = OcrReading(title: 'Rhystic Studv');
    const c = OcrReading(title: 'Rhvstic Studv');
    expect(feed(a), isNull);
    expect(feed(b), isNull);
    expect(feed(c), isNotNull);
  });

  test('fonde i frame: titolo da uno, set e numero dagli altri', () {
    const titleOnly = OcrReading(title: 'Rhystic Study');
    const full = OcrReading(
      title: 'Rhystic Study',
      setCode: 'wot',
      collectorNumber: '23',
      language: CardLanguage.it,
      foilHint: true,
    );
    const noisyTitle = OcrReading(
      title: 'Rhystic Studv',
      setCode: 'wot',
      collectorNumber: '23',
      language: CardLanguage.it,
      foilHint: true,
    );
    final merged = ScanStabilizer.merge([titleOnly, full, noisyTitle, full]);
    expect(merged.title, 'Rhystic Study');
    expect(merged.setCode, 'wot');
    expect(merged.collectorNumber, '23');
    expect(merged.language, CardLanguage.it);
    expect(merged.foilHint, isTrue);
  });

  test('sameCard: set+numero prevale, poi titolo, altrimenti sconosciuto', () {
    expect(ScanStabilizer.sameCard(_rhystic, _rhystic), isTrue);
    expect(ScanStabilizer.sameCard(_rhystic, _tithe), isFalse);
    expect(
      ScanStabilizer.sameCard(
        _rhystic,
        const OcrReading(title: 'Rhystic Study'),
      ),
      isTrue,
    );
    expect(
      ScanStabilizer.sameCard(
        const OcrReading(title: 'Rhystic Study'),
        const OcrReading(setCode: 'wot', collectorNumber: '23'),
      ),
      isNull,
    );
  });

  test('una lettura non confrontabile non sblocca la carta bloccata', () {
    for (var i = 0; i < 3; i++) {
      feed(const OcrReading(title: 'Rhystic Study'));
    }
    for (var i = 0; i < 5; i++) {
      expect(
        feed(const OcrReading(setCode: 'wot', collectorNumber: '23')),
        isNull,
      );
    }
  });

  test('reset dimentica blocco e cooldown', () {
    for (var i = 0; i < 3; i++) {
      feed(_rhystic);
    }
    s.reset();
    expect(s.locked, isNull);
    feed(_rhystic);
    feed(_rhystic);
    expect(feed(_rhystic), isNotNull);
  });

  test('restart (riavvio fotocamera) mantiene la carta bloccata', () {
    for (var i = 0; i < 3; i++) {
      feed(_rhystic);
    }
    s.restart();
    expect(s.locked, isNotNull);
    for (var i = 0; i < 6; i++) {
      expect(feed(_rhystic), isNull);
    }
  });

  test('release: la carta scartata dal chiamante si riaccetta', () {
    for (var i = 0; i < 3; i++) {
      feed(_rhystic);
    }
    s.release();
    feed(_rhystic);
    feed(_rhystic);
    expect(feed(_rhystic), isNotNull);
  });

  test('la sequenza non mescola carte diverse lette a metà', () {
    const titleOnly = OcrReading(title: 'Rhystic Study');
    const titheNumber = OcrReading(
      title: 'Rhystic Study',
      setCode: 'rna',
      collectorNumber: '22',
    );
    feed(_rhystic); // wot 23
    feed(titleOnly); // compatibile con entrambe
    // Stesso titolo ma set+numero diversi dal primo frame: si ricomincia.
    expect(feed(titheNumber), isNull);
    expect(feed(titheNumber), isNull);
    expect(feed(titheNumber)?.setCode, 'rna');
  });

  test('levenshtein', () {
    expect(ScanStabilizer.levenshtein('kitten', 'sitting'), 3);
    expect(ScanStabilizer.levenshtein('', 'abc'), 3);
    expect(ScanStabilizer.levenshtein('abc', 'abc'), 0);
  });

  group('più carte (parametri di default)', () {
    const beast = OcrReading(
      title: 'Beast Within',
      setCode: 'cmm',
      collectorNumber: '280',
    );
    const boltTitle = OcrReading(title: 'Fulmine');

    late ScanStabilizer m;
    setUp(() => m = ScanStabilizer());

    List<String?> frame(List<OcrReading> readings, {int view = 0}) {
      t = t.add(const Duration(milliseconds: 150));
      return [
        for (final a in m.addFrame(readings, t, view: view)) a.reading.title,
      ];
    }

    test('lettura forte (titolo + set + numero): bastano 2 frame', () {
      expect(frame([_rhystic]), isEmpty);
      expect(frame([_rhystic]), ['Rhystic Study']);
    });

    test('lettura debole (solo titolo): servono 3 frame', () {
      expect(frame([boltTitle]), isEmpty);
      expect(frame([boltTitle]), isEmpty);
      expect(frame([boltTitle]), ['Fulmine']);
    });

    test('carte nello stesso frame: accettate insieme, senza cooldown '
        'tra carte diverse', () {
      expect(frame([_rhystic, _tithe, beast]), isEmpty);
      // Nell'ordine in cui sono state viste la prima volta.
      expect(frame([_tithe, _rhystic, beast]), [
        'Rhystic Study',
        'Smothering Tithe',
        'Beast Within',
      ]);
      expect(m.lockedCards, hasLength(3));
    });

    test('carte che entrano in momenti diversi', () {
      expect(frame([_rhystic]), isEmpty);
      expect(frame([_rhystic, _tithe]), ['Rhystic Study']);
      expect(frame([_rhystic, _tithe]), ['Smothering Tithe']);
      expect(frame([_rhystic, _tithe, boltTitle]), isEmpty);
      expect(frame([_rhystic, _tithe, boltTitle]), isEmpty);
      expect(frame([_rhystic, _tithe, boltTitle]), ['Fulmine']);
      // Restano inquadrate: nessun doppione.
      for (var i = 0; i < 20; i++) {
        expect(frame([_tithe, boltTitle, _rhystic]), isEmpty);
      }
    });

    test('una carta tolta viene sbloccata, le altre restano bloccate', () {
      frame([_rhystic, _tithe]);
      frame([_rhystic, _tithe]);
      expect(m.lockedCards, hasLength(2));
      for (var i = 0; i < 3; i++) {
        expect(frame([_tithe]), isEmpty);
      }
      expect(m.lockedCards.map((r) => r.title), ['Smothering Tithe']);
      // Rimessa dopo il cooldown: è un'altra copia.
      t = t.add(const Duration(seconds: 2));
      frame([_tithe, _rhystic]);
      expect(frame([_tithe, _rhystic]), ['Rhystic Study']);
    });

    test('un frame in cui una carta non viene letta non la azzera', () {
      expect(frame([boltTitle, _rhystic]), isEmpty);
      expect(frame([_rhystic]), ['Rhystic Study']);
      expect(frame([boltTitle, _rhystic]), isEmpty);
      expect(frame([boltTitle, _rhystic]), ['Fulmine']);
    });

    test('due frame di fila senza la carta azzerano la sequenza', () {
      frame([boltTitle]);
      frame([boltTitle]);
      frame(const []);
      frame(const []);
      expect(frame([boltTitle]), isEmpty);
    });

    test('due copie insieme: due accettazioni', () {
      frame([_rhystic, _rhystic]);
      expect(frame([_rhystic, _rhystic]), ['Rhystic Study', 'Rhystic Study']);
      expect(m.lockedCards, hasLength(2));
      for (var i = 0; i < 10; i++) {
        expect(frame([_rhystic, _rhystic]), isEmpty);
      }
    });

    test('seconda copia aggiunta mentre la prima resta inquadrata', () {
      frame([_rhystic]);
      expect(frame([_rhystic]), hasLength(1));
      frame([_rhystic, _rhystic]);
      frame([_rhystic, _rhystic]);
      expect(frame([_rhystic, _rhystic]), ['Rhystic Study']);
      // Una copia tolta e poi rimessa: di nuovo una in più.
      for (var i = 0; i < 3; i++) {
        frame([_rhystic]);
      }
      expect(m.lockedCards, hasLength(1));
      frame([_rhystic, _rhystic]);
      frame([_rhystic, _rhystic]);
      expect(frame([_rhystic, _rhystic]), hasLength(1));
    });

    test('un frame con un\'altra rotazione non conta come assenza', () {
      frame([_rhystic]);
      frame([_rhystic]);
      for (var i = 0; i < 10; i++) {
        // Rotazione di prova: nessuna carta letta.
        frame(const [], view: 90);
        expect(m.lockedCards, hasLength(1));
      }
      // Assente nella sua vista: sbloccata.
      for (var i = 0; i < 3; i++) {
        frame(const []);
      }
      expect(m.lockedCards, isEmpty);
    });

    test('carta letta in una rotazione diversa: stessa traccia', () {
      frame([_rhystic]);
      expect(frame([_rhystic], view: 90), ['Rhystic Study']);
      for (var i = 0; i < 6; i++) {
        expect(frame([_rhystic], view: i.isEven ? 0 : 90), isEmpty);
      }
    });

    test('release di una sola carta del frame', () {
      frame([_rhystic, _tithe]);
      final accepted = m.addFrame([_rhystic, _tithe], t);
      expect(accepted, hasLength(2));
      m.release(accepted.first.reading);
      expect(m.lockedCards.map((r) => r.title), ['Smothering Tithe']);
      frame([_rhystic, _tithe]);
      expect(frame([_rhystic, _tithe]), ['Rhystic Study']);
    });

    test('primo avvistamento e frame concordi nell\'accettazione', () {
      final start = t;
      m.addFrame([boltTitle], start);
      m.addFrame([boltTitle], start.add(const Duration(milliseconds: 200)));
      final a = m.addFrame([
        boltTitle,
      ], start.add(const Duration(milliseconds: 400))).single;
      expect(a.firstSeenAt, start);
      expect(a.frames, 3);
    });

    group('lettura sbagliata di una carta che resta inquadrata', () {
      const misreadNumber = OcrReading(
        title: 'Rhystic Study',
        setCode: 'wot',
        collectorNumber: '28',
        language: CardLanguage.en,
      );
      const misreadTitle = OcrReading(title: 'Rhvstlc Sludv');

      test('numero letto male per molti frame: nessun doppione', () {
        frame([_rhystic, _tithe]);
        expect(frame([_rhystic, _tithe]), hasLength(2));
        for (var i = 0; i < 6; i++) {
          expect(frame([misreadNumber, _tithe]), isEmpty, reason: 'frame $i');
        }
        expect(m.lockedCards, hasLength(2));
        // Di nuovo letta bene: ancora la stessa copia.
        for (var i = 0; i < 4; i++) {
          expect(frame([_rhystic, _tithe]), isEmpty);
        }
        expect(m.lockedCards, hasLength(2));
      });

      test(
        'titolo molto rumoroso senza riga collezionista: nessun doppione',
        () {
          frame([_rhystic]);
          expect(frame([_rhystic]), hasLength(1));
          for (var i = 0; i < 6; i++) {
            expect(frame([misreadTitle]), isEmpty, reason: 'frame $i');
          }
          expect(frame([_rhystic]), isEmpty);
        },
      );

      test('carta diversa con titolo simile al posto di quella bloccata: '
          'accettata dopo un po\'', () {
        const blast = OcrReading(title: 'Lightning Blast');
        const bolt = OcrReading(title: 'Lightning Bolt');
        frame([bolt]);
        frame([bolt]);
        expect(frame([bolt]), ['Lightning Bolt']);
        final got = <String?>[];
        for (var i = 0; i < 20; i++) {
          got.addAll(frame([blast]));
        }
        expect(got, ['Lightning Blast']);
      });

      test('due stampe diverse dello stesso set con lo stesso nome, insieme: '
          'due carte', () {
        const forest1 = OcrReading(
          title: 'Forest',
          setCode: 'dmu',
          collectorNumber: '277',
        );
        const forest2 = OcrReading(
          title: 'Forest',
          setCode: 'dmu',
          collectorNumber: '278',
        );
        frame([forest1]);
        expect(frame([forest1]), ['Forest']);
        frame([forest1, forest2]);
        expect(frame([forest1, forest2]), ['Forest']);
        expect(m.lockedCards, hasLength(2));
      });
    });

    test('stesso nome, stampe diverse, una letta solo per titolo: nessuna '
        'copia in più dell\'altra', () {
      const forestA = OcrReading(
        title: 'Forest',
        setCode: 'dmu',
        collectorNumber: '277',
      );
      const forestB = OcrReading(
        title: 'Forest',
        setCode: 'm21',
        collectorNumber: '274',
      );
      const forestTitle = OcrReading(title: 'Forest');
      frame([forestA, forestB]);
      frame([forestA, forestB]);
      expect(m.lockedCards, hasLength(2));
      // La lettura solo titolo (di B) non deve diventare una seconda copia
      // di A, né sbloccare B.
      for (var i = 0; i < 8; i++) {
        expect(frame([forestA, forestTitle]), isEmpty, reason: 'frame $i');
      }
      expect(m.lockedCards.map((r) => r.setCode).toList()..sort(), [
        'dmu',
        'm21',
      ]);
      // Di nuovo letta per intero: ancora nessun doppione.
      for (var i = 0; i < 4; i++) {
        expect(frame([forestA, forestB]), isEmpty);
      }
    });
  });
}
