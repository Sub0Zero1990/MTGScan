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

/// Pagina di una rivista su Magic: intestazione con il nome esatto di una
/// carta ("Shock"), l'illustrazione sotto (nessun testo) e poi il testo
/// dell'articolo, più piccolo, con "creature" nelle frasi: ha la forma del
/// titolo di una carta ma non la riga del tipo.
OcrFrame magazinePage() => OcrFrame([
  noiseLine('Shock', 120, 100, h: 40),
  ..._column(
    const [
      'The best creature removal of the format',
      'is still the cheapest one: two damage',
      'for a single red mana, at instant speed',
      'Every deck in the top eight played four',
      'copies and nobody regretted it',
    ],
    120,
    560,
    h: 18,
  ),
]);

/// Rivista italiana: titolo con il nome di una carta, foto sotto, un
/// occhiello con il trattino ("Intervista — …"), una frase con "Terra" e
/// la data del numero (`11/2024`) in basso a sinistra, alla distanza di
/// una riga collezionista: titolo, "tipo" e "riga collezionista" ci sono
/// tutti, ma il tipo non è una riga del tipo.
OcrFrame italianMagazine() => OcrFrame([
  noiseLine('Counterspell', 100, 80, h: 36),
  noiseLine('Intervista — Mario Rossi', 100, 584, h: 20),
  ..._column(
    const [
      'La Terra vista dal campione italiano',
      'del torneo di sabato scorso a Bologna',
      'racconta come ha costruito il mazzo',
    ],
    100,
    640,
    h: 18,
  ),
  noiseLine('11/2024', 80, 1010, h: 16),
]);

/// Lista di un mazzo su carta: una riga per carta, con le quantità.
OcrFrame deckListOnPaper() => OcrFrame(
  _column(
    const [
      'Burn - FNM',
      '4 Lightning Bolt',
      '4 Shock',
      '4 Goblin Guide',
      '4 Monastery Swiftspear',
      '2 Sol Ring',
      'Sideboard',
      '3 Counterspell',
    ],
    160,
    140,
    h: 30,
    spacing: 1.7,
  ),
);

/// Bustina di Modern Horizons 3 (il codice del set stampato da solo,
/// il codice prodotto e la lingua per esteso).
OcrFrame boosterWrapper() => OcrFrame([
  noiseLine('MAGIC', 300, 100, h: 60),
  noiseLine('THE GATHERING', 260, 170, h: 30),
  noiseLine('MODERN HORIZONS 3', 220, 500, h: 44),
  noiseLine('PLAY BOOSTER', 300, 560, h: 30),
  noiseLine('MH3', 120, 1300, h: 24),
  noiseLine('14 CARDS', 120, 1340, h: 20),
  noiseLine('ENGLISH', 600, 1340, h: 20),
  noiseLine('D12345 EN', 120, 1380, h: 14),
  noiseLine('© 2024 Wizards of the Coast', 120, 1400, h: 14),
]);

/// Scontrino di un negozio.
OcrFrame receipt() => OcrFrame(
  _column(
    const [
      'GAMES & CARDS SRL',
      'Via Roma 12 Bologna',
      'MTG MH3 PLAY BOOSTER 1 x 5,90',
      'BUSTE 100 PZ 1 x 8,50',
      'IVA 22%',
      'TOTALE EUR 14,40',
      '12/11/2024 18:42',
      'CASSA 02 OP. 0123',
    ],
    200,
    200,
    h: 22,
  ),
);

/// Cartellini dei prezzi con set e numero (senza la riga `SET • LINGUA`
/// di una carta): `WOT 25 €3,50`, `DOM 12 EN`, `MH3 123`.
OcrFrame priceStickers() => OcrFrame([
  noiseLine('Rhystic Study', 100, 200, h: 26),
  noiseLine('WOT 25 €3,50', 100, 240, h: 22),
  noiseLine('Llanowar Elves', 600, 200, h: 26),
  noiseLine('DOM 12 EN', 600, 240, h: 22),
  noiseLine('Ragavan', 100, 700, h: 26),
  noiseLine('MH3 123', 100, 740, h: 22),
  noiseLine('€ 45,00', 100, 780, h: 26),
]);

/// Volantino con un indirizzo web scritto senza spazio dopo il punto
/// (`clb.it`) e un numero sulla stessa riga: un codice set esistente con
/// la "lingua" `it` e un numero, ma in minuscolo, non come sulle carte.
OcrFrame flyerWithUrl() => OcrFrame([
  noiseLine('Torneo del venerdì', 120, 100, h: 40),
  noiseLine('Iscrizioni: 187 posti su clb.it', 120, 300, h: 22),
  noiseLine('Premi per tutti i partecipanti', 120, 340, h: 22),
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
  'rivista con il nome di una carta': magazinePage(),
  'rivista italiana con data in basso': italianMagazine(),
  'lista del mazzo su carta': deckListOnPaper(),
  'bustina': boosterWrapper(),
  'scontrino': receipt(),
  'cartellini con set e numero': priceStickers(),
  'volantino con un indirizzo web': flyerWithUrl(),
};
