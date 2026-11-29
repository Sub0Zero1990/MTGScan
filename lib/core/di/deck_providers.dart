// OWNER: WP-F (mazzi).
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/decks/data/deck_inventory_sync.dart';
import '../../features/decks/data/drift_deck_repository.dart';
import '../../features/decks/data/inventory_deck_completion_service.dart';
import '../../features/decks/data/text_deck_importer.dart';
import '../contracts/contracts.dart';
import 'catalog_providers.dart';
import 'core_providers.dart';
import 'inventory_providers.dart';
import 'pricing_providers.dart';

/// Repository Drift; `deleteDeck` libera da sé le copie `inDeck` del mazzo
/// tramite l'inventario (nessun chiamante può dimenticarlo).
final deckRepositoryProvider = Provider<DeckRepository>(
  (ref) => DriftDeckRepository(
    db: ref.watch(appDatabaseProvider),
    clock: ref.watch(clockProvider),
    inventory: ref.watch(inventoryRepositoryProvider),
  ),
);

final deckCompletionServiceProvider = Provider<DeckCompletionService>(
  (ref) => InventoryDeckCompletionService(
    decks: ref.watch(deckRepositoryProvider),
    inventory: ref.watch(inventoryRepositoryProvider),
    catalog: ref.watch(catalogRepositoryProvider),
    prices: ref.watch(priceServiceProvider),
  ),
);

/// Client HTTP per l'import da link (Moxfield). Override nei test.
final deckHttpClientProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 20),
    ),
  );
  ref.onDispose(dio.close);
  return dio;
});

final deckImporterProvider = Provider<DeckImporter>(
  (ref) => TextDeckImporter(dio: ref.watch(deckHttpClientProvider)),
);

/// Sincronizzazione dello stato `inDeck` dell'inventario con le liste dei
/// mazzi (API non condivisa di WP-F, ARCHITECTURE §4.2).
final deckInventorySyncProvider = Provider<DeckInventorySync>(
  (ref) => DeckInventorySync(
    inventory: ref.watch(inventoryRepositoryProvider),
    decks: ref.watch(deckRepositoryProvider),
  ),
);
