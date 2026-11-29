import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/features/scanner/application/card_clusterer.dart';
import 'package:mtg_scanner/features/scanner/application/ocr_frame.dart';
import 'package:mtg_scanner/features/scanner/application/ocr_parser.dart';

import 'fixtures/card_scenes.dart';

const _clusterer = CardClusterer();
const _parser = OcrParser();

/// Letture delle carte trovate nel frame, come `title|set|numero`.
List<String> _readings(OcrFrame frame) =>
    [for (final c in _clusterer.cluster(frame)) _key(_parser.parse(c.frame))]
      ..sort();

String _key(OcrReading r) => '${r.title}|${r.setCode}|${r.collectorNumber}';

const _rhystic = 'Rhystic Study|wot|25';
const _tithe = 'Smothering Tithe|rna|22';
const _beast = 'Beast Within|cmm|280';
const _bolt = 'Fulmine|clb|187';

void main() {
  group('griglie di carte', () {
    test('due carte affiancate: titolo e numero di ciascuna', () {
      final frame = scene([
        PlacedCard(rhysticCard(), origin: const OcrPoint(60, 300)),
        PlacedCard(titheCard(), origin: const OcrPoint(520, 310)),
      ]);
      expect(_readings(frame), [_rhystic, _tithe]);
    });

    test('griglia 2×2 con 2 mm tra le carte', () {
      const s = 7.0; // 7 px/mm: ~1080 px per 150 mm
      final frame = scene([
        PlacedCard(rhysticCard(), origin: const OcrPoint(40, 200)),
        PlacedCard(titheCard(), origin: const OcrPoint(40 + 65 * s, 200)),
        PlacedCard(beastCard(), origin: const OcrPoint(40, 200 + 90 * s)),
        PlacedCard(
          boltCard(),
          origin: const OcrPoint(40 + 65 * s, 200 + 90 * s),
        ),
      ]);
      final clusters = _clusterer.cluster(frame);
      expect(clusters, hasLength(4));
      expect(
        clusters.every((c) => c.anchor == CardAnchor.titleAndCollector),
        isTrue,
      );
      expect(_readings(frame), [_beast, _bolt, _rhystic, _tithe]..sort());
      // Ogni carta ha solo le proprie righe.
      for (final c in clusters) {
        expect(c.frame.lines.length, lessThanOrEqualTo(12));
        expect(c.pxPerMm, closeTo(s, 0.5));
      }
    });

    test('griglia 2×2 a contatto (nessuno spazio tra le carte)', () {
      const s = 6.0;
      final frame = scene([
        PlacedCard(rhysticCard(), origin: const OcrPoint(30, 300), pxPerMm: s),
        PlacedCard(
          titheCard(),
          origin: const OcrPoint(30 + 63 * s, 300),
          pxPerMm: s,
        ),
        PlacedCard(
          beastCard(),
          origin: const OcrPoint(30, 300 + 88 * s),
          pxPerMm: s,
        ),
        PlacedCard(
          boltCard(),
          origin: const OcrPoint(30 + 63 * s, 300 + 88 * s),
          pxPerMm: s,
        ),
      ]);
      expect(_readings(frame), [_beast, _bolt, _rhystic, _tithe]..sort());
    });

    test('tre carte in fila', () {
      final frame = scene([
        for (final (i, card) in [
          rhysticCard(),
          titheCard(),
          beastCard(),
        ].indexed)
          PlacedCard(
            card,
            origin: OcrPoint(20 + i * 66 * 5.0, 500),
            pxPerMm: 5,
          ),
      ]);
      expect(_readings(frame), [_beast, _rhystic, _tithe]..sort());
    });
  });

  group('testo attorno', () {
    test('righe estranee attorno e tra le carte vengono scartate', () {
      final frame = scene(
        [
          PlacedCard(rhysticCard(), origin: const OcrPoint(80, 400)),
          PlacedCard(titheCard(), origin: const OcrPoint(560, 420)),
        ],
        noise: [
          noiseLine('MAGIC THE GATHERING', 40, 60, h: 40),
          noiseLine('Booster Draft Night', 300, 160),
          noiseLine('Prezzo 4,50 euro', 900, 1100, h: 20),
          noiseLine('Totale: 12 carte', 40, 1200),
          noiseLine('Sconto Natale', 480, 1500, h: 30),
          noiseLine('Corn Flakes', 700, 1800, h: 50, angle: 12),
        ],
      );
      final readings = _readings(frame);
      expect(readings, contains(_rhystic));
      expect(readings, contains(_tithe));
      // Il rumore non finisce nelle carte vere.
      for (final c in _clusterer.cluster(frame)) {
        final texts = c.frame.lines.map((l) => l.text).toList();
        if (texts.contains('Rhystic Study') ||
            texts.contains('Smothering Tithe')) {
          expect(texts, isNot(contains('Booster Draft Night')));
          expect(texts, isNot(contains('Prezzo 4,50 euro')));
          expect(texts, isNot(contains('MAGIC THE GATHERING')));
        }
      }
    });

    test('una carta piccola e decentrata in un angolo', () {
      final frame = scene(
        [
          PlacedCard(
            beastCard(),
            origin: const OcrPoint(820, 1500),
            pxPerMm: 3.2,
            angle: -4,
          ),
        ],
        noise: [
          noiseLine('Inventario negozio', 100, 200, h: 30),
          noiseLine('Scatola 3', 120, 800, h: 26),
        ],
      );
      final clusters = _clusterer.cluster(frame);
      final beast = clusters.where(
        (c) => _parser.parse(c.frame).title == 'Beast Within',
      );
      expect(beast, hasLength(1));
      final r = _parser.parse(beast.single.frame);
      expect(_key(r), _beast);
      expect(beast.single.pxPerMm, closeTo(3.2, 0.3));
    });

    test('una carta grande che riempie il frame', () {
      final frame = scene([
        PlacedCard(rhysticCard(), origin: const OcrPoint(10, 40), pxPerMm: 16),
      ]);
      expect(_readings(frame), [_rhystic]);
    });
  });

  group('orientamento', () {
    for (final angle in [90.0, 180.0, 270.0, 7.0, -11.0, 95.0]) {
      test('carta ruotata di $angle°', () {
        final frame = scene([
          PlacedCard(
            rhysticCard(),
            origin: const OcrPoint(700, 300),
            angle: angle,
          ),
        ]);
        final clusters = _clusterer.cluster(frame);
        expect(clusters, hasLength(1));
        expect(_key(_parser.parse(clusters.single.frame)), _rhystic);
        final diff = ((clusters.single.angle - angle) % 360 + 360) % 360;
        expect(diff < 3 || diff > 357, isTrue, reason: 'angolo $diff');
      });
    }

    test('griglia 2×2 ruotata di 90° e inclinata di 5°', () {
      const s = 6.0;
      // Righe e colonne seguono la rotazione della griglia.
      final cards = <PlacedCard>[];
      final layouts = [rhysticCard(), titheCard(), beastCard(), boltCard()];
      for (var i = 0; i < 4; i++) {
        final col = i % 2;
        final row = i ~/ 2;
        const probe = PlacedCard(
          [],
          origin: OcrPoint(900, 150),
          pxPerMm: s,
          angle: 95,
        );
        // Origine della carta = punto (col·65, row·90) mm della griglia.
        final o = probe.point(col * 65.0, row * 90.0);
        cards.add(PlacedCard(layouts[i], origin: o, pxPerMm: s, angle: 95));
      }
      expect(
        _readings(scene(cards)),
        [_beast, _bolt, _rhystic, _tithe]..sort(),
      );
    });

    test('carte con orientamenti diversi nello stesso frame', () {
      final frame = scene([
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
      ]);
      expect(_readings(frame), [_beast, _rhystic, _tithe]..sort());
    });
  });

  // La documentazione di ML Kit (Text.Line.getCornerPoints: "four corner
  // points in clockwise direction starting with top-left") non dice se
  // l'angolo in alto a sinistra è del testo o dell'immagine: il clustering
  // deve funzionare in tutti e due i casi, con e senza `angle` (iOS).
  group('angoli di ML Kit in ordine dell\'immagine', () {
    for (final order in [CornerOrder.imageDiagonal, CornerOrder.imageTop]) {
      for (final withAngle in [true, false]) {
        final label = '${order.name}${withAngle ? '' : ', senza angle'}';
        for (final angle in [
          0.0,
          90.0,
          180.0,
          270.0,
          7.0,
          -11.0,
          95.0,
          185.0,
          263.0,
        ]) {
          test('carta ruotata di $angle° ($label)', () {
            final frame = scene(
              [
                PlacedCard(
                  rhysticCard(),
                  origin: const OcrPoint(700, 700),
                  angle: angle,
                ),
              ],
              order: order,
              withAngle: withAngle,
            );
            final clusters = _clusterer.cluster(frame);
            expect(clusters, hasLength(1), reason: '$clusters');
            expect(_key(_parser.parse(clusters.single.frame)), _rhystic);
            expect(clusters.single.anchor, CardAnchor.titleAndCollector);
            final diff = ((clusters.single.angle - angle) % 360 + 360) % 360;
            expect(diff < 3 || diff > 357, isTrue, reason: 'angolo $diff');
          });
        }

        test('carte con orientamenti diversi nello stesso frame ($label)', () {
          final frame = scene(
            [
              PlacedCard(
                rhysticCard(),
                origin: const OcrPoint(60, 200),
                pxPerMm: 5,
              ),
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
                boltCard(),
                origin: const OcrPoint(1100, 1300),
                pxPerMm: 5,
                angle: 270,
              ),
            ],
            order: order,
            withAngle: withAngle,
          );
          expect(_readings(frame), [_beast, _bolt, _rhystic, _tithe]..sort());
        });

        for (final angle in [95.0, 180.0, 272.0]) {
          test('griglia 3×2 ruotata di $angle° ($label)', () {
            const s = 5.0;
            final layouts = [
              rhysticCard(),
              titheCard(),
              beastCard(),
              boltCard(),
              bearsCard(),
              rhysticCard(),
            ];
            final probe = PlacedCard(
              const [],
              origin: const OcrPoint(900, 900),
              pxPerMm: s,
              angle: angle,
            );
            final cards = [
              for (var i = 0; i < layouts.length; i++)
                PlacedCard(
                  layouts[i],
                  origin: probe.point((i % 2) * 64.0, (i ~/ 2) * 89.0),
                  pxPerMm: s,
                  angle: angle,
                ),
            ];
            expect(
              _readings(scene(cards, order: order, withAngle: withAngle)),
              [
                _beast,
                _bolt,
                'Grizzly Bears|10e|268',
                _rhystic,
                _rhystic,
                _tithe,
              ]..sort(),
            );
          });
        }
      }
    }

    for (final (order, angle) in [
      (CornerOrder.text, 0.0),
      (CornerOrder.text, 180.0),
      (CornerOrder.imageDiagonal, 0.0),
      (CornerOrder.imageDiagonal, 180.0),
    ]) {
      test('colonna a $angle° con righe illeggibili (${order.name}): '
          'nessuna coppia che salta una carta', () {
        // Tre carte in colonna: Z senza titolo, A completa, B senza riga
        // collezionista. Letti nel verso opposto, il titolo di B e la riga
        // collezionista di Z sembrano una carta (a ~100 mm).
        const s = 5.0;
        final probe = PlacedCard(
          const [],
          origin: const OcrPoint(300, 200),
          pxPerMm: s,
          angle: angle,
        );
        final layouts = [
          m15Card(numberLine: '022/259 R', setLine: 'RNA ★ EN Mark Behm'),
          rhysticCard(),
          m15Card(title: 'Beast Within', copyright: false),
        ];
        final cards = [
          for (var i = 0; i < 3; i++)
            PlacedCard(
              layouts[i],
              origin: probe.point(0, i * 89.0),
              pxPerMm: s,
              angle: angle,
            ),
        ];
        final frame = scene(cards, order: order, withAngle: false);
        expect(_readings(frame), [
          'Beast Within|null|null',
          _rhystic,
          'null|rna|22',
        ]);
      });
    }
  });

  group('carte lette a metà', () {
    test('riga collezionista illeggibile: carta "solo titolo"', () {
      final frame = scene([
        PlacedCard(
          m15Card(title: 'Rhystic Study', copyright: false),
          origin: const OcrPoint(60, 300),
        ),
        PlacedCard(titheCard(), origin: const OcrPoint(520, 300)),
      ]);
      final clusters = _clusterer.cluster(frame);
      expect(clusters, hasLength(2));
      expect(_readings(frame), ['Rhystic Study|null|null', _tithe]);
      expect(
        clusters.map((c) => c.anchor),
        containsAll([CardAnchor.titleOnly, CardAnchor.titleAndCollector]),
      );
    });

    test('due carte "solo titolo" in colonna restano separate', () {
      final frame = scene([
        PlacedCard(
          m15Card(title: 'Rhystic Study', copyright: false),
          origin: const OcrPoint(100, 100),
        ),
        PlacedCard(
          m15Card(
            title: 'Smothering Tithe',
            rules: const ['Draw a card'],
            copyright: false,
          ),
          origin: const OcrPoint(100, 100 + 89 * 7),
        ),
      ]);
      expect(_readings(frame), [
        'Rhystic Study|null|null',
        'Smothering Tithe|null|null',
      ]);
    });

    test('una riga delle regole "da titolo" non diventa una carta', () {
      final frame = scene([
        PlacedCard(
          m15Card(
            title: 'Rhystic Study',
            rules: const ['Draw a card', 'Scry 2'],
            copyright: false,
          ),
          origin: const OcrPoint(100, 100),
        ),
      ]);
      expect(_readings(frame), ['Rhystic Study|null|null']);
    });

    test('titolo illeggibile: carta "solo riga collezionista"', () {
      final frame = scene([
        PlacedCard(
          m15Card(numberLine: '025/271 R', setLine: 'WOT • EN'),
          origin: const OcrPoint(60, 300),
        ),
        PlacedCard(titheCard(), origin: const OcrPoint(520, 300)),
      ]);
      final clusters = _clusterer.cluster(frame);
      expect(clusters, hasLength(2));
      expect(_readings(frame), [_tithe, 'null|wot|25']);
    });
  });

  group('casi limite', () {
    test('frame vuoto o solo rumore senza titoli: nessuna carta', () {
      expect(_clusterer.cluster(OcrFrame.empty), isEmpty);
      expect(
        _clusterer.cluster(OcrFrame([noiseLine('12,50 € 3/3', 10, 10)])),
        isEmpty,
      );
    });

    test('testo senza posizioni: tutto il frame come una carta', () {
      final clusters = _clusterer.cluster(
        OcrFrame.fromText('Rhystic Study 2U\n025/271 R\nWOT • EN'),
      );
      expect(clusters.single.anchor, CardAnchor.wholeFrame);
      expect(_key(_parser.parse(clusters.single.frame)), _rhystic);
    });

    test('righe senza angoli: rettangolo dritto', () {
      const frame = OcrFrame([
        OcrLine('Rhystic Study', top: 40, left: 40, height: 21, width: 150),
        OcrLine('Enchantment', top: 350, left: 40, height: 18, width: 120),
        OcrLine('025/271 R', top: 580, left: 28, height: 11, width: 60),
        OcrLine('WOT • EN', top: 593, left: 28, height: 11, width: 60),
      ]);
      expect(_readings(frame), [_rhystic]);
    });

    test('costo: ~100 righe in pochi millisecondi', () {
      const s = 4.0;
      final cards = [
        for (var i = 0; i < 9; i++)
          PlacedCard(
            [rhysticCard(), titheCard(), beastCard()][i % 3],
            origin: OcrPoint(10 + (i % 3) * 65 * s, 10 + (i ~/ 3) * 90 * s),
            pxPerMm: s,
          ),
      ];
      final frame = scene(
        cards,
        noise: [
          for (var i = 0; i < 26; i++)
            noiseLine('Rumore $i qui', 900.0 + i, 40.0 * i, h: 14),
        ],
      );
      expect(frame.lines.length, greaterThanOrEqualTo(100));
      final sw = Stopwatch()..start();
      const runs = 50;
      var found = 0;
      for (var i = 0; i < runs; i++) {
        found = _clusterer.cluster(frame).length;
      }
      sw.stop();
      final perFrameUs = sw.elapsedMicroseconds / runs;
      // ignore: avoid_print
      print(
        'CardClusterer: ${frame.lines.length} righe → $found carte '
        'in ${perFrameUs.toStringAsFixed(0)} µs',
      );
      expect(found, greaterThanOrEqualTo(9));
      expect(perFrameUs, lessThan(20000));
    });
  });

  test('OcrParser.isCollectorLine', () {
    expect(_parser.isCollectorLine('025/271 R'), isTrue);
    expect(_parser.isCollectorLine('WOT • EN Paul Scott Canavan'), isTrue);
    expect(_parser.isCollectorLine('U 0280'), isTrue);
    expect(_parser.isCollectorLine('3/3'), isFalse);
    expect(_parser.isCollectorLine('Rhystic Study'), isFalse);
    expect(_parser.isCollectorLine('draw a card and it'), isFalse);
  });
}
