import '../domain/domain.dart';

/// Dati demo coerenti con il mockup (Rhystic Study, Smothering Tithe,
/// Lightning Bolt ×3, Cyclonic Rift, Atraxa Superfriends…).
///
/// Gli id Scryfall e Cardmarket sono **finti** (`demo-…`): servono solo ai
/// fake e ai test. I prezzi sono quelli del mockup.
class DemoData {
  DemoData._();

  static final DateTime now = DateTime(2026, 11, 20, 18);

  // ---------------------------------------------------------------- Stampe

  static CardPrint _p(
    String slug, {
    required String name,
    String? printedName,
    required String set,
    required String setName,
    required String number,
    CardLanguage lang = CardLanguage.en,
    Rarity rarity = Rarity.rare,
    String colors = '',
    String? identity,
    String type = '',
    String? mana,
    double cmc = 0,
    int? eur,
    int? eurFoil,
    bool gameChanger = false,
    bool hasFoil = true,
    int cardmarketId = 0,
    Map<String, String> legalities = const {
      'commander': 'legal',
      'legacy': 'legal',
      'vintage': 'legal',
    },
  }) => CardPrint(
    scryfallId: 'demo-$slug',
    oracleId:
        'demo-oracle-${name.toLowerCase().replaceAll(RegExp('[^a-z]+'), '-')}',
    oracleName: name,
    printedName: printedName,
    setCode: set,
    setName: setName,
    collectorNumber: number,
    lang: lang,
    rarity: rarity,
    colors: MtgColor.parseSymbols(colors),
    colorIdentity: MtgColor.parseSymbols(identity ?? colors),
    typeLine: type,
    manaCost: mana,
    cmc: cmc,
    cardmarketId: cardmarketId == 0 ? null : cardmarketId,
    gameChanger: gameChanger,
    priceEur: eur == null ? null : Money(eur),
    priceEurFoil: eurFoil == null ? null : Money(eurFoil),
    hasFoil: hasFoil,
    legalities: legalities,
    releasedAt: DateTime(2023),
  );

