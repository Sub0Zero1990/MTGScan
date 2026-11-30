import 'dart:async';

import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/domain.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../application/inventory_controllers.dart';
import '../application/inventory_quick_actions.dart';
import '../application/quick_confirm_settings.dart';
import '../l10n/generated/inventory_l10n.dart';
import 'widgets/inventory_row_tile.dart';
import 'widgets/quick_swipe_row.dart';
import 'widgets/quick_undo_snack_bar.dart';

/// Inventario (p. 5 del mockup): titolo con il totale delle carte, ricerca,
/// filtri Tutte / Da vendere / Da tenere / In mazzo, barra "N carte da
/// confermare" (mostra solo quelle; Rivedi → Conferma carta) e lista delle
/// righe.
/// Al tocco di una riga si apre il dettaglio con la modifica.
///
/// Azioni rapide (oltre a Conferma carta):
/// - **swipe a destra** su una carta "Da confermare": la conferma con lo
///   stato della conferma rapida (Impostazioni), con Annulla;
/// - **swipe a sinistra**: rimuove la riga (tutte le copie), con Annulla;
/// - **selezione multipla** (pulsante in alto o pressione lunga su una
///   riga): "Da vendere", "Da tenere" o "Rimuovi" (con conferma) sulle
///   righe scelte, anche già confermate; "Seleziona tutte" vale per il
///   filtro e la ricerca correnti.
class InventoryScreen extends ConsumerStatefulWidget {
  const InventoryScreen({super.key});

