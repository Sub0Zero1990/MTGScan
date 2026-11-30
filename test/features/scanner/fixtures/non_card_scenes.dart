import 'package:mtg_scanner/features/scanner/application/ocr_frame.dart';

import 'card_scenes.dart';

/// Scritte che non sono carte, come le legge ML Kit (righe con angoli, in
/// pixel di un frame 1080p): nessuna deve far partire una ricerca nel
/// catalogo o un evento dello scanner.

/// Righe una sotto l'altra con la stessa altezza (paragrafi, elenchi).
List<OcrLine> _column(
  List<String> texts,
  double x,
  double y, {
  required double h,
  double spacing = 1.45,
  double angle = 0,
}) => [
  for (var i = 0; i < texts.length; i++)
    noiseLine(texts[i], x, y + i * h * spacing, h: h, angle: angle),
];

/// Pagina di un libro su Magic: intestazione con il nome di una carta,
/// testo (con "creature" e un trattino), numero di pagina in basso a
/// sinistra con una frazione, alla distanza di una riga collezionista.
OcrFrame bookPage() => OcrFrame([
  noiseLine('Capitolo 3', 120, 60, h: 18),
  noiseLine('Llanowar Elves', 120, 120, h: 32),
  ..._column(
    const [
      'The elves of Llanowar had guarded the forest',
      'for longer than anyone could remember, and',
      'Every creature in the forest was asleep',
      'when the first planeswalker arrived — Freyalise',
      'Nobody in the village spoke of the old days',
      'and the children were told only stories of the',
      'Great Forest and its silent protectors. When',
      'the storm came, the trees bent but did not break',
      'and the elves sang through the night until the',
      'Dawn Of A New Age arrived over the hills',
      'They counted their dead and buried them under',
      'the roots of the eldest trees, as was their way.',
    ],
    120,
    175,
    h: 20,
  ),
  noiseLine('12/345', 108, 940, h: 14),
]);

/// Scatola di cereali: marchio grande, scritte piccole più in basso.
OcrFrame cerealBox() => OcrFrame([
  noiseLine('Crunchy Oats', 140, 160, h: 70),
  noiseLine('with whole grain honey', 150, 930, h: 30),
  noiseLine('Net Wt 500 g', 150, 990, h: 24),
  noiseLine('NEW RECIPE', 620, 1200, h: 40, angle: -8),
]);

/// Schermo di un telefono: notifiche e orologio.
OcrFrame phoneScreen() => OcrFrame([
  noiseLine('18:42', 400, 120, h: 60),
  noiseLine('Martedì 24 novembre', 330, 200, h: 22),
  ..._column(
    const [
      'Messaggi',
      'Marco: ci vediamo alle 8?',
      'Meteo',
      'Pioggia nel pomeriggio',
      'Calendario',
      'Torneo Commander Venerdì',
      'Batteria al 20%',
    ],
    140,
    420,
    h: 22,
    spacing: 2.2,
  ),
]);

/// Cartellino del prezzo in un negozio: nome della carta e prezzo.
OcrFrame priceLabel() => OcrFrame([
  noiseLine('Lightning Bolt', 300, 500, h: 28),
  noiseLine('Near Mint · Inglese', 300, 540, h: 16),
  noiseLine('CLB 187', 300, 564, h: 16),
  noiseLine('€ 1,20', 300, 590, h: 34),
]);

/// Scatola di bustine protettive e deck box.
OcrFrame sleeveBox() => OcrFrame([
  noiseLine('DRAGON SHIELD', 200, 300, h: 40),
  noiseLine('Matte Black', 200, 350, h: 30),
  noiseLine('100 Standard Size Sleeves', 200, 400, h: 18),
  noiseLine('63 x 88 mm', 200, 430, h: 18),
  noiseLine('Ultra Pro Deck Box', 600, 900, h: 26, angle: 90),
  noiseLine('Elder Dragon', 300, 1300, h: 34),
  noiseLine('Commander Deck', 300, 1350, h: 22),
]);

/// Il riquadro delle regole di una carta da solo (titolo e righe in basso
/// coperti o fuori dall'inquadratura).
OcrFrame rulesParagraph() => OcrFrame(
  _column(
    const [
      'Flying',
      'Whenever an opponent casts a spell, you may',
      'draw a card unless that player pays {1}.',
      'Destroy target permanent. Its controller',
      'creates a 3/3 green Beast creature token.',
      'Equip {2}',
    ],
    260,
    700,
    h: 16,
  ),
);

/// Pedina con la cornice e la riga collezionista di un set vero: non è
/// una carta da collezione (la sua riga porterebbe a un'altra carta).
OcrFrame tokenCard() => scene([
  PlacedCard(
    m15Card(
      title: 'Goblin',
      mana: '',
      type: 'Token Creature — Goblin',
      rules: const ['Haste'],
      pt: '1/1',
      numberLine: '003/021 T',
      setLine: 'WOT • EN Kev Walker',
    ),
    origin: const OcrPoint(200, 300),
  ),
]);

/// Emblema di un planeswalker.
OcrFrame emblemCard() => scene([
  PlacedCard(
    m15Card(
      title: 'Chandra',
      mana: '',
      type: 'Emblem — Chandra',
      rules: const ['Whenever you cast a spell, this emblem', 'deals 5.'],
      numberLine: '025/271 R',
      setLine: 'WOT • EN',
    ),
    origin: const OcrPoint(200, 300),
  ),
]);

/// Carta giapponese letta dal riconoscitore latino: titolo e testo
/// illeggibili (simboli sparsi), riga collezionista letta ([collector]
/// `false`: illeggibile anche quella).
OcrFrame japaneseCard({bool collector = true}) => scene([
  PlacedCard(
    m15Card(
      title: 'ー',
      mana: '2U',
      type: '+',
      rules: const ['', '}'],
      numberLine: collector ? '025/271 R' : null,
      setLine: collector ? 'WOT • JP' : null,
    ),
    origin: const OcrPoint(200, 300),
  ),
]);

/// Tutte le scene senza carte (per i test che le provano tutte).
Map<String, OcrFrame> nonCardScenes() => {
  'pagina di libro': bookPage(),
  'scatola di cereali': cerealBox(),
  'schermo del telefono': phoneScreen(),
  'cartellino del prezzo': priceLabel(),
  'scatola di bustine e deck box': sleeveBox(),
  'testo delle regole da solo': rulesParagraph(),
  'pedina': tokenCard(),
  'emblema': emblemCard(),
  'carta giapponese senza riga collezionista': japaneseCard(collector: false),
};
