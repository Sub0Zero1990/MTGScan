// OWNER: WP-H (fonti "Da fare"). La Home (WP-C) legge solo
// [todoItemsProvider].
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../contracts/contracts.dart';
import '../domain/domain.dart';
import '../fakes/fakes.dart';
import '../utils/streams.dart';
import 'deck_providers.dart';
import 'inventory_providers.dart';
import 'marketplace_providers.dart';

/// Carte da confermare dalla scansione a raffica.
final scanTodoSourceProvider = Provider<TodoSource>(
  (ref) => PendingConfirmTodoSource(ref.watch(inventoryRepositoryProvider)),
);

/// Vendite da rimuovere dall'altro marketplace.
final salesTodoSourceProvider = Provider<TodoSource>(
  (ref) => SalesTodoSource(ref.watch(salesRepositoryProvider)),
);

/// Mazzi con carte mancanti.
final deckTodoSourceProvider = Provider<TodoSource>(
  (ref) => DeckMissingTodoSource(
    decks: ref.watch(deckRepositoryProvider),
    completion: ref.watch(deckCompletionServiceProvider),
  ),
);

/// Registro delle fonti. Per aggiungere una fonte: creare il provider qui
/// sopra e aggiungerlo a questa lista (solo WP-H).
final todoSourcesProvider = Provider<List<TodoSource>>(
  (ref) => [
    ref.watch(scanTodoSourceProvider),
    ref.watch(salesTodoSourceProvider),
    ref.watch(deckTodoSourceProvider),
  ],
);

/// Voci "Da fare" unite e ordinate per priorità.
final todoItemsProvider = StreamProvider<List<TodoItem>>((ref) {
  final sources = ref.watch(todoSourcesProvider);
  return combineLatestList([for (final s in sources) s.watch()]).map(
    (lists) =>
        [for (final l in lists) ...l]
          ..sort((a, b) => a.priority.compareTo(b.priority)),
  );
});
