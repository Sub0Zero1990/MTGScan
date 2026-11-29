// OWNER: WP-A (catalogo). Unico file da modificare per collegare
// l'implementazione reale: sostituire il fake mantenendo nome e tipo.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/catalog/data/scryfall/scryfall_client.dart';
import '../../features/catalog/data/scryfall_catalog_repository.dart';
import '../contracts/contracts.dart';
import 'core_providers.dart';

/// Client HTTP Scryfall condiviso (un solo rate limiter per l'app).
final scryfallClientProvider = Provider<ScryfallClient>((ref) {
  final client = ScryfallClient();
  ref.onDispose(client.dio.close);
  return client;
});

final catalogRepositoryProvider = Provider<CatalogRepository>(
  (ref) => ScryfallCatalogRepository(
    db: ref.watch(appDatabaseProvider),
    client: ref.watch(scryfallClientProvider),
    settings: ref.watch(settingsStoreProvider),
    clock: ref.watch(clockProvider),
  ),
);
