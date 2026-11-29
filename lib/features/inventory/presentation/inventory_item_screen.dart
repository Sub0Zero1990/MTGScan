import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/di/providers.dart';
import '../../../core/domain/domain.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../application/inventory_controllers.dart';
import '../l10n/generated/inventory_l10n.dart';
import 'widgets/form_rows.dart';

/// Dettaglio e modifica di una riga d'inventario: quantità, lingua, foil,
/// posizione e pagina, condizione, stato (con scelta del mazzo), note,
/// eliminazione. Il prezzo apre la schermata Prezzo (WP-D).
///
/// "Salva" chiama `InventoryRepository.updateItem`, che fonde la riga con
/// un'eventuale riga identica (la riga modificata sopravvive).
class InventoryItemScreen extends ConsumerStatefulWidget {
  const InventoryItemScreen({super.key, required this.itemId});

  final int itemId;

  @override
  ConsumerState<InventoryItemScreen> createState() =>
      _InventoryItemScreenState();
}

class _InventoryItemScreenState extends ConsumerState<InventoryItemScreen> {
  InventoryItem? _draft;
  bool _saving = false;
  final _notes = TextEditingController();

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  void _edit(InventoryItem Function(InventoryItem d) change) =>
      setState(() => _draft = change(_draft!));

  void _close() {
    if (context.canPop()) context.pop();
  }

