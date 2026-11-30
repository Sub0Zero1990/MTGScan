import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/features/scanner/application/ocr_frame.dart';
import 'package:mtg_scanner/features/scanner/application/ocr_parser.dart';

import 'fixtures/ocr_fixtures.dart';

void main() {
  const parser = OcrParser();

  test('le fixture OCR sono almeno 20', () {
    expect(kOcrFixtures.length, greaterThanOrEqualTo(20));
  });

  group('fixture OCR realistiche', () {
    for (final f in kOcrFixtures) {
      test(f.description, () {
        final r = parser.parseText(f.text);
        expect(r.title, f.title, reason: 'titolo');
        expect(r.setCode, f.setCode, reason: 'set');
        expect(r.collectorNumber, f.number, reason: 'numero');
        expect(r.language, f.language, reason: 'lingua');
        expect(r.foilHint, f.foil, reason: 'foil');
      });
    }
  });

  group('OcrFrame con posizioni', () {
    test('le righe sono ordinate dall\'alto anche se arrivano mescolate', () {
      const frame = OcrFrame([
        OcrLine('WOT • EN Paul Scott Canavan', top: 610, left: 20),
        OcrLine('Enchantment', top: 330, left: 22),
        OcrLine('023/271 R', top: 590, left: 20),
        OcrLine('Rhystic Study', top: 30, left: 24),
      ]);
      final r = parser.parse(frame);
      expect(r.title, 'Rhystic Study');
      expect(r.setCode, 'wot');
      expect(r.collectorNumber, '23');
      expect(r.rawText.split('\n').first, 'Rhystic Study');
    });

    test('a parità di altezza conta la posizione orizzontale', () {
      const frame = OcrFrame([
        OcrLine('WOT • EN', top: 600, left: 80),
        OcrLine('023/271 R', top: 600, left: 10),
      ]);
      expect(frame.orderedTexts(), ['023/271 R', 'WOT • EN']);
    });

    test('senza posizioni conta l\'ordine e i \\n interni', () {
      const frame = OcrFrame([OcrLine('Sol Ring\n410/436 U'), OcrLine('')]);
      expect(frame.orderedTexts(), ['Sol Ring', '410/436 U']);
      expect(frame.isEmpty, isFalse);
      expect(OcrFrame.empty.isEmpty, isTrue);
    });
  });

  group('helper', () {
    test('collectorNumberFromToken', () {
      expect(OcrParser.collectorNumberFromToken('023'), '23');
      expect(OcrParser.collectorNumberFromToken('0023'), '23');
      expect(OcrParser.collectorNumberFromToken('0'), '0');
      expect(OcrParser.collectorNumberFromToken('O23/271'), '23');
      expect(OcrParser.collectorNumberFromToken('1B9'), '189');
      expect(OcrParser.collectorNumberFromToken('45s'), '45s');
      expect(OcrParser.collectorNumberFromToken('3/3'), isNull);
      expect(OcrParser.collectorNumberFromToken('SOS'), isNull);
      expect(OcrParser.collectorNumberFromToken('12345'), isNull);
      expect(OcrParser.collectorNumberFromToken('R'), isNull);
    });

    test('set piccoli: frazioni con numero a zeri iniziali (non F/C)', () {
      // Signature Spellbook, From the Vault (cornice M15): "001/008".
      expect(OcrParser.collectorNumberFromToken('001/008'), '1');
      expect(OcrParser.collectorNumberFromToken('07/15'), '7');
      // Forza/costituzione non hanno zeri iniziali.
      expect(OcrParser.collectorNumberFromToken('0/4'), isNull);
      expect(OcrParser.collectorNumberFromToken('2/2'), isNull);
      final r = const OcrParser().parseText(
        'Jace, the Mind Sculptor 2UU\n'
        'Legendary Planeswalker — Jace\n'
        '001/008 M\n'
        'SS1 • EN Jason Chan',
      );
      expect(r.setCode, 'ss1');
      expect(r.collectorNumber, '1');
      expect(r.title, 'Jace, the Mind Sculptor');
    });

    test('punto o trattino al posto del pallino: solo in maiuscolo, come '
        'sulle carte (niente indirizzi web e frasi senza spazio)', () {
      const parser = OcrParser();
      for (final (text, set, lang) in [
        ('023/271 R\nCMM.EN Svetlin Velinov', 'cmm', CardLanguage.en),
        ('023/271 R\nWOT - EN', 'wot', CardLanguage.en),
        ('023/271 R\nCLB.lT', 'clb', CardLanguage.it),
        ('023/271 R\ndmr • en', 'dmr', CardLanguage.en),
      ]) {
        final r = parser.parseText(text);
        expect((r.setCode, r.language), (set, lang), reason: text);
      }
      for (final text in [
        'Iscrizioni: 187 posti su clb.it',
        'In 1914 they went to war.It ended',
        '12 euro sul sito wot.de',
        'Numero 25\nwot - en',
      ]) {
        final r = parser.parseText(text);
        expect(r.setCode, isNull, reason: text);
      }
    });

    test('languageFromToken', () {
      expect(OcrParser.languageFromToken('EN'), CardLanguage.en);
      expect(OcrParser.languageFromToken('1T'), CardLanguage.it);
      expect(OcrParser.languageFromToken('lt'), CardLanguage.it);
      expect(OcrParser.languageFromToken('SP'), CardLanguage.es);
      expect(OcrParser.languageFromToken('ES'), CardLanguage.es);
      expect(OcrParser.languageFromToken('K0'), CardLanguage.ko);
      expect(OcrParser.languageFromToken('CS'), CardLanguage.zhs);
      expect(OcrParser.languageFromToken('XX'), isNull);
      expect(OcrParser.languageFromToken('ENG'), isNull);
    });

    test('cleanTitle scarta righe del tipo, regole e copyright', () {
      expect(OcrParser.cleanTitle('Legendary Creature — Elf'), isNull);
      expect(OcrParser.cleanTitle('Incantesimo'), isNull);
      expect(OcrParser.cleanTitle('Flying'), isNull);
      expect(OcrParser.cleanTitle('Draw a card.'), isNull);
      expect(OcrParser.cleanTitle('™ & © 2023 Wizards of the Coast'), isNull);
      expect(OcrParser.cleanTitle('Illus. Rebecca Guay'), isNull);
      expect(OcrParser.cleanTitle('Fire // Ice'), 'Fire // Ice');
      expect(OcrParser.cleanTitle('Rhy5tic Study 2U'), 'Rhystic Study');
      expect(OcrParser.cleanTitle('0blivion Ring 2W'), 'Oblivion Ring');
      expect(OcrParser.cleanTitle('Lightning Bo1t'), 'Lightning Bolt');
    });

    test('normalizeLine separa pallini e stelle, compatta le barre', () {
      expect(OcrParser.normalizeLine('WOT•EN'), 'WOT • EN');
      expect(OcrParser.normalizeLine('WOT☆EN'), 'WOT ★ EN');
      expect(OcrParser.normalizeLine('023 /  271  R'), '023/271 R');
      expect(OcrParser.normalizeLine('Fire//Ice'), 'Fire // Ice');
    });
  });
}