  static final CardPrint rhysticStudy = _p(
    'rhystic-study-wot-23',
    name: 'Rhystic Study',
    set: 'wot',
    setName: 'Enchanting Tales',
    number: '23',
    colors: 'U',
    type: 'Enchantment',
    mana: '{2}{U}',
    cmc: 3,
    eur: 3850,
    eurFoil: 5200,
    gameChanger: true,
    rarity: Rarity.mythic,
    cardmarketId: 900001,
  );
  static final CardPrint rhysticStudyJ22 = _p(
    'rhystic-study-j22-82',
    name: 'Rhystic Study',
    set: 'j22',
    setName: 'Jumpstart 2022',
    number: '82',
    colors: 'U',
    type: 'Enchantment',
    mana: '{2}{U}',
    cmc: 3,
    eur: 3290,
    gameChanger: true,
    hasFoil: false,
    rarity: Rarity.common,
    cardmarketId: 900002,
  );
  static final CardPrint rhysticStudyPcy = _p(
    'rhystic-study-pcy-45',
    name: 'Rhystic Study',
    set: 'pcy',
    setName: 'Prophecy',
    number: '45',
    colors: 'U',
    type: 'Enchantment',
    mana: '{2}{U}',
    cmc: 3,
    eur: 4100,
    gameChanger: true,
    hasFoil: false,
    rarity: Rarity.common,
    cardmarketId: 900003,
  );
  static final CardPrint smotheringTithe = _p(
    'smothering-tithe-rna-22',
    name: 'Smothering Tithe',
    set: 'rna',
    setName: 'Ravnica Allegiance',
    number: '22',
    colors: 'W',
    type: 'Enchantment',
    mana: '{3}{W}',
    cmc: 4,
    eur: 2490,
    eurFoil: 3900,
    gameChanger: true,
    cardmarketId: 900004,
  );
  static final CardPrint cyclonicRift = _p(
    'cyclonic-rift-cmm-81',
    name: 'Cyclonic Rift',
    set: 'cmm',
    setName: 'Commander Masters',
    number: '81',
    colors: 'U',
    type: 'Instant',
    mana: '{1}{U}',
    cmc: 2,
    eur: 3100,
    rarity: Rarity.mythic,
    gameChanger: true,
    cardmarketId: 900005,
  );
  static final CardPrint lightningBoltIt = _p(
    'lightning-bolt-clb-187-it',
    name: 'Lightning Bolt',
    printedName: 'Fulmine',
    set: 'clb',
    setName: "Commander Legends: Battle for Baldur's Gate",
    number: '187',
    lang: CardLanguage.it,
    colors: 'R',
    type: 'Instant',
    mana: '{R}',
    cmc: 1,
    eur: 120,
    eurFoil: 350,
    rarity: Rarity.common,
    cardmarketId: 900006,
    legalities: const {
      'commander': 'legal',
      'modern': 'legal',
      'legacy': 'legal',
      'vintage': 'legal',
    },
  );
  static final CardPrint lightningGreaves = _p(
    'lightning-greaves-cmm-389',
    name: 'Lightning Greaves',
    set: 'cmm',
    setName: 'Commander Masters',
    number: '389',
    type: 'Artifact — Equipment',
    mana: '{2}',
    cmc: 2,
    eur: 410,
    rarity: Rarity.uncommon,
    cardmarketId: 900007,
  );
  static final CardPrint toxicDeluge = _p(
    'toxic-deluge-cmm-189',
    name: 'Toxic Deluge',
    set: 'cmm',
    setName: 'Commander Masters',
    number: '189',
    colors: 'B',
    type: 'Sorcery',
    mana: '{2}{B}',
    cmc: 3,
    eur: 1250,
    gameChanger: true,
    cardmarketId: 900008,
  );
  static final CardPrint beastWithin = _p(
    'beast-within-cmm-280',
    name: 'Beast Within',
    set: 'cmm',
    setName: 'Commander Masters',
    number: '280',
    colors: 'G',
    type: 'Instant',
    mana: '{2}{G}',
    cmc: 3,
    eur: 85,
    rarity: Rarity.uncommon,
    cardmarketId: 900009,
  );
  static final CardPrint solRing = _p(
    'sol-ring-cmm-410',
    name: 'Sol Ring',
    set: 'cmm',
    setName: 'Commander Masters',
    number: '410',
    type: 'Artifact',
    mana: '{1}',
    cmc: 1,
    eur: 150,
    rarity: Rarity.uncommon,
    cardmarketId: 900010,
  );
  static final CardPrint atraxa = _p(
    'atraxa-praetors-voice-cmm-1',
    name: "Atraxa, Praetors' Voice",
    set: 'cmm',
    setName: 'Commander Masters',
    number: '1',
    colors: 'WUBG',
    type: 'Legendary Creature — Phyrexian Angel Horror',
    mana: '{G}{W}{U}{B}',
    cmc: 4,
    eur: 1890,
    rarity: Rarity.mythic,
    cardmarketId: 900011,
  );
  static final CardPrint liliana = _p(
    'liliana-dreadhorde-general-war-97',
    name: 'Liliana, Dreadhorde General',
    set: 'war',
    setName: 'War of the Spark',
    number: '97',
    colors: 'B',
    type: 'Legendary Planeswalker — Liliana',
    mana: '{4}{B}{B}',
    cmc: 6,
    eur: 1180,
    rarity: Rarity.mythic,
    cardmarketId: 900012,
  );
  static final CardPrint deepglowSkate = _p(
    'deepglow-skate-cmm-86',
    name: 'Deepglow Skate',
    set: 'cmm',
    setName: 'Commander Masters',
    number: '86',
    colors: 'U',
    type: 'Creature — Fish',
    mana: '{4}{U}',
    cmc: 5,
    eur: 950,
    cardmarketId: 900013,
  );
  static final CardPrint chainVeil = _p(
    'the-chain-veil-m15-215',
    name: 'The Chain Veil',
    set: 'm15',
    setName: 'Magic 2015',
    number: '215',
    type: 'Legendary Artifact',
    mana: '{4}',
    cmc: 4,
    eur: 890,
    rarity: Rarity.mythic,
    cardmarketId: 900014,
  );
  static final CardPrint karnsBastion = _p(
    'karns-bastion-war-248',
    name: "Karn's Bastion",
    set: 'war',
    setName: 'War of the Spark',
    number: '248',
    type: 'Land',
    eur: 320,
    cardmarketId: 900015,
  );
  static final CardPrint gratefulApparition = _p(
    'grateful-apparition-war-17',
    name: 'Grateful Apparition',
    set: 'war',
    setName: 'War of the Spark',
    number: '17',
    colors: 'W',
    type: 'Creature — Spirit',
    mana: '{1}{W}',
    cmc: 2,
    eur: 110,
    rarity: Rarity.uncommon,
    cardmarketId: 900016,
  );
  static final CardPrint evolutionSage = _p(
    'evolution-sage-war-159',
    name: 'Evolution Sage',
    set: 'war',
    setName: 'War of the Spark',
    number: '159',
    colors: 'G',
    type: 'Creature — Elf Druid',
    mana: '{2}{G}',
    cmc: 3,
    eur: 60,
    rarity: Rarity.uncommon,
    cardmarketId: 900017,
  );
  static final CardPrint krenko = _p(
    'krenko-mob-boss-ddt-52',
    name: 'Krenko, Mob Boss',
    set: 'ddt',
    setName: 'Duel Decks: Merfolk vs. Goblins',
    number: '52',
    colors: 'R',
    type: 'Legendary Creature — Goblin Warrior',
    mana: '{2}{R}{R}',
    cmc: 4,
    eur: 240,
    cardmarketId: 900018,
  );
  static final CardPrint goblinWarchief = _p(
    'goblin-warchief-dmr-123',
    name: 'Goblin Warchief',
    set: 'dmr',
    setName: 'Dominaria Remastered',
    number: '123',
    colors: 'R',
    type: 'Creature — Goblin Warrior',
    mana: '{1}{R}{R}',
    cmc: 3,
    eur: 180,
    rarity: Rarity.uncommon,
    cardmarketId: 900019,
  );
  static final CardPrint goblinGuide = _p(
    'goblin-guide-2xm-127',
    name: 'Goblin Guide',
    set: '2xm',
    setName: 'Double Masters',
    number: '127',
    colors: 'R',
    type: 'Creature — Goblin Scout',
    mana: '{R}',
    cmc: 1,
    eur: 390,
    cardmarketId: 900020,
  );
  static final CardPrint monasterySwiftspear = _p(
    'monastery-swiftspear-bro-144',
    name: 'Monastery Swiftspear',
    set: 'bro',
    setName: "The Brothers' War",
    number: '144',
    colors: 'R',
    type: 'Creature — Human Monk',
    mana: '{R}',
    cmc: 1,
    eur: 160,
    rarity: Rarity.uncommon,
    cardmarketId: 900021,
  );
  static final CardPrint lavaSpike = _p(
    'lava-spike-mm3-103',
    name: 'Lava Spike',
    set: 'mm3',
    setName: 'Modern Masters 2017',
    number: '103',
    colors: 'R',
    type: 'Sorcery — Arcane',
    mana: '{R}',
    cmc: 1,
    eur: 30,
    rarity: Rarity.common,
    cardmarketId: 900022,
  );
  static final CardPrint counterspell = _p(
    'counterspell-cmm-79',
    name: 'Counterspell',
    set: 'cmm',
    setName: 'Commander Masters',
    number: '79',
    colors: 'U',
    type: 'Instant',
    mana: '{U}{U}',
    cmc: 2,
    eur: 95,
    rarity: Rarity.common,
    cardmarketId: 900023,
  );
  static final CardPrint arcaneSignet = _p(
    'arcane-signet-cmm-367',
    name: 'Arcane Signet',
    set: 'cmm',
    setName: 'Commander Masters',
    number: '367',
    type: 'Artifact',
    mana: '{2}',
    cmc: 2,
    eur: 70,
    rarity: Rarity.common,
    cardmarketId: 900024,
  );
  static final CardPrint grizzlyBears = _p(
    'grizzly-bears-10e-268',
    name: 'Grizzly Bears',
    set: '10e',
    setName: 'Tenth Edition',
    number: '268',
    colors: 'G',
    type: 'Creature — Bear',
    mana: '{1}{G}',
    cmc: 2,
    eur: 5,
    rarity: Rarity.common,
    cardmarketId: 900025,
  );
  static final CardPrint shock = _p(
    'shock-m19-156',
    name: 'Shock',
    set: 'm19',
    setName: 'Core Set 2019',
    number: '156',
    colors: 'R',
    type: 'Instant',
    mana: '{R}',
    cmc: 1,
    eur: 8,
    rarity: Rarity.common,
    cardmarketId: 900026,
  );