  Future<void> _save() async {
    final draft = _draft!;
    final notes = _notes.text.trim();
    setState(() => _saving = true);
    final messenger = ScaffoldMessenger.of(context);
    final saved = InventoryL10n.of(context).inventoryItemSaved;
    try {
      await ref
          .read(inventoryRepositoryProvider)
          .updateItem(draft.copyWith(notes: notes.isEmpty ? null : notes));
      messenger.showSnackBar(SnackBar(content: Text(saved)));
      if (mounted) _close();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final l10n = InventoryL10n.of(context);
    final core = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      useRootNavigator: true,
      builder: (context) => AlertDialog(
        content: Text(l10n.inventoryItemDeleteConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(core.actionCancel),
          ),
          TextButton(
            key: const ValueKey('confirm-delete'),
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: Text(core.actionDelete),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    await ref.read(inventoryRepositoryProvider).deleteItem(widget.itemId);
    messenger.showSnackBar(SnackBar(content: Text(l10n.inventoryItemDeleted)));
    if (mounted) _close();
  }

  Future<void> _pickLocation() async {
    final loc = await context.push<StorageLocation>(
      AppRoutes.settingsLocationsPicker,
    );
    if (loc != null && mounted) {
      _edit(
        (d) => d.copyWith(
          location: loc,
          // La pagina ha senso solo nei binder.
          page: loc.kind == StorageLocationKind.binder ? d.page : null,
        ),
      );
    }
  }

  Future<void> _pickLanguage() async {
    final current = _draft!.language;
    final picked = await showModalBottomSheet<CardLanguage>(
      context: context,
      useRootNavigator: true,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      builder: (context) => _PickerSheet<CardLanguage>(
        title: InventoryL10n.of(context).inventoryItemLanguage,
        options: [
          for (final l in CardLanguage.values)
            (value: l, label: context.l10n.language(l), selected: l == current),
        ],
      ),
    );
    if (picked != null && mounted) _edit((d) => d.copyWith(language: picked));
  }

  Future<void> _setStatus(ItemStatus status) async {
    if (status != ItemStatus.inDeck) {
      _edit((d) => d.copyWith(status: status, deckId: null));
      return;
    }
    final l10n = InventoryL10n.of(context);
    final decks = await ref.read(deckRepositoryProvider).getDecks();
    if (!mounted) return;
    if (decks.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.inventoryItemNoDecks)));
      return;
    }
    final current = _draft!.deckId;
    final deckId = await showModalBottomSheet<int>(
      context: context,
      useRootNavigator: true,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      builder: (context) => _PickerSheet<int>(
        title: l10n.inventoryItemChooseDeck,
        options: [
          for (final d in decks)
            (value: d.id, label: d.name, selected: d.id == current),
        ],
      ),
    );
    if (deckId != null && mounted) {
      _edit((d) => d.copyWith(status: ItemStatus.inDeck, deckId: deckId));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = InventoryL10n.of(context);
    final value = ref.watch(inventoryItemProvider(widget.itemId));
    if (_draft == null && value.value != null) {
      _draft = value.value;
      _notes.text = _draft!.notes ?? '';
    }
    final draft = _draft;
    return Scaffold(
      body: draft != null
          ? _buildForm(context, draft)
          : SafeArea(
              child: Column(
                children: [
                  DetailHeader(title: l10n.inventoryItemTitle),
                  Expanded(
                    child: value.isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : value.hasError
                        ? AsyncValueView(value: value, data: (_) => Container())
                        : Center(
                            child: Padding(
                              padding: const EdgeInsets.all(AppSpacing.xxl),
                              child: Text(
                                l10n.inventoryItemNotFound,
                                textAlign: TextAlign.center,
                                style: AppTextStyles.body,
                              ),
                            ),
                          ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildForm(BuildContext context, InventoryItem draft) {
    final l10n = InventoryL10n.of(context);
    final core = context.l10n;
    final deckName = ref
        .watch(inventoryDecksProvider)
        .value
        ?.where((d) => d.id == draft.deckId)
        .firstOrNull
        ?.name;
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              _Header(item: draft),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screen,
                  AppSpacing.l,
                  AppSpacing.screen,
                  AppSpacing.l,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FormGroup(
                      children: [
                        FormRow(
                          label: l10n.inventoryItemQuantity,
                          trailing: QuantityStepper(
                            key: const ValueKey('item-quantity'),
                            value: draft.quantity,
                            decreaseTooltip: l10n.inventoryItemDecrease,
                            increaseTooltip: l10n.inventoryItemIncrease,
                            onChanged: (v) =>
                                _edit((d) => d.copyWith(quantity: v ?? 1)),
                          ),
                        ),
                        FormRow(
                          key: const ValueKey('item-language'),
                          label: l10n.inventoryItemLanguage,
                          value: core.language(draft.language),
                          onTap: () => unawaited(_pickLanguage()),
                        ),
                        FormRow(
                          label: core.foil,
                          trailing: Switch(
                            key: const ValueKey('item-foil'),
                            value: draft.foil,
                            onChanged: (v) => _edit((d) => d.copyWith(foil: v)),
                          ),
                        ),
                        FormRow(
                          key: const ValueKey('item-location'),
                          label: l10n.inventoryItemLocation,
                          value:
                              draft.location?.name ??
                              l10n.inventoryItemNoLocation,
                          onTap: () => unawaited(_pickLocation()),
                        ),
                        if (draft.location?.kind == StorageLocationKind.binder)
                          FormRow(
                            label: l10n.inventoryItemPage,
                            trailing: QuantityStepper(
                              key: const ValueKey('item-page'),
                              value: draft.page,
                              min: 0,
                              decreaseTooltip: l10n.inventoryItemDecrease,
                              increaseTooltip: l10n.inventoryItemIncrease,
                              onChanged: (v) =>
                                  _edit((d) => d.copyWith(page: v)),
                            ),
                          ),
                      ],
                    ),
                    FormSectionLabel(
                      l10n.inventoryItemCondition,
                      trailing: core.condition(draft.condition),
                    ),
                    Row(
                      children: [
                        for (final c in Condition.values) ...[
                          if (c.index > 0) const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: _ConditionChip(
                              condition: c,
                              selected: draft.condition == c,
                              onTap: () =>
                                  _edit((d) => d.copyWith(condition: c)),
                            ),
                          ),
                        ],
                      ],
                    ),
                    FormSectionLabel(
                      l10n.inventoryItemStatus,
                      trailing: draft.status == ItemStatus.inDeck
                          ? deckName
                          : core.itemStatus(draft.status),
                    ),
                    AppSegmentedControl<ItemStatus>(
                      key: const ValueKey('item-status'),
                      selected: draft.status,
                      selectedColor: AppColors.status(draft.status).foreground,
                      selectedTextColor: AppColors.background,
                      segments: [
                        for (final s in const [
                          ItemStatus.toSell,
                          ItemStatus.toKeep,
                          ItemStatus.inDeck,
                        ])
                          AppSegment(value: s, label: core.itemStatus(s)),
                      ],
                      onChanged: (s) => unawaited(_setStatus(s)),
                    ),
                    FormSectionLabel(l10n.inventoryItemNotes),
                    TextField(
                      key: const ValueKey('item-notes'),
                      controller: _notes,
                      style: AppTextStyles.body,
                      cursorColor: AppColors.accent,
                      maxLines: 2,
                      minLines: 1,
                      decoration: InputDecoration(
                        hintText: l10n.inventoryItemNotesHint,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screen,
              AppSpacing.s,
              AppSpacing.screen,
              AppSpacing.l,
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: SecondaryButton(
                    key: const ValueKey('item-delete'),
                    label: core.actionDelete,
                    icon: Icons.delete_outline,
                    onPressed: _saving ? null : () => unawaited(_delete()),
                  ),
                ),
                const SizedBox(width: AppSpacing.m),
                Expanded(
                  flex: 3,
                  child: PrimaryButton(
                    key: const ValueKey('item-save'),
                    label: core.actionSave,
                    icon: Icons.check,
                    loading: _saving,
                    onPressed: () => unawaited(_save()),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Intestazione sfumata con miniatura, nome, stampa e prezzo (stile
/// "Conferma carta"). Il prezzo apre la schermata Prezzo.
class _Header extends ConsumerWidget {
  const _Header({required this.item});

  final InventoryItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = InventoryL10n.of(context);
    final snapshot = ref.watch(inventoryItemPriceProvider(item)).value;
    final price = displayPrice(item, snapshot);
    final p = item.cardPrint;
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.headerGradientTop, AppColors.headerGradientBottom],
        ),
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(AppRadius.xl),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DetailHeader(title: l10n.inventoryItemTitle),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.screen,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CardThumbnail(cardPrint: p, width: 104),
                    const SizedBox(width: AppSpacing.l),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: AppSpacing.s),
                          Text(p.oracleName, style: AppTextStyles.titleLarge),
                          if (p.printedName != null &&
                              p.printedName != p.oracleName)
                            Text(p.printedName!, style: AppTextStyles.caption),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            l10n.inventoryItemPrintLine(
                              p.setLabel,
                              p.setName,
                              p.collectorNumber,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.caption,
                          ),
                          const SizedBox(height: AppSpacing.m),
                          InkWell(
                            key: const ValueKey('item-price'),
                            borderRadius: AppRadius.button,
                            onTap: () => unawaited(
                              context.push<void>(AppRoutes.price(item.id)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      price?.format() ?? '—',
                                      style: AppTextStyles.amount,
                                    ),
                                    const Icon(
                                      Icons.chevron_right,
                                      color: AppColors.textSecondary,
                                    ),
                                  ],
                                ),
                                Text(
                                  item.askingPrice != null
                                      ? l10n.inventoryItemPriceCustom
                                      : price != null
                                      ? l10n.inventoryItemPriceTrend
                                      : l10n.inventoryItemPriceNone,
                                  style: AppTextStyles.caption,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ConditionChip extends StatelessWidget {
  const _ConditionChip({
    required this.condition,
    required this.selected,
    required this.onTap,
  });

  final Condition condition;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    label: context.l10n.condition(condition),
    selected: selected,
    button: true,
    excludeSemantics: true,
    child: Material(
      key: ValueKey('condition-${condition.code}'),
      color: selected ? AppColors.textPrimary : AppColors.surface,
      borderRadius: AppRadius.button,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.button,
        child: SizedBox(
          height: AppSizes.minTouch,
          child: Center(
            child: Text(
              condition.code,
              style: AppTextStyles.label.copyWith(
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                color: selected ? AppColors.background : AppColors.textPrimary,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Bottom sheet con un elenco di opzioni (lingua, mazzo).
class _PickerSheet<T> extends StatelessWidget {
  const _PickerSheet({required this.title, required this.options});

  final String title;
  final List<({T value, String label, bool selected})> options;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.7,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screen,
              AppSpacing.xl,
              AppSpacing.screen,
              AppSpacing.s,
            ),
            child: Text(title, style: AppTextStyles.sectionTitle),
          ),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screen,
              ),
              children: [
                for (final o in options)
                  AppListRow(
                    title: o.label,
                    divider: o != options.last,
                    trailing: o.selected
                        ? const Icon(Icons.check, color: AppColors.accent)
                        : null,
                    onTap: () => Navigator.of(context).pop(o.value),
                  ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
