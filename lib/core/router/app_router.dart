import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/ai/presentation/deck_idea_detail_screen.dart';
import '../../features/ai/presentation/deck_ideas_screen.dart';
import '../../features/ai/presentation/openrouter_connect_screen.dart';
import '../../features/catalog/presentation/card_search_screen.dart';
import '../../features/decks/presentation/deck_detail_screen.dart';
import '../../features/decks/presentation/deck_import_screen.dart';
import '../../features/decks/presentation/decks_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/inventory/presentation/backup_screen.dart';
import '../../features/inventory/presentation/inventory_item_screen.dart';
import '../../features/inventory/presentation/inventory_screen.dart';
import '../../features/inventory/presentation/locations_screen.dart';
import '../../features/marketplace/presentation/bulk_lot_screen.dart';
import '../../features/marketplace/presentation/cardtrader_connect_screen.dart';
import '../../features/marketplace/presentation/listings_screen.dart';
import '../../features/marketplace/presentation/publish_preview_screen.dart';
import '../../features/pricing/presentation/fee_settings_screen.dart';
import '../../features/pricing/presentation/price_screen.dart';
import '../../features/scanner/presentation/confirm_card_screen.dart';
import '../../features/scanner/presentation/scanner_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../domain/domain.dart';
import 'app_shell.dart';
import 'routes.dart';

/// Navigator radice: le schermate di dettaglio vi si aprono sopra la shell
/// (senza barra inferiore), come nel mockup.
final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'root',
);

/// Location iniziale (override nei test per aprire una schermata).
final initialLocationProvider = Provider<String>((ref) => AppRoutes.home);

final appRouterProvider = Provider<GoRouter>((ref) {
  final router = buildAppRouter(
    initialLocation: ref.watch(initialLocationProvider),
  );
  ref.onDispose(router.dispose);
  return router;
});

int _intParam(GoRouterState s, String name) =>
    int.tryParse(s.pathParameters[name] ?? '') ?? 0;

GoRoute _fullScreen(
  String path,
  Widget Function(BuildContext context, GoRouterState state) builder, {
  List<RouteBase> routes = const [],
}) => GoRoute(
  path: path,
  parentNavigatorKey: rootNavigatorKey,
  builder: builder,
  routes: routes,
);

/// Costruisce il router con tutte le route dell'app.
GoRouter buildAppRouter({String initialLocation = AppRoutes.home}) => GoRouter(
  navigatorKey: rootNavigatorKey,
  initialLocation: initialLocation,
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => AppShell(navigationShell: shell),
      branches: [
        // ShellTab.home
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.home,
              builder: (_, _) => const HomeScreen(),
            ),
          ],
        ),
        // ShellTab.inventory
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.inventory,
              builder: (_, _) => const InventoryScreen(),
              routes: [
                _fullScreen(
                  'item/:itemId',
                  (_, s) => InventoryItemScreen(itemId: _intParam(s, 'itemId')),
                ),
              ],
            ),
          ],
        ),
        // ShellTab.listings
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.listings,
              builder: (_, _) => const ListingsScreen(),
              routes: [
                _fullScreen('bulk', (_, _) => const BulkLotScreen()),
                _fullScreen(
                  'publish',
                  (_, s) => PublishPreviewScreen(
                    strategy: PricingStrategy.values.firstWhere(
                      (p) => p.name == s.uri.queryParameters['strategy'],
                      orElse: () => PricingStrategy.market,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        // ShellTab.decks
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.decks,
              builder: (_, _) => const DecksScreen(),
              routes: [
                // 'import' prima di ':deckId'.
                _fullScreen(
                  'import',
                  (_, s) => DeckImportScreen(
                    initialText: s.uri.queryParameters['text'],
                  ),
                ),
                _fullScreen(
                  ':deckId',
                  (_, s) => DeckDetailScreen(deckId: _intParam(s, 'deckId')),
                ),
              ],
            ),
          ],
        ),
      ],
    ),
    _fullScreen(
      AppRoutes.scanPath,
      (_, s) => ScannerScreen(
        initialMode: ScanMode.fromName(s.uri.queryParameters['mode']),
      ),
    ),
    _fullScreen(AppRoutes.confirmPath, (_, s) {
      final ids = s.uri.queryParameters['ids']
          ?.split(',')
          .map(int.tryParse)
          .whereType<int>()
          .toList();
      return ConfirmCardScreen(
        itemIds: ids,
        initialIndex: int.tryParse(s.uri.queryParameters['index'] ?? '') ?? 0,
      );
    }),
    _fullScreen(
      AppRoutes.catalogSearchPath,
      (_, s) => CardSearchScreen(
        initialQuery: s.uri.queryParameters['q'],
        selectMode: s.uri.queryParameters['select'] == '1',
      ),
    ),
    _fullScreen(
      '/price/:itemId',
      (_, s) => PriceScreen(itemId: _intParam(s, 'itemId')),
    ),
    _fullScreen(
      AppRoutes.aiIdeas,
      (_, _) => const DeckIdeasScreen(),
      routes: [
        _fullScreen(
          ':ideaId',
          (_, s) =>
              DeckIdeaDetailScreen(ideaId: s.pathParameters['ideaId'] ?? ''),
        ),
      ],
    ),
    _fullScreen(AppRoutes.aiConnect, (_, _) => const OpenRouterConnectScreen()),
    _fullScreen(
      AppRoutes.settings,
      (_, _) => const SettingsScreen(),
      routes: [
        _fullScreen('cardtrader', (_, _) => const CardTraderConnectScreen()),
        _fullScreen('fees', (_, _) => const FeeSettingsScreen()),
        _fullScreen('locations', (_, _) => const LocationsScreen()),
        _fullScreen('backup', (_, _) => const BackupScreen()),
      ],
    ),
  ],
);
