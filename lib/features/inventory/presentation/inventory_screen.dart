import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../application/inventory_controllers.dart';
import '../l10n/generated/inventory_l10n.dart';
import 'widgets/inventory_row_tile.dart';

/// Inventario (p. 5 del mockup): titolo con il totale delle carte, ricerca,
/// filtri Tutte / Da vendere / Da tenere / In mazzo e lista delle righe.
/// Al tocco di una riga si apre il dettaglio con la modifica.
class InventoryScreen extends ConsumerStatefulWidget {
  const InventoryScreen({super.key});

  @override
  ConsumerState<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends ConsumerState<InventoryScreen> {
  late final TextEditingController _search = TextEditingController(
    text: ref.read(inventoryViewFilterProvider).query,
  );

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = InventoryL10n.of(context);
    final filter = ref.watch(inventoryViewFilterProvider);
    final notifier = ref.read(inventoryViewFilterProvider.notifier);
    final stats = ref.watch(inventoryStatsProvider).value;
    final rows = ref.watch(inventoryRowsProvider);

    String tabLabel(InventoryTab tab) => switch (tab) {
      InventoryTab.all => l10n.inventoryFilterAll,
      InventoryTab.toSell => l10n.inventoryFilterToSell,
      InventoryTab.toKeep => l10n.inventoryFilterToKeep,
      InventoryTab.inDeck => l10n.inventoryFilterInDeck,
    };

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screen,
                AppSpacing.xxxl,
                AppSpacing.screen,
                0,
              ),
              child: ScreenTitle(
                title: l10n.inventoryTitle,
                trailing: stats == null
                    ? null
                    : l10n.inventoryCount(stats.totalCards),
              ),
            ),
            const SizedBox(height: AppSpacing.l),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screen,
              ),
              child: AppSearchField(
                key: const ValueKey('inventory-search'),
                hint: l10n.inventorySearchHint,
                controller: _search,
                onChanged: notifier.search,
              ),
            ),
            const SizedBox(height: AppSpacing.m),
            // I quattro filtri stanno sempre su una riga senza scorrimento
            // (come nel mockup): a 407 px entrano a grandezza naturale, sui
            // telefoni più stretti la riga si riduce in proporzione.
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screen,
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final tab in InventoryTab.values) ...[
                      if (tab.index > 0) const SizedBox(width: AppSpacing.s),
                      _FilterChip(
                        key: ValueKey('inventory-tab-${tab.name}'),
                        label: tabLabel(tab),
                        selected: filter.tab == tab,
                        onTap: () => notifier.selectTab(tab),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.s),
            Expanded(
              // Durante l'aggiornamento (nuova ricerca) resta visibile
              // l'ultimo risultato invece del caricamento.
              child: rows.hasValue
                  ? _RowsList(
                      rows: rows.requireValue,
                      emptyText:
                          (stats?.totalCards ?? 0) == 0 &&
                              filter.query.trim().isEmpty
                          ? l10n.inventoryEmptyCollection
                          : l10n.inventoryEmpty,
                    )
                  : AsyncValueView(
                      value: rows,
                      data: (_) => const SizedBox.shrink(),
                      onRetry: () => ref.invalidate(inventoryRowsProvider),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RowsList extends StatelessWidget {
  const _RowsList({required this.rows, required this.emptyText});

  final List<InventoryRow> rows;
  final String emptyText;

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: Text(
            emptyText,
            textAlign: TextAlign.center,
            style: AppTextStyles.caption,
          ),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
      itemCount: rows.length,
      itemBuilder: (context, i) => InventoryRowTile(
        row: rows[i],
        divider: i < rows.length - 1,
        onTap: () => unawaited(
          context.push<void>(AppRoutes.inventoryItem(rows[i].item.id)),
        ),
      ),
    );
  }
}

/// Chip di filtro: come `AppChip` (pill) ma con padding orizzontale
/// [AppSpacing.m], come nel mockup, così i quattro filtri entrano nella
/// larghezza del telefono. Da valutare in WP-H una variante compatta di
/// `AppChip` (vedi docs/requests/C.md).
class _FilterChip extends StatelessWidget {
  const _FilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    button: true,
    child: Material(
      color: selected ? AppColors.textPrimary : AppColors.surface,
      borderRadius: AppRadius.pillAll,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.pillAll,
        child: Container(
          constraints: const BoxConstraints(minHeight: AppSizes.minTouch),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
          alignment: Alignment.center,
          child: Text(
            label,
            maxLines: 1,
            style: AppTextStyles.label.copyWith(
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              color: selected ? AppColors.background : AppColors.textPrimary,
            ),
          ),
        ),
      ),
    ),
  );
}