  static final List<CardPrint> prints = [
    rhysticStudy,
    rhysticStudyJ22,
    rhysticStudyPcy,
    smotheringTithe,
    cyclonicRift,
    lightningBoltIt,
    lightningGreaves,
    toxicDeluge,
    beastWithin,
    solRing,
    atraxa,
    liliana,
    deepglowSkate,
    chainVeil,
    karnsBastion,
    gratefulApparition,
    evolutionSage,
    krenko,
    goblinWarchief,
    goblinGuide,
    monasterySwiftspear,
    lavaSpike,
    counterspell,
    arcaneSignet,
    grizzlyBears,
    shock,
  ];

  // -------------------------------------------------------------- Posizioni

  static const StorageLocation binder1 = StorageLocation(
    id: 1,
    name: 'Binder 1',
  );
  static const StorageLocation binder2 = StorageLocation(
    id: 2,
    name: 'Binder 2',
    sortOrder: 1,
  );
  static const StorageLocation blueBox = StorageLocation(
    id: 3,
    name: 'Scatola blu',
    kind: StorageLocationKind.box,
    sortOrder: 2,
  );

  static const List<StorageLocation> locations = [binder1, binder2, blueBox];

  // ------------------------------------------------------------------ Mazzi

  static const int atraxaDeckId = 1;
  static const int burnDeckId = 2;
  static const int krenkoDeckId = 3;

