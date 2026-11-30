import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/features/scanner/application/card_clusterer.dart';
import 'package:mtg_scanner/features/scanner/application/card_evidence.dart';
import 'package:mtg_scanner/features/scanner/application/ocr_frame.dart';
import 'package:mtg_scanner/features/scanner/application/ocr_parser.dart';
import 'package:mtg_scanner/features/scanner/application/scan_stabilizer.dart';

import 'fixtures/card_scenes.dart';
import 'fixtures/non_card_scenes.dart';

const _gate = CardEvidenceGate();
const _clusterer = CardClusterer();
const _parser = OcrParser();

const _knownSets = {'wot', 'rna', 'cmm', 'clb', '10e', 'dom', 'mh3', 'war'};
bool _known(String set) => _knownSets.contains(set.toLowerCase());
bool _noSets(String _) => false;

/// Letture del frame (una per carta trovata) con la loro prova.
List<(OcrReading, CardEvidence)> _assess(
  OcrFrame frame, {
  bool Function(String) isKnownSet = _known,
}) => [
  for (final c in _clusterer.cluster(frame))
    if (_parser.parse(c.frame) case final r
        when !ScanStabilizer.isEmptyReading(r))
      (r, _gate.assess(c, r, isKnownSet: isKnownSet)),
];

/// `titolo → prova`, solo per le letture con un titolo o set+numero.
Map<String, CardEvidence> _byTitle(
  OcrFrame frame, {
  bool Function(String) isKnownSet = _known,
}) => {
  for (final (r, e) in _assess(frame, isKnownSet: isKnownSet))
    r.title ?? '${r.setCode} ${r.collectorNumber}': e,
};

List<PrintedLine> _titleOnly(List<PrintedLine> card) => [
  for (final l in card)
    if (!RegExp(r'^(\d|[A-Z] \d|[A-Z0-9]{3} [•★])').hasMatch(l.text)) l,
];

