import 'dart:math' as math;

import 'package:mtg_scanner/features/scanner/application/ocr_frame.dart';

/// Una riga stampata su una carta, in mm dal suo angolo in alto a sinistra.
class PrintedLine {
  const PrintedLine(this.text, this.x, this.y, this.h, {this.width});

  final String text;
  final double x;
  final double y;
  final double h;
  final double? width;

  /// Larghezza: data o stimata dal numero di caratteri.
  double get w => width ?? text.length * h * 0.52;
}

/// Disposizione realistica di una carta M15+ (63 × 88 mm): righe come le
/// restituisce ML Kit (titolo, costo, tipo, regole, F/C, riga collezionista
/// su due righe, copyright). [collector] `null` = riga illeggibile;
/// [title] `null` = titolo illeggibile.
List<PrintedLine> m15Card({
  String? title,
  String mana = '2U',
  String type = 'Enchantment',
  List<String> rules = const [
    'Whenever an opponent casts a spell, you may',
    'draw a card unless that player pays {1}.',
  ],
  String? numberLine,
  String? setLine,
  String? pt,
  bool copyright = true,
}) => [
  if (title != null) PrintedLine(title, 5.5, 4.7, 3),
  PrintedLine(mana, 52, 4.6, 3, width: 6),
  PrintedLine(type, 5.5, 49.6, 2.6),
  for (var i = 0; i < rules.length; i++)
    PrintedLine(rules[i], 5.5, 54.6 + i * 3.1, 2.3),
  if (pt != null) PrintedLine(pt, 53.5, 80.4, 2.4, width: 4.5),
  if (numberLine != null) PrintedLine(numberLine, 3.8, 82.4, 1.6),
  if (setLine != null) PrintedLine(setLine, 3.8, 84.3, 1.6),
  if (copyright)
    const PrintedLine('™ & © 2023 Wizards of the Coast', 33, 84.4, 1.4),
];

/// Una carta posata nella scena: angolo in alto a sinistra in [origin]
/// (pixel), [pxPerMm] pixel per mm, ruotata di [angle] gradi in senso
/// orario attorno a quell'angolo.
class PlacedCard {
  const PlacedCard(
    this.lines, {
    required this.origin,
    this.pxPerMm = 7,
    this.angle = 0,
  });

  final List<PrintedLine> lines;
  final OcrPoint origin;
  final double pxPerMm;
  final double angle;

  /// Centro della carta nell'immagine.
  OcrPoint get center => point(31.5, 44);

  /// Punto (mm della carta) nell'immagine.
  OcrPoint point(double xMm, double yMm) {
    final rad = angle * math.pi / 180;
    final x = xMm * pxPerMm;
    final y = yMm * pxPerMm;
    return OcrPoint(
      origin.x + x * math.cos(rad) - y * math.sin(rad),
      origin.y + x * math.sin(rad) + y * math.cos(rad),
    );
  }

  List<OcrLine> toOcrLines() => [
    for (final l in lines)
      textLine(
        l.text,
        point(l.x, l.y),
        point(l.x + l.w, l.y),
        point(l.x + l.w, l.y + l.h),
        point(l.x, l.y + l.h),
        angle,
      ),
  ];
}

/// Riga di testo libero nella scena (rumore attorno alle carte).
OcrLine noiseLine(
  String text,
  double x,
  double y, {
  double h = 24,
  double angle = 0,
}) {
  final w = text.length * h * 0.52;
  final card = PlacedCard(
    [PrintedLine(text, 0, 0, h, width: w)],
    origin: OcrPoint(x, y),
    pxPerMm: 1,
    angle: angle,
  );
  return card.toOcrLines().single;
}

/// [OcrLine] come la costruisce `ocrLineFromTextLine` da ML Kit: angoli
/// nel verso del testo e rettangolo allineato agli assi che li contiene.
OcrLine textLine(
  String text,
  OcrPoint p0,
  OcrPoint p1,
  OcrPoint p2,
  OcrPoint p3,
  double angle,
) {
  final xs = [p0.x, p1.x, p2.x, p3.x];
  final ys = [p0.y, p1.y, p2.y, p3.y];
  final left = xs.reduce(math.min);
  final top = ys.reduce(math.min);
  // Come ML Kit: coordinate intere.
  OcrPoint r(OcrPoint p) => OcrPoint(p.x.roundToDouble(), p.y.roundToDouble());
  return OcrLine(
    text,
    top: top,
    left: left,
    height: ys.reduce(math.max) - top,
    width: xs.reduce(math.max) - left,
    corners: [r(p0), r(p1), r(p2), r(p3)],
    angle: angle,
  );
}

/// Scena: righe di tutte le carte e del rumore, mescolate come le
/// restituisce ML Kit (a blocchi, non in ordine di carta).
OcrFrame scene(List<PlacedCard> cards, {List<OcrLine> noise = const []}) {
  final all = [for (final c in cards) ...c.toOcrLines(), ...noise];
  // Ordine deterministico ma non per carta: per y dell'immagine.
  all.sort((a, b) => a.top!.compareTo(b.top!));
  return OcrFrame(all);
}

// --------------------------------------------------------- Carte di esempio

List<PrintedLine> rhysticCard() => m15Card(
  title: 'Rhystic Study',
  numberLine: '025/271 R',
  setLine: 'WOT • EN Paul Scott Canavan',
);

List<PrintedLine> titheCard() => m15Card(
  title: 'Smothering Tithe',
  mana: '3W',
  rules: const [
    'Whenever an opponent draws a card, that',
    'player may pay {2}. If they don\'t, you create',
    'a Treasure token.',
  ],
  numberLine: '022/259 R',
  setLine: 'RNA ★ EN Mark Behm',
);

List<PrintedLine> beastCard() => m15Card(
  title: 'Beast Within',
  mana: '2G',
  type: 'Instant',
  rules: const [
    'Destroy target permanent. Its controller',
    'creates a 3/3 green Beast creature token.',
  ],
  numberLine: 'U 0280',
  setLine: 'CMM • EN Dave Allsop',
);

List<PrintedLine> boltCard() => m15Card(
  title: 'Fulmine',
  mana: 'R',
  type: 'Istantaneo',
  rules: const ['Fulmine infligge 3 danni a un qualsiasi', 'bersaglio.'],
  numberLine: '187/361 C',
  setLine: 'CLB • IT Christopher Moeller',
);

List<PrintedLine> bearsCard() => m15Card(
  title: 'Grizzly Bears',
  mana: '1G',
  type: 'Creature — Bear',
  rules: const ['Don\'t try to outrun one of Dominaria\'s', 'grizzlies.'],
  pt: '2/2',
  numberLine: '268/383 C',
  setLine: '10E • EN Jeff A. Menges',
);