  @override
  ConsumerState<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends ConsumerState<InventoryScreen> {
  late final TextEditingController _search = TextEditingController(
    text: ref.read(inventoryViewFilterProvider).query,
  );

  bool _selecting = false;
  final Set<int> _selected = {};

  /// Righe tolte con lo swipe che lo stream non ha ancora rimosso.
  final Set<int> _hidden = {};

  /// Righe mostrate dall'ultima costruzione (per "Seleziona tutte").
  List<InventoryRow> _visible = const [];
  bool _busy = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  // ------------------------------------------------------------- Selezione

  void _enterSelection([int? id]) => setState(() {
    _selecting = true;
    if (id != null) _selected.add(id);
  });

  void _exitSelection() => setState(() {
    _selecting = false;
    _selected.clear();
  });

  void _toggle(int id) => setState(() {
    if (!_selected.remove(id)) _selected.add(id);
  });

  bool get _allSelected =>
      _visible.isNotEmpty &&
      _visible.every((r) => _selected.contains(r.item.id));

  void _toggleAll() => setState(() {
    if (_allSelected) {
      _selected.clear();
    } else {
      _selected.addAll(_visible.map((r) => r.item.id));
    }
  });

  // ---------------------------------------------------------------- Azioni

  ItemStatus get _quickStatus =>
      ref.watch(quickConfirmStatusProvider).value ??
      QuickConfirmSettings.defaultStatus;

  void _showError() {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(context.l10n.errorGeneric)));
  }

  /// Swipe a destra: conferma rapida di una carta "Da confermare".
  Future<void> _confirm(InventoryRow row) async {
    final actions = ref.read(inventoryQuickActionsProvider);
    final messenger = ScaffoldMessenger.of(context);
    final l10n = InventoryL10n.of(context);
    final core = context.l10n;
    final QuickStatusResult result;
    final ItemStatus status;
    try {
      status = await resolveQuickConfirmStatus(ref);
      result = await actions.setStatus(
        [row.item.id],
        status,
        onlyPending: true,
      );
    } on Object {
      _showError();
      return;
    }
    if (result.isEmpty) return;
    showQuickUndoSnackBar(
      messenger,
      text: l10n.inventoryCardStatusChanged(
        row.item.cardPrint.oracleName,
        core.itemStatus(status),
      ),
      undoLabel: l10n.inventoryUndo,
      onUndo: () => actions.undoStatus(result),
    );
  }

  /// Swipe a sinistra: rimuove la riga intera.
  void _remove(InventoryRow row) {
    setState(() => _hidden.add(row.item.id));
    unawaited(_removeRows([row.item.id], single: row));
  }

  Future<void> _removeRows(List<int> ids, {InventoryRow? single}) async {
    final l10n = InventoryL10n.of(context);
    final actions = ref.read(inventoryQuickActionsProvider);
    final messenger = ScaffoldMessenger.of(context);
    final QuickRemoval removal;
    try {
      removal = await actions.remove(ids);
    } on Object {
      await _unhide(ids);
      _showError();
      return;
    }
    if (removal.isEmpty) {
      await _unhide(ids);
      return;
    }
    final name = single?.item.cardPrint.oracleName;
    final copies = removal.copies;
    showQuickUndoSnackBar(
      messenger,
      text: name == null
          ? l10n.inventoryRemovedCount(copies)
          : copies == 1
          ? l10n.inventoryRemovedCard(name)
          : l10n.inventoryRemovedCards(name, copies),
      undoLabel: l10n.inventoryUndo,
      onUndo: () => actions.restore(removal),
    );
  }

  /// Rimette visibili righe nascoste (rimozione non riuscita). Prima si
  /// aspetta il frame che le ha tolte: una riga scorsa via deve uscire
  /// davvero dall'albero prima di tornare (`Dismissible`).
  Future<void> _unhide(List<int> ids) async {
    await SchedulerBinding.instance.endOfFrame;
    if (mounted) setState(() => _hidden.removeAll(ids));
  }

  /// "Da vendere" / "Da tenere" sulle righe selezionate.
  Future<void> _applyStatus(ItemStatus status) async {
    if (_selected.isEmpty || _busy) return;
    final l10n = InventoryL10n.of(context);
    final statusLabel = context.l10n.itemStatus(status);
    final actions = ref.read(inventoryQuickActionsProvider);
    final messenger = ScaffoldMessenger.of(context);
    final ids = [..._selected];
    setState(() => _busy = true);
    final QuickStatusResult result;
    try {
      result = await actions.setStatus(ids, status);
    } on Object {
      if (mounted) setState(() => _busy = false);
      _showError();
      return;
    }
    if (mounted) {
      setState(() => _busy = false);
      _exitSelection();
    }
    final parts = [
      if (!result.isEmpty)
        l10n.inventoryStatusChanged(result.changedCopies, statusLabel),
      if (result.skippedInDeck > 0)
        l10n.inventorySkippedInDeck(result.skippedInDeck),
    ];
    showQuickUndoSnackBar(
      messenger,
      text: parts.isEmpty ? l10n.inventoryNothingChanged : parts.join('. '),
      undoLabel: l10n.inventoryUndo,
      onUndo: result.isEmpty ? null : () => actions.undoStatus(result),
    );
  }

  /// "Rimuovi" sulle righe selezionate, dopo la conferma.
  Future<void> _removeSelected() async {
    if (_selected.isEmpty || _busy) return;
    final l10n = InventoryL10n.of(context);
    final core = context.l10n;
    final ids = [..._selected];
    final copies = _visible
        .where((r) => _selected.contains(r.item.id))
        .fold(0, (s, r) => s + r.item.quantity);
    final ok = await showDialog<bool>(
      context: context,
      useRootNavigator: true,
      builder: (dialog) => AlertDialog(
        title: Text(l10n.inventoryRemoveConfirm(copies)),
        content: Text(l10n.inventoryRemoveConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(false),
            child: Text(core.actionCancel),
          ),
          TextButton(
            key: const ValueKey('inventory-remove-confirm'),
            onPressed: () => Navigator.of(dialog).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: Text(l10n.inventoryActionRemove),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() {
      _hidden.addAll(ids);
      _busy = true;
    });
    await _removeRows(ids);
    if (mounted) {
      setState(() => _busy = false);
      _exitSelection();
    }
  }

  // -------------------------------------------------------------------- UI

  @override
  Widget build(BuildContext context) {
    final l10n = InventoryL10n.of(context);
    final filter = ref.watch(inventoryViewFilterProvider);
    final notifier = ref.read(inventoryViewFilterProvider.notifier);
    final stats = ref.watch(inventoryStatsProvider).value;
    final rows = ref.watch(inventoryRowsProvider);
    final quickStatus = _quickStatus;

    if (rows.hasValue) {
      final all = rows.requireValue;
      final ids = {for (final r in all) r.item.id};
      // Le righe sparite dallo stream non servono più nascoste; la
      // selezione resta sulle righe visibili (filtro e ricerca correnti).
      _hidden.removeWhere((id) => !ids.contains(id));
      _visible = [
        for (final r in all)
          if (!_hidden.contains(r.item.id)) r,
      ];
      _selected.removeWhere((id) => !_visible.any((r) => r.item.id == id));
    }

    String tabLabel(InventoryTab tab) => switch (tab) {
      InventoryTab.all => l10n.inventoryFilterAll,
      InventoryTab.toSell => l10n.inventoryFilterToSell,
      InventoryTab.toKeep => l10n.inventoryFilterToKeep,
      InventoryTab.inDeck => l10n.inventoryFilterInDeck,
      InventoryTab.pending => context.l10n.itemStatus(
        ItemStatus.pendingConfirm,
      ),
    };
    final pendingCount = stats?.count(ItemStatus.pendingConfirm) ?? 0;
    final pendingFilter = filter.tab == InventoryTab.pending;

    return PopScope(
      // Indietro esce prima dalla selezione.
      canPop: !_selecting,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _selecting) _exitSelection();
      },
      child: Scaffold(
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
                child: _selecting
                    ? _SelectionHeader(
                        count: _selected.length,
                        allSelected: _allSelected,
                        onClose: _exitSelection,
                        onToggleAll: _visible.isEmpty ? null : _toggleAll,
                      )
                    : ScreenTitle(
                        title: l10n.inventoryTitle,
                        trailing: stats == null
                            ? null
                            : l10n.inventoryCount(stats.totalCards),
                        trailingWidget: Padding(
                          padding: const EdgeInsets.only(left: AppSpacing.xs),
                          child: IconButton(
                            key: const ValueKey('inventory-select'),
                            tooltip: l10n.inventorySelect,
                            icon: const Icon(Icons.checklist_rtl),
                            color: AppColors.textPrimary,
                            onPressed: _enterSelection,
                          ),
                        ),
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
                      for (final tab in InventoryTab.chips) ...[
                        if (tab.index > 0) const SizedBox(width: AppSpacing.s),
                        AppChip(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.m,
                          ),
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
              if (pendingCount > 0 || pendingFilter)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screen,
                    AppSpacing.s,
                    AppSpacing.screen,
                    0,
                  ),
                  child: _PendingBar(
                    count: pendingCount,
                    active: pendingFilter,
                    onToggle: () => notifier.selectTab(
                      pendingFilter ? InventoryTab.all : InventoryTab.pending,
                    ),
                    onReview: _selecting || pendingCount == 0
                        ? null
                        : () => unawaited(
                            context.push<Object?>(AppRoutes.confirm()),
                          ),
                  ),
                ),
              const SizedBox(height: AppSpacing.s),
              Expanded(
                // Durante l'aggiornamento (nuova ricerca) resta visibile
                // l'ultimo risultato invece del caricamento.
                child: rows.hasValue
                    ? _RowsList(
                        rows: _visible,
                        emptyText:
                            (stats?.totalCards ?? 0) == 0 &&
                                filter.query.trim().isEmpty
                            ? l10n.inventoryEmptyCollection
                            : l10n.inventoryEmpty,
                        selected: _selecting ? _selected : null,
                        quickStatus: quickStatus,
                        onTap: (row) => _selecting
                            ? _toggle(row.item.id)
                            : unawaited(
                                context.push<void>(
                                  AppRoutes.inventoryItem(row.item.id),
                                ),
                              ),
                        onLongPress: (row) => _selecting
                            ? _toggle(row.item.id)
                            : _enterSelection(row.item.id),
                        onConfirm: (row) => unawaited(_confirm(row)),
                        onRemove: _remove,
                      )
                    : AsyncValueView(
                        value: rows,
                        data: (_) => const SizedBox.shrink(),
                        onRetry: () => ref.invalidate(inventoryRowsProvider),
                      ),
              ),
              if (_selecting)
                _SelectionActions(
                  enabled: _selected.isNotEmpty && !_busy,
                  onToSell: () => unawaited(_applyStatus(ItemStatus.toSell)),
                  onToKeep: () => unawaited(_applyStatus(ItemStatus.toKeep)),
                  onRemove: () => unawaited(_removeSelected()),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RowsList extends StatelessWidget {
  const _RowsList({
    required this.rows,
    required this.emptyText,
    required this.quickStatus,
    required this.onTap,
    required this.onLongPress,
    required this.onConfirm,
    required this.onRemove,
    this.selected,
  });

  final List<InventoryRow> rows;
  final String emptyText;
  final ItemStatus quickStatus;

  /// `null` fuori dalla selezione multipla.
  final Set<int>? selected;
  final ValueChanged<InventoryRow> onTap;
  final ValueChanged<InventoryRow> onLongPress;
  final ValueChanged<InventoryRow> onConfirm;
  final ValueChanged<InventoryRow> onRemove;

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
    final selected = this.selected;
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
      itemCount: rows.length,
      itemBuilder: (context, i) {
        final row = rows[i];
        return QuickSwipeRow(
          key: ValueKey('inventory-swipe-${row.item.id}'),
          item: row.item,
          confirmStatus: quickStatus,
          enabled: selected == null,
          onConfirm: QuickSwipeRow.canConfirm(row.item)
              ? () => onConfirm(row)
              : null,
          onRemove: () => onRemove(row),
          child: InventoryRowTile(
            row: row,
            divider: i < rows.length - 1,
            selected: selected?.contains(row.item.id),
            onTap: () => onTap(row),
            onLongPress: () => onLongPress(row),
          ),
        );
      },
    );
  }
}

/// Barra "N carte da confermare" sopra la lista: un tocco mostra solo
/// quelle (filtro [InventoryTab.pending], combinabile con la ricerca), un
/// altro torna a tutte. Con il filtro attivo c'è anche **Rivedi**
/// (Conferma carta "1 di N" su tutte le carte da confermare).
class _PendingBar extends StatelessWidget {
  const _PendingBar({
    required this.count,
    required this.active,
    required this.onToggle,
    required this.onReview,
  });

  final int count;
  final bool active;
  final VoidCallback onToggle;
  final VoidCallback? onReview;

  @override
  Widget build(BuildContext context) {
    final l10n = InventoryL10n.of(context);
    final review = onReview;
    final text = active
        ? l10n.inventoryPendingActive(count)
        : l10n.inventoryPendingBanner(count);
    return Material(
      color: active ? AppColors.accentSurface : AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.button,
        side: BorderSide(
          color: active ? AppColors.accentMuted : AppColors.divider,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              button: true,
              toggled: active,
              label: active ? l10n.inventoryPendingShowAll : null,
              child: InkWell(
                key: const ValueKey('inventory-pending-filter'),
                onTap: onToggle,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.m,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.pending_actions,
                          size: 20,
                          color: active
                              ? AppColors.accent
                              : AppColors.textSecondary,
                        ),
                        const SizedBox(width: AppSpacing.s),
                        Expanded(
                          child: Text(
                            text,
                            key: const ValueKey('inventory-pending-text'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.label.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (active)
                          const ExcludeSemantics(
                            child: Icon(
                              Icons.close,
                              size: 20,
                              color: AppColors.textSecondary,
                            ),
                          )
                        else ...[
                          ExcludeSemantics(
                            child: Text(
                              l10n.inventoryPendingShow,
                              style: AppTextStyles.label.copyWith(
                                color: AppColors.accent,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const ExcludeSemantics(
                            child: Icon(
                              Icons.chevron_right,
                              size: 20,
                              color: AppColors.accent,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (active && review != null) ...[
            Container(width: 1, height: 24, color: AppColors.accentMuted),
            TextButton(
              key: const ValueKey('inventory-pending-review'),
              onPressed: review,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.accent,
                minimumSize: const Size(64, 48),
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
              ),
              child: Text(
                l10n.inventoryPendingReview,
                style: AppTextStyles.label.copyWith(
                  color: AppColors.accent,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Barra in alto durante la selezione: esci, "N selezionate", "Seleziona
/// tutte" / "Deseleziona".
class _SelectionHeader extends StatelessWidget {
  const _SelectionHeader({
    required this.count,
    required this.allSelected,
    required this.onClose,
    required this.onToggleAll,
  });

  final int count;
  final bool allSelected;
  final VoidCallback onClose;
  final VoidCallback? onToggleAll;

  @override
  Widget build(BuildContext context) {
    final l10n = InventoryL10n.of(context);
    return SizedBox(
      // Stessa altezza del titolo: la lista non salta.
      height: 48,
      child: Row(
        children: [
          IconButton(
            key: const ValueKey('inventory-selection-close'),
            tooltip: l10n.inventoryExitSelection,
            icon: const Icon(Icons.close),
            color: AppColors.textPrimary,
            onPressed: onClose,
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Semantics(
              liveRegion: true,
              child: Text(
                l10n.inventorySelectionCount(count),
                key: const ValueKey('inventory-selection-count'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.titleLarge,
              ),
            ),
          ),
          TextButton(
            key: const ValueKey('inventory-select-all'),
            onPressed: onToggleAll,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.accent,
              minimumSize: const Size(48, 48),
            ),
            child: Text(
              allSelected ? l10n.inventoryDeselectAll : l10n.inventorySelectAll,
              style: AppTextStyles.label.copyWith(
                fontWeight: FontWeight.w600,
                color: onToggleAll == null
                    ? AppColors.textTertiary
                    : AppColors.accent,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Azioni sulle righe selezionate: Da vendere, Da tenere, Rimuovi.
class _SelectionActions extends StatelessWidget {
  const _SelectionActions({
    required this.enabled,
    required this.onToSell,
    required this.onToKeep,
    required this.onRemove,
  });

  final bool enabled;
  final VoidCallback onToSell;
  final VoidCallback onToKeep;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = InventoryL10n.of(context);
    final core = context.l10n;
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.divider)),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.m,
        vertical: AppSpacing.s,
      ),
      child: Row(
        children: [
          _ActionButton(
            key: const ValueKey('inventory-action-toSell'),
            icon: Icons.sell_outlined,
            label: core.itemStatus(ItemStatus.toSell),
            color: AppColors.accent,
            onPressed: enabled ? onToSell : null,
          ),
          _ActionButton(
            key: const ValueKey('inventory-action-toKeep'),
            icon: Icons.inventory_2_outlined,
            label: core.itemStatus(ItemStatus.toKeep),
            color: AppColors.keep,
            onPressed: enabled ? onToKeep : null,
          ),
          _ActionButton(
            key: const ValueKey('inventory-action-remove'),
            icon: Icons.delete_outline,
            label: l10n.inventoryActionRemove,
            color: AppColors.error,
            onPressed: enabled ? onRemove : null,
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    super.key,
    required this.icon,
    required this.label,
    required this.color,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final c = onPressed == null ? AppColors.textTertiary : color;
    return Expanded(
      child: Semantics(
        button: true,
        enabled: onPressed != null,
        child: InkWell(
          onTap: onPressed,
          borderRadius: AppRadius.button,
          child: SizedBox(
            height: 56,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 22, color: c),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.label.copyWith(
                    color: c,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Chip di filtro: come `AppChip` (pill) ma con padding orizzontale
/// [AppSpacing.m], come nel mockup, così i quattro filtri entrano nella
/// larghezza del telefono. Da valutare in WP-H una variante compatta di
/// `AppChip` (vedi docs/requests/C.md).
