import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/contracts/contracts.dart';
import '../../../core/di/providers.dart';
import '../../../core/domain/domain.dart';
import '../../../core/utils/streams.dart';

/// Chip di filtro della schermata Inventario.
enum InventoryTab {
  /// Tutte le carte possedute (escluse le vendute).
  all(null),
  toSell({ItemStatus.toSell}),
  toKeep({ItemStatus.toKeep}),
  inDeck({ItemStatus.inDeck}),

  /// Solo le carte "Da confermare": non è un chip, si attiva dalla barra
  /// "N carte da confermare" sopra la lista.
  pending({ItemStatus.pendingConfirm});

  const InventoryTab(this.statuses);

  /// I chip della riga dei filtri.
  static const chips = [all, toSell, toKeep, inDeck];

  /// `null` = [ItemStatus.owned].
  final Set<ItemStatus>? statuses;
}

/// Stato dei filtri (chip + ricerca) della schermata Inventario.
class InventoryViewFilter {
  const InventoryViewFilter({this.tab = InventoryTab.all, this.query = ''});

  final InventoryTab tab;
  final String query;

  InventoryFilter get repositoryFilter =>
      InventoryFilter(statuses: tab.statuses, query: query.trim());

  InventoryViewFilter copyWith({InventoryTab? tab, String? query}) =>
      InventoryViewFilter(tab: tab ?? this.tab, query: query ?? this.query);

  @override
  bool operator ==(Object other) =>
      other is InventoryViewFilter && other.tab == tab && other.query == query;

  @override
  int get hashCode => Object.hash(tab, query);
}

class InventoryViewFilterNotifier extends Notifier<InventoryViewFilter> {
  @override
  InventoryViewFilter build() => const InventoryViewFilter();

  void selectTab(InventoryTab tab) => state = state.copyWith(tab: tab);

  void search(String query) => state = state.copyWith(query: query);
}

final inventoryViewFilterProvider =
    NotifierProvider<InventoryViewFilterNotifier, InventoryViewFilter>(
      InventoryViewFilterNotifier.new,
    );

/// Una riga della lista Inventario con il prezzo mostrato e, per le carte
/// in mazzo, il nome del mazzo.
class InventoryRow {
  const InventoryRow({required this.item, this.unitPrice, this.deckName});

  final InventoryItem item;

  /// Prezzo unitario: quello scelto dall'utente oppure il riferimento di
  /// mercato (`PriceSnapshot.reference`, già corretto per condizione).
  final Money? unitPrice;
  final String? deckName;
}

/// Prezzo unitario mostrato per una riga: `askingPrice` se impostato,
/// altrimenti il riferimento del [PriceSnapshot].
Money? displayPrice(InventoryItem item, PriceSnapshot? snapshot) =>
    item.askingPrice ?? snapshot?.reference;

/// Righe dell'Inventario filtrate, con prezzi (via [PriceService]) e nomi dei
/// mazzi. Reattivo a inventario e mazzi.
final inventoryRowsProvider = StreamProvider.autoDispose<List<InventoryRow>>((
  ref,
) {
  final filter = ref.watch(inventoryViewFilterProvider).repositoryFilter;
  return watchInventoryRows(
    inventory: ref.watch(inventoryRepositoryProvider),
    prices: ref.watch(priceServiceProvider),
    decks: ref.watch(deckRepositoryProvider),
    filter: filter,
  );
});

/// Composizione riusabile (anche nei test) di righe, prezzi e mazzi.
Stream<List<InventoryRow>> watchInventoryRows({
  required InventoryRepository inventory,
  required PriceService prices,
  required DeckRepository decks,
  InventoryFilter filter = InventoryFilter.all,
}) =>
    combineLatestList<Object>([
      inventory.watchItems(filter),
      decks.watchDecks(),
    ]).asyncMap((values) async {
      final items = values[0] as List<InventoryItem>;
      final deckNames = {for (final d in values[1] as List<Deck>) d.id: d.name};
      final snapshots = await prices.snapshotsForItems(items);
      return [
        for (final i in items)
          InventoryRow(
            item: i,
            unitPrice: displayPrice(i, snapshots[i.id]),
            deckName: i.deckId == null ? null : deckNames[i.deckId],
          ),
      ];
    });

/// Conteggi per stato (Home e titolo dell'Inventario).
final inventoryStatsProvider = StreamProvider.autoDispose<InventoryStats>(
  (ref) => ref.watch(inventoryRepositoryProvider).watchStats(),
);

/// Una singola riga (dettaglio).
final inventoryItemProvider = StreamProvider.autoDispose
    .family<InventoryItem?, int>(
      (ref, id) => ref.watch(inventoryRepositoryProvider).watchItem(id),
    );

/// Prezzi di una copia (dettaglio).
final inventoryItemPriceProvider = FutureProvider.autoDispose
    .family<PriceSnapshot, InventoryItem>(
      (ref, item) => ref
          .watch(priceServiceProvider)
          .snapshot(item.cardPrint, foil: item.foil, condition: item.condition),
    );

/// Posizioni (Posizioni, selettore, dettaglio).
final storageLocationsProvider =
    StreamProvider.autoDispose<List<StorageLocation>>(
      (ref) => ref.watch(inventoryRepositoryProvider).watchLocations(),
    );

/// Copie possedute per posizione (sottotitolo "N carte" in Posizioni).
final cardsPerLocationProvider = StreamProvider.autoDispose<Map<int, int>>(
  (ref) => ref.watch(inventoryRepositoryProvider).watchItems().map((items) {
    final out = <int, int>{};
    for (final i in items) {
      final id = i.location?.id;
      if (id != null) out[id] = (out[id] ?? 0) + i.quantity;
    }
    return out;
  }),
);

/// Mazzi (scelta del mazzo per lo stato "In mazzo").
final inventoryDecksProvider = StreamProvider.autoDispose<List<Deck>>(
  (ref) => ref.watch(deckRepositoryProvider).watchDecks(),
);