  static final List<Deck> decks = [
    Deck(
      id: atraxaDeckId,
      name: 'Atraxa Superfriends',
      colors: MtgColor.parseSymbols('WUBG'),
      commanderNames: const ["Atraxa, Praetors' Voice"],
      source: DeckSource.moxfield,
      sourceUrl: 'https://www.moxfield.com/decks/demo-atraxa',
      bracket: 3,
      createdAt: now,
      updatedAt: now,
    ),
    Deck(
      id: burnDeckId,
      name: 'Mono-Red Burn',
      format: DeckFormat.modern,
      colors: const [MtgColor.red],
      source: DeckSource.moxfield,
      createdAt: now,
      updatedAt: now,
    ),
    Deck(
      id: krenkoDeckId,
      name: 'Krenko Goblins',
      colors: const [MtgColor.red],
      commanderNames: const ['Krenko, Mob Boss'],
      source: DeckSource.moxfield,
      bracket: 2,
      createdAt: now,
      updatedAt: now,
    ),
  ];

  static final List<DeckEntry> deckEntries = () {
    var id = 0;
    DeckEntry e(
      int deck,
      String name, {
      int qty = 1,
      DeckSection section = DeckSection.mainboard,
    }) => DeckEntry(
      id: ++id,
      deckId: deck,
      cardName: name,
      quantity: qty,
      section: section,
    );
    return [
      e(
        atraxaDeckId,
        "Atraxa, Praetors' Voice",
        section: DeckSection.commander,
      ),
      e(atraxaDeckId, 'Cyclonic Rift'),
      e(atraxaDeckId, 'Toxic Deluge'),
      e(atraxaDeckId, 'Counterspell'),
      e(atraxaDeckId, 'Arcane Signet'),
      e(atraxaDeckId, 'Liliana, Dreadhorde General'),
      e(atraxaDeckId, 'Deepglow Skate'),
      e(atraxaDeckId, 'The Chain Veil'),
      e(atraxaDeckId, "Karn's Bastion"),
      e(atraxaDeckId, 'Grateful Apparition'),
      e(atraxaDeckId, 'Evolution Sage'),
      e(burnDeckId, 'Goblin Guide', qty: 4),
      e(burnDeckId, 'Monastery Swiftspear', qty: 4),
      e(burnDeckId, 'Lava Spike', qty: 4),
      e(krenkoDeckId, 'Krenko, Mob Boss', section: DeckSection.commander),
      e(krenkoDeckId, 'Goblin Warchief'),
    ];
  }();

