// OWNER: WP-G (IA / OpenRouter).
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/ai/data/deck_idea_store.dart';
import '../../features/ai/data/deck_idea_validator.dart';
import '../../features/ai/data/openrouter_client.dart';
import '../../features/ai/data/openrouter_connection_service.dart';
import '../../features/ai/data/openrouter_deck_advisor.dart';
import '../../features/ai/l10n/generated/ai_l10n.dart';
import '../contracts/contracts.dart';
import '../l10n/delegates.dart';
import 'catalog_providers.dart';
import 'core_providers.dart';
import 'deck_providers.dart';
import 'inventory_providers.dart';

/// Client HTTP di OpenRouter (API non condivisa: solo WP-G).
final openRouterClientProvider = Provider<OpenRouterClient>(
  (ref) => OpenRouterClient(),
);

/// Cache delle idee (`ai_deck_ideas`).
final deckIdeaStoreProvider = Provider<DeckIdeaStore>(
  (ref) => DeckIdeaStore(ref.watch(appDatabaseProvider)),
);

/// Implementazione concreta (serve all'advisor per chiave e modello).
final openRouterConnectionServiceProvider =
    Provider<OpenRouterConnectionService>(
      (ref) => OpenRouterConnectionService(
        secureStore: ref.watch(secureStoreProvider),
        settings: ref.watch(settingsStoreProvider),
        client: ref.watch(openRouterClientProvider),
        clock: ref.watch(clockProvider),
      ),
    );

final aiConnectionServiceProvider = Provider<AiConnectionService>(
  (ref) => ref.watch(openRouterConnectionServiceProvider),
);

final aiDeckAdvisorProvider = Provider<AiDeckAdvisor>(
  (ref) => OpenRouterDeckAdvisor(
    connection: ref.watch(openRouterConnectionServiceProvider),
    client: ref.watch(openRouterClientProvider),
    inventory: ref.watch(inventoryRepositoryProvider),
    validator: DeckIdeaValidator(
      catalog: ref.watch(catalogRepositoryProvider),
      completion: ref.watch(deckCompletionServiceProvider),
      l10n: lookupAiL10n(kAppLocale),
    ),
    store: ref.watch(deckIdeaStoreProvider),
    clock: ref.watch(clockProvider),
  ),
);
