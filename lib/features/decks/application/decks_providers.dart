import 'dart:async';

import 'package:drift/drift.dart' show OrderingTerm;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/contracts/contracts.dart';
import '../../../core/di/providers.dart';
import '../../../core/domain/domain.dart';
import '../../../core/utils/streams.dart';
import '../../../core/utils/text.dart';
import '../domain/deck_analysis.dart';
import '../domain/deck_holdings.dart';
import '../domain/deck_upgrades.dart';
import 'deck_print_resolver.dart';

/// Un mazzo con il suo completamento (card della pagina Mazzi).
class DeckOverview {
  const DeckOverview({required this.deck, required this.completion});

  final Deck deck;
  final DeckCompletion completion;
}

/// Risolve i nomi delle liste in stampe (cache in memoria per la sessione).
final deckPrintResolverProvider = Provider<DeckPrintResolver>(
  (ref) => DeckPrintResolver(ref.watch(catalogRepositoryProvider)),
);

/// Mazzi con completamento, reattivo a mazzi, liste, inventario e prezzi.
final deckOverviewsProvider = StreamProvider.autoDispose<List<DeckOverview>>((
  ref,
) {
  final decks = ref.watch(deckRepositoryProvider);
  final completion = ref.watch(deckCompletionServiceProvider);
  return decks.watchDecks().switchMap((list) {
    if (list.isEmpty) return Stream.value(const <DeckOverview>[]);
    return combineLatestList([
      for (final d in list) completion.watchDeckCompletion(d.id),
    ]).map(
      (cs) => [
        for (var i = 0; i < list.length; i++)
          DeckOverview(deck: list[i], completion: cs[i]),
      ],
    );
  });
});

/// Copie possedute che i mazzi protetti tengono fuori dagli annunci:
/// per ogni carta richiesta, il minimo tra copie richieste e possedute.
final protectedOutOfListingsProvider = StreamProvider.autoDispose<int>((ref) {
  final decks = ref.watch(deckRepositoryProvider);
  final inventory = ref.watch(inventoryRepositoryProvider);
  return combineLatestList<Object>([
    decks.watchProtectedRequirements(),
    inventory.watchItems(),
  ]).map((v) {
    final req = v[0] as Map<String, DeckRequirement>;
    final items = v[1] as List<InventoryItem>;
    final owned = <String, int>{};
    for (final i in items.where((i) => ItemStatus.owned.contains(i.status))) {
      final k = cardNameKey(i.cardPrint.oracleName);
      owned[k] = (owned[k] ?? 0) + i.quantity;
    }
    var total = 0;
    for (final MapEntry(key: k, value: r) in req.entries) {
      final have = owned[k] ?? 0;
      total += have < r.quantity ? have : r.quantity;
    }
    return total;
  });
});

/// Idee di mazzo dell'ultima generazione salvate da WP-G nella tabella
/// `ai_deck_ideas` (sola lettura): righe con la stessa richiesta della più
/// recente e create entro un minuto da essa. 0 = nessuna idea.
///
/// Lettura singola (non `watch`): si rilegge a ogni apertura della pagina
/// Mazzi (autoDispose) e non lascia timer degli stream Drift nei test.
final deckIdeasCountProvider = FutureProvider.autoDispose<int>((ref) async {
  final db = ref.watch(appDatabaseProvider);
  final rows = await (db.select(
    db.aiDeckIdeas,
  )..orderBy([(t) => OrderingTerm.desc(t.createdAt)])).get();
  if (rows.isEmpty) return 0;
  final latest = rows.first;
  final from = latest.createdAt.subtract(const Duration(minutes: 1));
  return rows
      .where(
        (r) =>
            r.requestJson == latest.requestJson && !r.createdAt.isBefore(from),
      )
      .length;
});

final deckProvider = StreamProvider.autoDispose.family<Deck?, int>(
  (ref, id) => ref.watch(deckRepositoryProvider).watchDeck(id),
);

final deckEntriesProvider = StreamProvider.autoDispose
    .family<List<DeckEntry>, int>(
      (ref, id) => ref.watch(deckRepositoryProvider).watchEntries(id),
    );

final deckCompletionProvider = StreamProvider.autoDispose
    .family<DeckCompletion, int>(
      (ref, id) =>
          ref.watch(deckCompletionServiceProvider).watchDeckCompletion(id),
    );

/// Bracket stimato, legalità e identità di colore di un mazzo salvato.
final deckAnalysisProvider = StreamProvider.autoDispose
    .family<DeckAnalysis, int>((ref, id) {
      final repo = ref.watch(deckRepositoryProvider);
      final resolver = ref.watch(deckPrintResolverProvider);
      return combineLatestList<Object?>([
        repo.watchDeck(id),
        repo.watchEntries(id),
      ]).where((v) => v[0] != null).asyncMap((v) async {
        final deck = v[0]! as Deck;
        final entries = toDrafts(v[1]! as List<DeckEntry>);
        return DeckAnalyzer.analyze(
          format: deck.format,
          entries: entries,
          printsByKey: await resolver.resolve(entries),
        );
      });
    });

/// Copie possedute che coprono il mazzo (tab "Protette").
final deckHeldCardsProvider = StreamProvider.autoDispose
    .family<List<HeldCard>, int>((ref, id) {
      final repo = ref.watch(deckRepositoryProvider);
      final inventory = ref.watch(inventoryRepositoryProvider);
      return combineLatestList<Object>([
        repo.watchEntries(id),
        inventory.watchItems(),
      ]).map(
        (v) => DeckHoldings.of(
          deckId: id,
          entries: v[0] as List<DeckEntry>,
          items: v[1] as List<InventoryItem>,
        ),
      );
    });

/// Suggerimenti "Upgrade" dalla collezione.
final deckUpgradesProvider = StreamProvider.autoDispose
    .family<List<UpgradeSuggestion>, int>((ref, id) {
      final repo = ref.watch(deckRepositoryProvider);
      final inventory = ref.watch(inventoryRepositoryProvider);
      final resolver = ref.watch(deckPrintResolverProvider);
      return combineLatestList<Object?>([
        repo.watchDeck(id),
        repo.watchEntries(id),
        inventory.watchItems(),
      ]).where((v) => v[0] != null).asyncMap((v) async {
        final deck = v[0]! as Deck;
        final entries = toDrafts(v[1]! as List<DeckEntry>);
        final prints = await resolver.resolve(entries);
        final analysis = DeckAnalyzer.analyze(
          format: deck.format,
          entries: entries,
          printsByKey: prints,
        );
        return DeckUpgrades.suggest(
          format: deck.format,
          entries: entries,
          items: v[2]! as List<InventoryItem>,
          identity: analysis.colors.isNotEmpty ? analysis.colors : deck.colors,
          bracket: analysis.bracket,
        );
      });
    });

List<DeckEntryDraft> toDrafts(List<DeckEntry> entries) => [
  for (final e in entries)
    DeckEntryDraft(
      cardName: e.cardName,
      quantity: e.quantity,
      section: e.section,
      scryfallId: e.scryfallId,
      setCode: e.setCode,
      collectorNumber: e.collectorNumber,
      foil: e.foil,
    ),
];

/// Condivisione testo (share sheet di sistema). Override nei test.
typedef TextSharer = Future<void> Function(String text, {String? subject});

final textSharerProvider = Provider<TextSharer>(
  (ref) =>
      (text, {subject}) async =>
          SharePlus.instance.share(ShareParams(text: text, subject: subject)),
);
