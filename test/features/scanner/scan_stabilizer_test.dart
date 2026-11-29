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
    s = ScanStabilizer(
      requiredAgreeingFrames: 3,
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

  test('cooldown: tra due accettazioni passa il tempo minimo', () {
    s = ScanStabilizer(
      requiredAgreeingFrames: 2,
      releaseFrames: 1,
      cooldown: const Duration(seconds: 2),
    );
    expect(s.add(_rhystic, t), isNull);
    expect(
      s.add(_rhystic, t.add(const Duration(milliseconds: 100))),
      isNotNull,
    );
    // Carta diversa subito dopo: concorde ma ancora in cooldown.
    expect(s.add(_tithe, t.add(const Duration(milliseconds: 200))), isNull);
    expect(s.add(_tithe, t.add(const Duration(milliseconds: 300))), isNull);
    expect(s.add(_tithe, t.add(const Duration(milliseconds: 1500))), isNull);
    expect(
      s.add(_tithe, t.add(const Duration(milliseconds: 2200)))?.title,
      'Smothering Tithe',
    );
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
}
