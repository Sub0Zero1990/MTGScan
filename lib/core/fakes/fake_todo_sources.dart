import 'dart:async';

import '../contracts/contracts.dart';
import '../domain/domain.dart';
import '../l10n/l10n.dart';
import '../router/routes.dart';
import '../utils/streams.dart';

/// "12 carte da confermare – Dall'ultima scansione a raffica".
class PendingConfirmTodoSource implements TodoSource {
  PendingConfirmTodoSource(this.inventory);

  final InventoryRepository inventory;

  @override
  String get id => 'scan';

  @override
  Stream<List<TodoItem>> watch() => inventory.watchStats().map((stats) {
    final n = stats.count(ItemStatus.pendingConfirm);
    if (n == 0) return const <TodoItem>[];
    return [
      TodoItem(
        id: '$id:pending',
        kind: TodoKind.confirmScans,
        title: coreL10nIt.todoPendingConfirmTitle(n),
        subtitle: coreL10nIt.todoPendingConfirmSubtitle,
        route: AppRoutes.confirm(),
        priority: 10,
      ),
    ];
  });
}

/// "Sol Ring venduta su CardTrader – Rimuovila da Cardmarket".
class SalesTodoSource implements TodoSource {
  SalesTodoSource(this.sales);

  final SalesRepository sales;

  @override
  String get id => 'sales';

  @override
  Stream<List<TodoItem>> watch() => sales
      .watchSales(unresolvedOnly: true)
      .map(
        (list) => [
          for (final s in list)
            TodoItem(
              id: '$id:${s.id}',
              kind: TodoKind.removeListing,
              title: coreL10nIt.todoSaleTitle(
                s.cardName,
                s.marketplace.displayName,
              ),
              subtitle: coreL10nIt.todoSaleSubtitle(
                _other(s.marketplace).displayName,
              ),
              route: AppRoutes.listings,
              priority: 20,
              createdAt: s.soldAt,
            ),
        ],
      );

  static Marketplace _other(Marketplace m) => m == Marketplace.cardtrader
      ? Marketplace.cardmarket
      : Marketplace.cardtrader;
}

/// "Atraxa Superfriends – 8 carte mancanti".
class DeckMissingTodoSource implements TodoSource {
  DeckMissingTodoSource({required this.decks, required this.completion});

  final DeckRepository decks;
  final DeckCompletionService completion;

  @override
  String get id => 'decks';

  @override
  Stream<List<TodoItem>> watch() => decks.watchDecks().switchMap((list) {
    if (list.isEmpty) return Stream.value(const <TodoItem>[]);
    return combineLatestList([
      for (final d in list)
        completion
            .watchDeckCompletion(d.id)
            .map(
              (c) => c.isComplete
                  ? null
                  : TodoItem(
                      id: '$id:${d.id}',
                      kind: TodoKind.deckMissing,
                      title: d.name,
                      subtitle: coreL10nIt.todoDeckMissingSubtitle(
                        c.missingCount,
                      ),
                      route: AppRoutes.deck(d.id),
                      priority: 30,
                    ),
            ),
    ]).map((items) => items.whereType<TodoItem>().toList());
  });
}
