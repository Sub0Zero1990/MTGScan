import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/core/utils/text.dart';
import 'package:mtg_scanner/features/decks/domain/deck_analysis.dart';
import 'package:mtg_scanner/features/decks/domain/deck_holdings.dart';
import 'package:mtg_scanner/features/decks/domain/deck_upgrades.dart';

import '../../fakes/fakes.dart';

CardPrint _card(
  String name, {
  String identity = '',
  bool gameChanger = false,
  Map<String, String> legalities = const {
    'commander': 'legal',
    'modern': 'legal',
    'vintage': 'legal',
  },
  String type = 'Instant',
  int? eur,
}) => CardPrint(
  scryfallId: 'id-$name',
  oracleName: name,
  setCode: 'tst',
  setName: 'Test Set',
  collectorNumber: '1',
  colorIdentity: MtgColor.parseSymbols(identity),
  colors: MtgColor.parseSymbols(identity),
  gameChanger: gameChanger,
  legalities: legalities,
  typeLine: type,
  priceEur: eur == null ? null : Money(eur),
);

Map<String, CardPrint> _byKey(Iterable<CardPrint> prints) => {
  for (final p in prints) cardNameKey(p.oracleName): p,
};

List<DeckEntryDraft> _entries(
  Iterable<CardPrint> prints, {
  CardPrint? commander,
}) => [
  if (commander != null)
    DeckEntryDraft(
      cardName: commander.oracleName,
      section: DeckSection.commander,
    ),
  for (final p in prints) DeckEntryDraft(cardName: p.oracleName),
];