void main() {
  group('carte vere', () {
    final layouts = <String, OcrFrame Function()>{
      'una carta dritta': () =>
          scene([PlacedCard(rhysticCard(), origin: const OcrPoint(200, 300))]),
      'griglia 2×2 a contatto': () {
        const s = 6.0;
        return scene([
          for (final (i, c) in [
            rhysticCard(),
            titheCard(),
            beastCard(),
            boltCard(),
          ].indexed)
            PlacedCard(
              c,
              origin: OcrPoint(30 + (i % 2) * 63 * s, 300 + (i ~/ 2) * 88 * s),
              pxPerMm: s,
            ),
        ]);
      },
      'orientamenti diversi nello stesso frame': () => scene([
        PlacedCard(rhysticCard(), origin: const OcrPoint(60, 200), pxPerMm: 5),
        PlacedCard(
          titheCard(),
          origin: const OcrPoint(1000, 300),
          pxPerMm: 5,
          angle: 90,
        ),
        PlacedCard(
          beastCard(),
          origin: const OcrPoint(400, 1700),
          pxPerMm: 5,
          angle: 180,
        ),
        PlacedCard(
          bearsCard(),
          origin: const OcrPoint(1100, 1300),
          pxPerMm: 5,
          angle: 270,
        ),
      ]),
      'con testo attorno': () => scene(
        [
          PlacedCard(rhysticCard(), origin: const OcrPoint(80, 400)),
          PlacedCard(boltCard(), origin: const OcrPoint(560, 420)),
        ],
        noise: [
          noiseLine('MAGIC THE GATHERING', 40, 60, h: 40),
          noiseLine('Booster Draft Night', 300, 160),
          noiseLine('Prezzo 4,50 euro', 900, 1100, h: 20),
          noiseLine('Corn Flakes', 700, 1800, h: 50, angle: 12),
        ],
      ),
    };

    for (final MapEntry(key: name, value: frame) in layouts.entries) {
      test('$name: set + numero → collector; senza elenco dei set → '
          'structure', () {
        final withSets = _assess(frame());
        final cards = withSets.where((e) => e.$2 != CardEvidence.none);
        expect(cards, isNotEmpty);
        expect(
          cards.map((e) => e.$2),
          everyElement(CardEvidence.collector),
          reason: '$withSets',
        );
        final noSets = _assess(frame(), isKnownSet: _noSets);
        expect(
          noSets.where((e) => e.$2 != CardEvidence.none).map((e) => e.$2),
          everyElement(CardEvidence.structure),
          reason: '$noSets',
        );
        // Il rumore attorno non diventa mai una prova.
        for (final (r, e) in withSets) {
          if (e == CardEvidence.none) {
            expect(r.collectorNumber, isNull, reason: '$r');
          }
        }
      });
    }

    for (final order in CornerOrder.values) {
      for (final angle in [0.0, 90.0, 180.0, 270.0, 7.0, -11.0, 95.0]) {
        test('carta ruotata di $angle° (${order.name}): structure', () {
          final frame = scene(
            [
              PlacedCard(
                bearsCard(),
                origin: const OcrPoint(700, 700),
                angle: angle,
              ),
            ],
            order: order,
            withAngle: order == CornerOrder.text,
          );
          expect(_byTitle(frame, isKnownSet: _noSets), {
            'Grizzly Bears': CardEvidence.structure,
          });
          expect(_byTitle(frame), {'Grizzly Bears': CardEvidence.collector});
        });
      }
    }

    for (final angle in [0.0, 90.0, 180.0, 270.0, 12.0]) {
      test('solo titolo (riga collezionista illeggibile), $angle°: forma del '
          'titolo', () {
        final frame = scene([
          PlacedCard(
            _titleOnly(rhysticCard()),
            origin: const OcrPoint(600, 600),
            angle: angle,
          ),
        ]);
        expect(_byTitle(frame), {'Rhystic Study': CardEvidence.title});
      });
    }

    test('solo titolo, più carte insieme', () {
      final frame = scene([
        PlacedCard(_titleOnly(rhysticCard()), origin: const OcrPoint(40, 200)),
        PlacedCard(_titleOnly(titheCard()), origin: const OcrPoint(520, 200)),
        PlacedCard(
          _titleOnly(beastCard()),
          origin: const OcrPoint(40, 850),
          angle: 90,
        ),
      ]);
      expect(_byTitle(frame), {
        'Rhystic Study': CardEvidence.title,
        'Smothering Tithe': CardEvidence.title,
        'Beast Within': CardEvidence.title,
      });
    });

    test('solo riga collezionista (titolo illeggibile): set esistente', () {
      final card = [
        for (final l in rhysticCard())
          if (l.text != 'Rhystic Study') l,
      ];
      final frame = scene([PlacedCard(card, origin: const OcrPoint(300, 300))]);
      expect(_byTitle(frame), {'wot 25': CardEvidence.collector});
      expect(_byTitle(frame, isKnownSet: _noSets), {
        'wot 25': CardEvidence.none,
      });
    });

    group('cornici e carte particolari', () {
      OcrFrame one(List<PrintedLine> lines, {double angle = 0}) => scene([
        PlacedCard(lines, origin: const OcrPoint(300, 300), angle: angle),
      ]);

      test('cornice antica (Alpha–Quarta): niente riga collezionista, '
          '"Summon Elves" → solo titolo', () {
        final frame = one([
          const PrintedLine('Llanowar Elves', 6, 5, 3),
          const PrintedLine('G', 54, 5, 3, width: 3),
          const PrintedLine('Summon Elves', 6, 52.5, 2.6),
          const PrintedLine('Tap to add G to your mana pool.', 7, 58, 2.3),
          const PrintedLine('This tap may be played as an', 7, 61, 2.3),
          const PrintedLine('interrupt.', 7, 64, 2.3),
          const PrintedLine('1/1', 54, 80, 2.4, width: 4.5),
          const PrintedLine('Illus. Anson Maddocks', 6, 83.5, 1.6),
        ]);
        expect(_byTitle(frame), {'Llanowar Elves': CardEvidence.title});
      });

      test('cornice 8th–M14: solo la frazione accanto al copyright → '
          'struttura', () {
        final frame = one([
          const PrintedLine('Sol Ring', 5.5, 4.7, 3),
          const PrintedLine('1', 54, 4.6, 3, width: 3),
          const PrintedLine('Artifact', 5.5, 49.6, 2.6),
          const PrintedLine('{T}: Add {C}{C}.', 6, 55, 2.3),
          const PrintedLine('Illus. Mike Bierek', 3.8, 82.4, 1.6),
          const PrintedLine('™ & © 2010 Wizards 274/280', 3.8, 84.3, 1.6),
        ]);
        expect(_byTitle(frame), {'Sol Ring': CardEvidence.structure});
      });

      test('terra base full-art: riga del tipo in basso, set + numero', () {
        final lines = [
          const PrintedLine('Forest', 5.5, 4.7, 3),
          const PrintedLine('Basic Land — Forest', 5.5, 76, 2.6),
          const PrintedLine('276/271 L', 3.8, 82.4, 1.6),
          const PrintedLine('WOT • EN Alayna Danner', 3.8, 84.3, 1.6),
        ];
        expect(_byTitle(one(lines)), {'Forest': CardEvidence.collector});
        expect(_byTitle(one(lines), isKnownSet: _noSets), {
          'Forest': CardEvidence.structure,
        });
      });

      test('avventura, retro di una bifronte, stella dei foil', () {
        final adventure = one(
          m15Card(
            title: 'Bonecrusher Giant',
            mana: '2R',
            type: 'Creature — Giant',
            rules: const [
              'Stomp 1R',
              'Instant — Adventure',
              'Damage can\'t be prevented this turn.',
            ],
            numberLine: '115/269 R',
            setLine: 'WOT • EN',
          ),
        );
        expect(_byTitle(adventure, isKnownSet: _noSets), {
          'Bonecrusher Giant': CardEvidence.structure,
        });
        final back = one(
          m15Card(
            title: 'Insectile Aberration',
            mana: '',
            type: 'Creature — Human Insect',
            rules: const ['Flying'],
            pt: '3/2',
            numberLine: '051/271 C',
            setLine: 'RNA ★ EN',
          ),
          angle: 180,
        );
        final (r, e) = _assess(back).single;
        expect(e, CardEvidence.collector);
        expect(r.foilHint, isTrue);
      });

      test('carta italiana con il solo titolo leggibile (bustina lucida '
          'sulla riga collezionista)', () {
        final frame = one([
          const PrintedLine('Fulmine', 5.5, 4.7, 3),
          const PrintedLine('R', 54, 4.6, 3, width: 3),
          const PrintedLine('Istantaneo', 5.5, 49.6, 2.6),
          const PrintedLine('Fulmine infligge 3 danni a un', 5.5, 54.6, 2.3),
          const PrintedLine('qualsiasi bersaglio.', 5.5, 57.7, 2.3),
        ]);
        expect(_byTitle(frame), {'Fulmine': CardEvidence.title});
      });
    });

    test('carta giapponese: lingua e set+numero letti, titolo ignorato', () {
      final readings = _assess(japaneseCard());
      final (r, e) = readings.single;
      expect(r.title, isNull);
      expect(r.language, CardLanguage.ja);
      expect(e, CardEvidence.collector);
    });
  });

  group('scritte che non sono carte', () {
    for (final MapEntry(key: name, value: frame) in nonCardScenes().entries) {
      test('$name: nessuna prova forte', () {
        final readings = _assess(frame);
        for (final (r, e) in readings) {
          expect(e.isStrong, isFalse, reason: '$r → $e');
        }
        // Anche senza l'elenco dei set.
        for (final (r, e) in _assess(frame, isKnownSet: _noSets)) {
          expect(e.isStrong, isFalse, reason: '$r → $e');
        }
      });
    }

    test('nessuna ha nemmeno la forma di un titolo con la riga del tipo '
        '(nessun controllo dell\'indice locale)', () {
      final titled = {
        for (final MapEntry(key: name, value: frame) in nonCardScenes().entries)
          for (final (r, e) in _assess(frame))
            if (e != CardEvidence.none) '$name: ${r.title} → $e',
      };
      expect(titled, isEmpty);
    });

    test('rivista: intestazione con il nome di una carta e foto sotto, ma '
        'nessuna riga del tipo → niente', () {
      // Prima della correzione: CardEvidence.title, poi "Shock" verificato
      // sull'indice locale e aggiunto.
      expect(_byTitle(magazinePage()), {'Shock': CardEvidence.none});
    });

    test('rivista italiana: titolo, occhiello con il trattino, "Terra" e '
        'data al posto della riga collezionista → niente', () {
      // Prima della correzione: CardEvidence.structure (ricerca fuzzy su
      // Scryfall di "Counterspell" e carta aggiunta).
      expect(_byTitle(italianMagazine()), {'Counterspell': CardEvidence.none});
    });

    test('indirizzo web con un codice set e un numero sulla riga: niente', () {
      for (final (r, e) in _assess(flyerWithUrl())) {
        expect(r.setCode, isNull, reason: '$r');
        expect(e, CardEvidence.none);
      }
    });

    test('cartellino con il nome di una carta: niente forma del titolo', () {
      expect(
        _assess(priceLabel()).map((e) => e.$2),
        everyElement(CardEvidence.none),
      );
    });
  });

  group('testo senza posizioni (test e demo)', () {
    CardEvidence plain(String text) {
      final frame = OcrFrame.fromText(text);
      final cluster = _clusterer.cluster(frame).single;
      return _gate.assess(cluster, _parser.parse(frame), isKnownSet: _known);
    }

    test('set + numero, titolo + tipo + numero, titolo + tipo', () {
      expect(
        plain('Rhystic Study 2U\nEnchantment\n025/271 R\nWOT • EN'),
        CardEvidence.collector,
      );
      expect(
        plain('Rhystic Study 2U\nEnchantment\n025/271 R\nXYZ • EN'),
        CardEvidence.structure,
      );
      expect(plain('Rhystic Study\nEnchantment'), CardEvidence.title);
      expect(plain('Booster Night Alpha'), CardEvidence.none);
      expect(plain('Lightning Bolt\nNear Mint\n€ 1,20'), CardEvidence.none);
    });
  });

  test('riga del tipo', () {
    for (final t in [
      'Enchantment',
      'Creature — Human Wizard',
      'Legendary Creature — Elf Druid',
      'Creatura — Orso',
      'Istantaneo',
      'Kreatur — Bär',
      'Éphémère',
      'Criatura — Oso',
      'Mágica Instantânea',
      'Basic Land — Forest',
      'Tribal Instant — Goblin',
      // Prima parola letta male (bordo), tedesco composto, francese con i
      // due punti, cornici antiche.
      'l Creature — Elf Druid',
      'Artefaktkreatur — Konstrukt',
      'Legendäre Artefaktkreatur — Golem',
      'Créature : elfe et druide',
      'Summon Elves',
      'Enchant Creature',
      'Mono Artifact',
      'Interrupt',
      'World Enchantment',
      'Creatura Artefatto — Costrutto',
      'Terra Base — Foresta',
    ]) {
      expect(CardEvidenceGate.isTypeLine(t), isTrue, reason: t);
    }
    for (final t in [
      'creates a 3/3 green Beast creature token.',
      'Whenever an opponent casts a spell, you may',
      'Every creature in the forest was asleep tonight again',
      'Every creature in the forest was asleep',
      'The best creature removal of the format',
      'La Terra vista dal campione italiano',
      'Intervista — Mario Rossi',
      'Capitolo — La foresta',
      'Mono-Red Burn',
      'Island of the dead',
      'Crunchy Oats',
      'Marco: ci vediamo alle 8?',
      'Commander Deck',
      '',
    ]) {
      expect(CardEvidenceGate.isTypeLine(t), isFalse, reason: t);
    }
  });

  test('riga del tipo di pedine ed emblemi', () {
    for (final t in [
      'Token Creature — Goblin',
      'Pedina Creatura — Goblin',
      'Ficha de criatura — Bestia',
      'Jeton créature — Gobelin',
      'Emblem — Chandra',
      'Token',
    ]) {
      expect(CardEvidenceGate.isTokenTypeLine(t), isTrue, reason: t);
    }
    for (final t in [
      'Creature — Goblin',
      'token with lifelink.',
      'ficha de criatura Bestia verde 3/3 con',
      'Treasure token.',
      'Tokens you control have haste',
    ]) {
      expect(CardEvidenceGate.isTokenTypeLine(t), isFalse, reason: t);
    }
  });

  test('numero plausibile', () {
    expect(CardEvidenceGate.isPlausibleNumber('25'), isTrue);
    expect(CardEvidenceGate.isPlausibleNumber('123a'), isTrue);
    expect(CardEvidenceGate.isPlausibleNumber('0'), isFalse);
    expect(CardEvidenceGate.isPlausibleNumber('12345'), isFalse);
  });

  test('costo: clustering + parser + prova su ~100 righe', () {
    const s = 4.0;
    final frame = scene(
      [
        for (var i = 0; i < 9; i++)
          PlacedCard(
            [rhysticCard(), titheCard(), beastCard()][i % 3],
            origin: OcrPoint(10 + (i % 3) * 65 * s, 10 + (i ~/ 3) * 90 * s),
            pxPerMm: s,
          ),
      ],
      noise: [
        for (var i = 0; i < 26; i++)
          noiseLine('Rumore $i qui', 900.0 + i, 40.0 * i, h: 14),
      ],
    );
    final clusters = _clusterer.cluster(frame);
    final readings = [for (final c in clusters) _parser.parse(c.frame)];
    const runs = 2000;
    final sw = Stopwatch()..start();
    var strong = 0;
    for (var run = 0; run < runs; run++) {
      strong = 0;
      for (var i = 0; i < clusters.length; i++) {
        if (_gate
            .assess(clusters[i], readings[i], isKnownSet: _known)
            .isStrong) {
          strong++;
        }
      }
    }
    sw.stop();
    final perFrameUs = sw.elapsedMicroseconds / runs;
    // ignore: avoid_print
    print(
      'CardEvidenceGate: ${frame.lines.length} righe, ${clusters.length} '
      'carte → $strong forti in ${perFrameUs.toStringAsFixed(0)} µs',
    );
    expect(strong, 9);
    expect(perFrameUs, lessThan(5000));
  });
}