  // ------------------------------------------------------------- Inventario

  static final List<InventoryItem> inventory = () {
    var id = 0;
    InventoryItem i(
      CardPrint p,
      ItemStatus status, {
      int qty = 1,
      Condition condition = Condition.nearMint,
      StorageLocation? location,
      int? page,
      int? deckId,
      int minutesAgo = 0,
    }) => InventoryItem(
      id: ++id,
      cardPrint: p,
      language: p.lang,
      condition: condition,
      location: location,
      page: page,
      quantity: qty,
      status: status,
      deckId: deckId,
      addedAt: now.subtract(Duration(minutes: minutesAgo)),
    );
    return [
      i(rhysticStudy, ItemStatus.toSell, location: binder2, page: 14),
      i(
        smotheringTithe,
        ItemStatus.toSell,
        condition: Condition.excellent,
        location: binder2,
        page: 14,
        minutesAgo: 1,
      ),
      i(cyclonicRift, ItemStatus.inDeck, deckId: atraxaDeckId, minutesAgo: 2),
      i(
        lightningBoltIt,
        ItemStatus.toSell,
        qty: 3,
        location: blueBox,
        minutesAgo: 3,
      ),
      i(
        lightningGreaves,
        ItemStatus.toKeep,
        condition: Condition.excellent,
        location: binder1,
        page: 3,
        minutesAgo: 4,
      ),
      i(toxicDeluge, ItemStatus.inDeck, deckId: atraxaDeckId, minutesAgo: 5),
      i(beastWithin, ItemStatus.toSell, location: blueBox, minutesAgo: 6),
      i(atraxa, ItemStatus.inDeck, deckId: atraxaDeckId, minutesAgo: 7),
      i(krenko, ItemStatus.inDeck, deckId: krenkoDeckId, minutesAgo: 8),
      i(goblinWarchief, ItemStatus.inDeck, deckId: krenkoDeckId, minutesAgo: 9),
      i(
        goblinGuide,
        ItemStatus.inDeck,
        qty: 4,
        deckId: burnDeckId,
        minutesAgo: 10,
      ),
      i(solRing, ItemStatus.sold, minutesAgo: 60),
      i(counterspell, ItemStatus.pendingConfirm, qty: 2, minutesAgo: 30),
      i(arcaneSignet, ItemStatus.pendingConfirm, qty: 10, minutesAgo: 31),
      i(
        grizzlyBears,
        ItemStatus.bulk,
        qty: 10,
        location: blueBox,
        minutesAgo: 90,
      ),
      i(shock, ItemStatus.bulk, qty: 8, location: blueBox, minutesAgo: 91),
    ];
  }();

  // ----------------------------------------------------------------- Vendite

  static final List<SaleEvent> sales = [
    SaleEvent(
      id: 1,
      marketplace: Marketplace.cardtrader,
      externalOrderId: 'demo-order-1',
      inventoryItemId: 12,
      cardName: 'Sol Ring',
      unitPrice: const Money(150),
      soldAt: now.subtract(const Duration(hours: 2)),
    ),
  ];

  /// Nome utente del saluto in Home.
  static const String userName = 'Davide';
}