void main() {
  group('bracket stimato', () {
    BracketEstimate estimate(List<CardPrint> cards) =>
        DeckAnalyzer.estimateBracket(
          entries: _entries(cards),
          printsByKey: _byKey(cards),
        );

    test('nessuna carta "pesante" → 2, con motivi', () {
      final e = estimate([_card('Grizzly Bears'), _card('Shock')]);
      expect(e.bracket, 2);
      expect(e.reasons.map((r) => r.kind), [
        BracketReasonKind.noRestrictedCards,
        BracketReasonKind.intentNotEstimated,
      ]);
    });

    test('1–3 Game Changer (flag Scryfall) → 3', () {
      final e = estimate([
        _card('Rhystic Study', gameChanger: true),
        _card('Cyclonic Rift', gameChanger: true),
        _card('Shock'),
      ]);
      expect(e.bracket, 3);
      expect(e.cardsFor(BracketReasonKind.gameChangers), [
        'Rhystic Study',
        'Cyclonic Rift',
      ]);
    });

    test('più di 3 Game Changer → 4', () {
      final e = estimate([
        for (var i = 0; i < 4; i++) _card('GC $i', gameChanger: true),
      ]);
      expect(e.bracket, 4);
      expect(e.cardsFor(BracketReasonKind.tooManyGameChangers), hasLength(4));
    });

    test('mass land denial (lista curata) → 4 anche senza Game Changer', () {
      final e = estimate([_card('Armageddon'), _card('Shock')]);
      expect(e.bracket, 4);
      expect(e.cardsFor(BracketReasonKind.massLandDenial), ['Armageddon']);
      // Il confronto usa cardNameKey (prima faccia, accenti, maiuscole).
      expect(estimate([_card('boom // bust')]).bracket, 4);
    });

    test('turni extra: pochi restano un motivo, più di 3 → 4', () {
      final few = estimate([_card('Time Warp'), _card('Temporal Mastery')]);
      expect(few.bracket, 2);
      expect(few.cardsFor(BracketReasonKind.extraTurns), hasLength(2));
      final many = estimate([
        _card('Time Warp'),
        _card('Temporal Mastery'),
        _card('Nexus of Fate'),
        _card('Expropriate'),
      ]);
      expect(many.bracket, 4);
      expect(many.cardsFor(BracketReasonKind.manyExtraTurns), hasLength(4));
    });

    test(
      'side e maybeboard non contano; copie duplicate contate una volta',
      () {
        final gc = _card('Smothering Tithe', gameChanger: true);
        final e = DeckAnalyzer.estimateBracket(
          entries: [
            DeckEntryDraft(
              cardName: gc.oracleName,
              section: DeckSection.sideboard,
            ),
            const DeckEntryDraft(
              cardName: 'Armageddon',
              section: DeckSection.maybeboard,
            ),
          ],
          printsByKey: _byKey([gc, _card('Armageddon')]),
        );
        expect(e.bracket, 2);
      },
    );

    test('dati demo: Atraxa ha 2 Game Changer → bracket 3', () {
      final entries = [
        for (final e in DemoData.deckEntries.where(
          (e) => e.deckId == DemoData.atraxaDeckId,
        ))
          DeckEntryDraft(cardName: e.cardName, section: e.section),
      ];
      final e = DeckAnalyzer.estimateBracket(
        entries: entries,
        printsByKey: _byKey(DemoData.prints),
      );
      expect(e.bracket, 3);
      expect(e.cardsFor(BracketReasonKind.gameChangers), [
        'Cyclonic Rift',
        'Toxic Deluge',
      ]);
    });
  });

  group('legalità', () {
    final commander = _card(
      "Atraxa, Praetors' Voice",
      identity: 'WUBG',
      type: 'Legendary Creature',
    );

    List<CardPrint> filler(int n, {String identity = ''}) => [
      for (var i = 0; i < n; i++) _card('Filler $i', identity: identity),
    ];

    test('Commander valido: 100 carte, singleton, identità rispettata', () {
      final cards = filler(99, identity: 'U');
      final l = DeckAnalyzer.legality(
        format: DeckFormat.commander,
        entries: _entries(cards, commander: commander),
        printsByKey: _byKey([commander, ...cards]),
      );
      expect(l.status, LegalityStatus.legal);
      expect(l.issues, isEmpty);
    });

    test('Commander: bandite, copie, identità, taglia', () {
      final banned = _card(
        'Black Lotus',
        legalities: const {'commander': 'banned'},
      );
      final red = _card('Lightning Bolt', identity: 'R');
      final l = DeckAnalyzer.legality(
        format: DeckFormat.commander,
        entries: [
          ..._entries([banned, red], commander: commander),
          const DeckEntryDraft(cardName: 'Sol Ring', quantity: 2),
          const DeckEntryDraft(cardName: 'Island', quantity: 30),
          const DeckEntryDraft(cardName: 'Relentless Rats', quantity: 20),
        ],
        printsByKey: _byKey([
          commander,
          banned,
          red,
          _card('Sol Ring'),
          _card('Island', type: 'Basic Land — Island'),
          _card('Relentless Rats', identity: 'B'),
        ]),
      );
      expect(l.status, LegalityStatus.notLegal);
      expect(
        l.issues,
        containsAll([
          const LegalityIssue(LegalityIssueKind.banned, card: 'Black Lotus'),
          const LegalityIssue(
            LegalityIssueKind.tooManyCopies,
            card: 'Sol Ring',
            count: 2,
          ),
          const LegalityIssue(
            LegalityIssueKind.colorIdentity,
            card: 'Lightning Bolt',
          ),
          const LegalityIssue(LegalityIssueKind.deckSize, count: 55),
        ]),
      );
      // Terre base e "qualsiasi numero di copie" non sono errori.
      expect(
        l.issues.where(
          (i) => i.card == 'Island' || i.card == 'Relentless Rats',
        ),
        isEmpty,
      );
    });

    test('Commander senza comandante', () {
      final l = DeckAnalyzer.legality(
        format: DeckFormat.commander,
        entries: _entries(filler(100)),
        printsByKey: _byKey(filler(100)),
      );
      expect(
        l.issues,
        contains(const LegalityIssue(LegalityIssueKind.noCommander)),
      );
    });

    test(
      'Modern: 60 carte, max 4 copie, sideboard ≤ 15, carte non verificate',
      () {
        final bolt = _card('Lightning Bolt', identity: 'R');
        final entries = [
          DeckEntryDraft(cardName: bolt.oracleName, quantity: 5),
          for (var i = 0; i < 55; i++) DeckEntryDraft(cardName: 'Filler $i'),
          const DeckEntryDraft(
            cardName: 'Shock',
            quantity: 16,
            section: DeckSection.sideboard,
          ),
        ];
        final l = DeckAnalyzer.legality(
          format: DeckFormat.modern,
          entries: entries,
          printsByKey: _byKey([bolt, ...filler(55)]),
        );
        expect(l.issues, [
          const LegalityIssue(
            LegalityIssueKind.tooManyCopies,
            card: 'Lightning Bolt',
            count: 5,
          ),
          const LegalityIssue(LegalityIssueKind.sideboardSize, count: 16),
        ]);
        expect(l.unresolved, ['Shock']);

        final ok = DeckAnalyzer.legality(
          format: DeckFormat.modern,
          entries: [
            DeckEntryDraft(cardName: bolt.oracleName, quantity: 4),
            for (var i = 0; i < 56; i++) DeckEntryDraft(cardName: 'Filler $i'),
          ],
          printsByKey: _byKey([bolt, ...filler(56)]),
        );
        expect(ok.status, LegalityStatus.legal);
      },
    );

    test('carta non risolta → stato "non verificato"', () {
      final l = DeckAnalyzer.legality(
        format: DeckFormat.modern,
        entries: [
          for (var i = 0; i < 60; i++) DeckEntryDraft(cardName: 'Filler $i'),
          const DeckEntryDraft(cardName: 'Carta Inventata'),
        ],
        printsByKey: _byKey(filler(60)),
      );
      expect(l.status, LegalityStatus.unknown);
      expect(l.unresolved, ['Carta Inventata']);
    });

    test('Vintage: carta ristretta in 2 copie', () {
      final lotus = _card(
        'Black Lotus',
        legalities: const {'vintage': 'restricted'},
      );
      final l = DeckAnalyzer.legality(
        format: DeckFormat.vintage,
        entries: [
          DeckEntryDraft(cardName: lotus.oracleName, quantity: 2),
          for (var i = 0; i < 58; i++) DeckEntryDraft(cardName: 'Filler $i'),
        ],
        printsByKey: _byKey([lotus, ...filler(58)]),
      );
      expect(l.issues.single.kind, LegalityIssueKind.tooManyCopies);
    });

    test('identità di colore: dei comandanti o di tutte le carte', () {
      final cards = [_card('A', identity: 'R'), _card('B', identity: 'G')];
      expect(
        DeckAnalyzer.colorIdentity(
          entries: _entries(cards, commander: commander),
          printsByKey: _byKey([commander, ...cards]),
          commanderOnly: true,
        ),
        MtgColor.parseSymbols('WUBG'),
      );
      expect(
        DeckAnalyzer.colorIdentity(
          entries: _entries(cards),
          printsByKey: _byKey(cards),
        ),
        MtgColor.parseSymbols('RG'),
      );
    });
  });

  group('upgrade', () {
    InventoryItem item(int id, CardPrint p, ItemStatus s, {int qty = 1}) =>
        InventoryItem(
          id: id,
          cardPrint: p,
          language: CardLanguage.en,
          quantity: qty,
          status: s,
          addedAt: DemoData.now,
        );

    test('carte possedute fuori dal mazzo, nei colori, ordinate', () {
      final gc = _card('Rhystic Study', identity: 'U', gameChanger: true);
      final staple = _card('Counterspell', identity: 'U', eur: 95);
      final value = _card('Deepglow Skate', identity: 'U', eur: 950);
      final cheap = _card('Cheap Blue', identity: 'U', eur: 10);
      final offColor = _card('Lightning Bolt', identity: 'R', eur: 500);
      final inDeck = _card('Already In', identity: 'U', eur: 900);
      final banned = _card(
        'Banned Blue',
        identity: 'U',
        eur: 900,
        legalities: const {'commander': 'banned'},
      );
      final basic = _card('Island', type: 'Basic Land — Island', eur: 900);
      final list = DeckUpgrades.suggest(
        format: DeckFormat.commander,
        entries: [DeckEntryDraft(cardName: inDeck.oracleName)],
        items: [
          item(1, value, ItemStatus.toSell),
          item(2, staple, ItemStatus.toKeep, qty: 2),
          item(3, gc, ItemStatus.toSell),
          item(4, cheap, ItemStatus.toKeep),
          item(5, offColor, ItemStatus.toKeep),
          item(6, inDeck, ItemStatus.toKeep),
          item(7, banned, ItemStatus.toKeep),
          item(8, basic, ItemStatus.toKeep),
          item(9, value, ItemStatus.pendingConfirm),
        ],
        identity: MtgColor.parseSymbols('U'),
        bracket: const BracketEstimate(
          bracket: 2,
          reasons: [BracketReason(BracketReasonKind.noRestrictedCards)],
        ),
      );
      expect(list.map((s) => (s.cardPrint.oracleName, s.reason)), [
        ('Rhystic Study', UpgradeReason.gameChanger),
        ('Counterspell', UpgradeReason.staple),
        ('Deepglow Skate', UpgradeReason.value),
      ]);
      expect(list.first.bracketAfter, 3);
      expect(list[1].ownedQuantity, 2);
      expect(list[2].ownedQuantity, 1); // la pendingConfirm non conta
    });
  });

  group('carte protette (holdings)', () {
    test('copre le richieste nell\'ordine: mazzo, tenere, altro mazzo, '
        'vendere', () {
      InventoryItem i(int id, ItemStatus s, {int qty = 1, int? deckId}) =>
          InventoryItem(
            id: id,
            cardPrint: DemoData.solRing,
            language: CardLanguage.en,
            quantity: qty,
            status: s,
            deckId: deckId,
            addedAt: DemoData.now.add(Duration(minutes: id)),
          );
      final held = DeckHoldings.of(
        deckId: 1,
        entries: const [
          DeckEntry(id: 1, deckId: 1, cardName: 'Sol Ring', quantity: 4),
          DeckEntry(
            id: 2,
            deckId: 1,
            cardName: 'Sol Ring',
            section: DeckSection.sideboard,
          ),
          DeckEntry(id: 3, deckId: 1, cardName: 'Missing Card'),
        ],
        items: [
          i(1, ItemStatus.toSell, qty: 3),
          i(2, ItemStatus.inDeck, deckId: 2),
          i(3, ItemStatus.toKeep),
          i(4, ItemStatus.inDeck, deckId: 1),
          i(5, ItemStatus.sold, qty: 5),
        ],
      );
      expect(held.map((h) => (h.status, h.quantity, h.otherDeck)), [
        (ItemStatus.inDeck, 1, false),
        (ItemStatus.toKeep, 1, false),
        (ItemStatus.inDeck, 1, true),
        (ItemStatus.toSell, 1, false),
      ]);
    });
  });
}
