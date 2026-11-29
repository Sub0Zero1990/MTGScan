import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/features/decks/domain/deck_text_parser.dart';

void main() {
  const parser = DeckTextParser();

  DeckEntryDraft only(String text) {
    final r = parser.parse(text);
    expect(r.entries, hasLength(1), reason: r.toString());
    return r.entries.single;
  }

  group('DeckTextParser – righe', () {
    test('1. quantità semplice', () {
      final e = only('4 Lightning Bolt');
      expect(e.cardName, 'Lightning Bolt');
      expect(e.quantity, 4);
      expect(e.section, DeckSection.mainboard);
    });

    test('2. quantità "1x", "1 x", "x1" e "Nome x2"', () {
      expect(only('1x Sol Ring').quantity, 1);
      expect(only('3 x Counterspell').quantity, 3);
      expect(only('x2 Arcane Signet').quantity, 2);
      final t = only('Brainstorm x4');
      expect(t.cardName, 'Brainstorm');
      expect(t.quantity, 4);
    });

    test('3. senza quantità = 1', () {
      final e = only('Rhystic Study');
      expect(e.quantity, 1);
      expect(e.cardName, 'Rhystic Study');
    });

    test('4. set e collector number (MTGA/Moxfield)', () {
      final e = only("1 Atraxa, Praetors' Voice (CMM) 1");
      expect(e.cardName, "Atraxa, Praetors' Voice");
      expect(e.setCode, 'cmm');
      expect(e.collectorNumber, '1');
    });

    test('5. collector number con lettere, trattini e stella', () {
      expect(only('1 Goblin Guide (PLST) 2XM-127').collectorNumber, '2XM-127');
      expect(only('1 Rhystic Study (WOT) 23★').collectorNumber, '23★');
      expect(only('1 Fire // Ice (MH2) 290a').collectorNumber, '290a');
      final noNumber = only('1 Sol Ring (CMM)');
      expect(noNumber.setCode, 'cmm');
      expect(noNumber.collectorNumber, isNull);
    });

    test('6. marcatori foil *F* ed etched *E*', () {
      final f = only('1 Sol Ring (CMM) 410 *F*');
      expect(f.foil, isTrue);
      expect(f.collectorNumber, '410');
      expect(only('1 Sol Ring (CMM) 410 *E*').foil, isTrue);
      expect(only('1 Sol Ring (CMM) 410').foil, isFalse);
    });

    test('7. carte a più facce: "//" e "/"', () {
      expect(only('1 Fire // Ice').cardName, 'Fire // Ice');
      expect(only('1 Fire/Ice').cardName, 'Fire // Ice');
      expect(
        only('2 Delver of Secrets // Insectile Aberration (ISD) 51').cardName,
        'Delver of Secrets // Insectile Aberration',
      );
    });

    test('8. *CMDR* e categorie Archidekt', () {
      expect(
        only("1x Atraxa, Praetors' Voice (cmm) 1 *CMDR*").section,
        DeckSection.commander,
      );
      final a = only("1x Atraxa, Praetors' Voice (cmm) 1 [Commander{top}]");
      expect(a.section, DeckSection.commander);
      expect(a.setCode, 'cmm');
      expect(
        only('1x Sol Ring (cmm) 410 [Maybeboard{noDeck}{noPrice},Ramp]')
            .section,
        DeckSection.maybeboard,
      );
      expect(only('1x Sol Ring [Ramp]').section, DeckSection.mainboard);
    });

    test('9. prefisso MTGO "SB:"', () {
      final e = only('SB: 2 Pyroblast');
      expect(e.section, DeckSection.sideboard);
      expect(e.quantity, 2);
      expect(e.cardName, 'Pyroblast');
    });
  });

  group('DeckTextParser – liste', () {
    test('10. formato MTGA con sezioni e About', () {
      const text = '''
About
Name Atraxa Superfriends

Commander
1 Atraxa, Praetors' Voice (CMM) 1

Deck
1 Sol Ring (CMM) 410
1 Cyclonic Rift (CMM) 81

Sideboard
1 Swords to Plowshares (CMM) 50

Companion
1 Lurrus of the Dream-Den (IKO) 226

Maybeboard
1 Smothering Tithe (RNA) 22
''';
      final r = parser.parse(text);
      expect(r.name, 'Atraxa Superfriends');
      expect(r.format, DeckFormat.commander);
      expect(r.unparsedLines, isEmpty);
      Map<DeckSection, List<String>> bySection() {
        final m = <DeckSection, List<String>>{};
        for (final e in r.entries) {
          (m[e.section] ??= []).add(e.cardName);
        }
        return m;
      }

      expect(bySection(), {
        DeckSection.commander: ["Atraxa, Praetors' Voice"],
        DeckSection.mainboard: ['Sol Ring', 'Cyclonic Rift'],
        DeckSection.sideboard: [
          'Swords to Plowshares',
          'Lurrus of the Dream-Den',
        ],
        DeckSection.maybeboard: ['Smothering Tithe'],
      });
    });

    test('11. export Moxfield: SIDEBOARD:, conteggi nelle intestazioni', () {
      const text = '''
Commander (1)
1 Krenko, Mob Boss (DDT) 52
Mainboard (2)
1 Goblin Warchief (DMR) 123
1 Mountain (CMM) 446
SIDEBOARD:
1 Shock (M19) 156
''';
      final r = parser.parse(text);
      expect(r.entries.map((e) => (e.cardName, e.section)), [
        ('Krenko, Mob Boss', DeckSection.commander),
        ('Goblin Warchief', DeckSection.mainboard),
        ('Mountain', DeckSection.mainboard),
        ('Shock', DeckSection.sideboard),
      ]);
    });

    test('12. commenti, righe vuote, intestazioni per tipo', () {
      const text = '''
# Mazzo di prova
// creato a mano

Creatures (2)
2 Goblin Guide
2 Monastery Swiftspear
Instants
4 Lightning Bolt
''';
      final r = parser.parse(text);
      expect(r.unparsedLines, isEmpty);
      expect(r.cardCount, 8);
      expect(r.entries.every((e) => e.section == DeckSection.mainboard), true);
    });

    test('13. CRLF, BOM e spazi non separabili', () {
      final r = parser.parse(
        '﻿Commander\r\n1 Krenko, Mob Boss\r\nDeck\r\n4 Goblin Guide\r\n',
      );
      expect(r.entries.map((e) => (e.cardName, e.quantity, e.section)), [
        ('Krenko, Mob Boss', 1, DeckSection.commander),
        ('Goblin Guide', 4, DeckSection.mainboard),
      ]);
    });

    test('14. intestazioni italiane e "// Sideboard"', () {
      const text = '''
Comandante:
1 Krenko, Mob Boss
Mazzo principale
1 Goblin Warchief
// Sideboard
1 Shock
Forse
1 Goblin Guide
Riserva
1 Lava Spike
''';
      final r = parser.parse(text);
      expect(r.entries.map((e) => e.section), [
        DeckSection.commander,
        DeckSection.mainboard,
        DeckSection.sideboard,
        DeckSection.maybeboard,
        DeckSection.sideboard,
      ]);
    });

    test('15. righe non interpretabili e testo libero', () {
      final r = parser.parse('''
1 Sol Ring
Creato con: Moxfield
0 Island
12345
''');
      expect(r.entries.map((e) => e.cardName), ['Sol Ring']);
      expect(r.unparsedLines, ['Creato con: Moxfield', '0 Island', '12345']);
    });

    test('16. MTGO senza intestazioni: secondo blocco = sideboard', () {
      final main = List.generate(15, (i) => '4 Card $i').join('\n');
      final r = parser.parse('$main\n\n3 Pyroblast\n2 Red Elemental Blast\n');
      final side = r.entries.where((e) => e.section == DeckSection.sideboard);
      expect(side.map((e) => e.cardName), ['Pyroblast', 'Red Elemental Blast']);
      expect(r.format, isNull);
    });

    test('17. comandante in fondo dopo una riga vuota (totale 100)', () {
      final main = List.generate(99, (i) => '1 Card $i').join('\n');
      final r = parser.parse('$main\n\n1 Krenko, Mob Boss\n');
      expect(
        r.entries
            .singleWhere((e) => e.section == DeckSection.commander)
            .cardName,
        'Krenko, Mob Boss',
      );
      expect(r.format, DeckFormat.commander);
    });

    test(
      '18. righe duplicate unite, nome "Name:" e 100 singleton = Commander',
      () {
        final cards = List.generate(98, (i) => '1 Card $i').join('\n');
        final r = parser.parse(
          'Name: Prova\n$cards\n1 Sol Ring\n1x Sol Ring\n',
        );
        expect(r.name, 'Prova');
        expect(
          r.entries.where((e) => e.cardName == 'Sol Ring').single.quantity,
          2,
        );
        // 98 + 2 copie di Sol Ring = 100 ma non singleton.
        expect(r.format, isNull);
        final ok = parser.parse('$cards\n1 Sol Ring\n1 Arcane Signet\n');
        expect(ok.format, DeckFormat.commander);
      },
    );

    test('19. nomi con apostrofi, virgole, accenti e cifre iniziali', () {
      expect(only("1 Karn's Bastion").cardName, "Karn's Bastion");
      expect(
        only('1 Lim-Dûl the Necromancer').cardName,
        'Lim-Dûl the Necromancer',
      );
      expect(only('1 1996 World Champion').cardName, '1996 World Champion');
      expect(
        only('1 Xenagos, God of Revels').cardName,
        'Xenagos, God of Revels',
      );
    });

    test('20. sezione Tokens ignorata, testo vuoto', () {
      final r = parser.parse('Deck\n1 Krenko, Mob Boss\nTokens\n1 Goblin\n');
      expect(r.entries.map((e) => e.cardName), ['Krenko, Mob Boss']);
      expect(parser.parse('').entries, isEmpty);
      expect(parser.parse('  \n\n ').unparsedLines, isEmpty);
    });
  });

  group('DeckTextParser – nomi difficili (revisione)', () {
    test('21. nomi con cifre, "x", "+", barre e parentesi', () {
      expect(only('1996 World Champion').cardName, '1996 World Champion');
      expect(only('Borborygmos Enraged').cardName, 'Borborygmos Enraged');
      expect(only('2 Xenagos, the Reveler').quantity, 2);
      expect(only('Phyrexian Dreadnought').quantity, 1);
      expect(only('Ach! Hans, Run!').cardName, 'Ach! Hans, Run!');
      expect(only('+2 Mace').cardName, '+2 Mace');
      expect(only('3 +2 Mace').quantity, 3);
      expect(
        only('Who/What/When/Where/Why').cardName,
        'Who // What // When // Where // Why',
      );
      expect(
        only('1 B.F.M. (Big Furry Monster)').cardName,
        'B.F.M. (Big Furry Monster)',
      );
      // "(Used)" non è un codice set (né tutto maiuscolo né minuscolo).
      final hazmat = only('1 Hazmat Suit (Used)');
      expect(hazmat.cardName, 'Hazmat Suit (Used)');
      expect(hazmat.setCode, isNull);
      expect(only('1 Sol Ring (CMM)').setCode, 'cmm');
      expect(only('1 Sol Ring (cmm)').setCode, 'cmm');
    });

    test('22. quantità a più cifre e stampa con foil', () {
      expect(only('12 Island').quantity, 12);
      expect(only('100 Relentless Rats').quantity, 100);
      final bolt = only('4 Lightning Bolt (2X2) 117 *F*');
      expect(bolt.quantity, 4);
      expect(bolt.cardName, 'Lightning Bolt');
      expect(bolt.setCode, '2x2');
      expect(bolt.collectorNumber, '117');
      expect(bolt.foil, isTrue);
    });

    test('23. Archidekt con etichetta colore ^Have,#37d67a^', () {
      final e = only('1x Sol Ring (cmm) 410 [Ramp] ^Have,#37d67a^');
      expect(e.cardName, 'Sol Ring');
      expect(e.setCode, 'cmm');
      expect(e.collectorNumber, '410');
      final c = only(
        "1x Atraxa, Praetors' Voice (2x2) 190 *F* [Commander{top}] "
        '^Commander,#f47373^',
      );
      expect(c.section, DeckSection.commander);
      expect(c.cardName, "Atraxa, Praetors' Voice");
    });
  });
}
