import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/di/providers.dart';
import '../../../core/domain/domain.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../application/inventory_controllers.dart';
import '../l10n/generated/inventory_l10n.dart';

/// Posizioni fisiche delle carte (binder con pagine, scatole…).
///
/// In [selectMode] (`/settings/locations?select=1`) la schermata serve da
/// selettore: al tocco di una posizione fa `context.pop(storageLocation)`
/// (usato da Conferma carta, WP-B, e dal dettaglio riga). Altrimenti il
/// tocco apre la modifica (nome, tipo, eliminazione).
class LocationsScreen extends ConsumerWidget {
  const LocationsScreen({super.key, this.selectMode = false});

  final bool selectMode;

  static IconData iconFor(StorageLocationKind kind) => switch (kind) {
    StorageLocationKind.binder => Icons.menu_book_outlined,
    StorageLocationKind.box => Icons.inventory_2_outlined,
    StorageLocationKind.deck => Icons.layers_outlined,
    StorageLocationKind.other => Icons.place_outlined,
  };

  static String kindLabel(InventoryL10n l10n, StorageLocationKind kind) =>
      switch (kind) {
        StorageLocationKind.binder => l10n.locationsKindBinder,
        StorageLocationKind.box => l10n.locationsKindBox,
        StorageLocationKind.deck => l10n.locationsKindDeck,
        StorageLocationKind.other => l10n.locationsKindOther,
      };

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final result = await showDialog<_LocationEdit>(
      context: context,
      useRootNavigator: true,
      builder: (_) => const _LocationDialog(),
    );
    if (result == null || result.name.isEmpty) return;
    final loc = await ref
        .read(inventoryRepositoryProvider)
        .addLocation(result.name, kind: result.kind);
    // Nel selettore la posizione appena creata è anche la scelta.
    if (selectMode && context.mounted) context.pop(loc);
  }

  Future<void> _edit(
    BuildContext context,
    WidgetRef ref,
    StorageLocation location,
  ) async {
    final repo = ref.read(inventoryRepositoryProvider);
    final result = await showDialog<_LocationEdit>(
      context: context,
      useRootNavigator: true,
      builder: (_) => _LocationDialog(initial: location),
    );
    if (result == null || !context.mounted) return;
    if (result.delete) {
      final l10n = InventoryL10n.of(context);
      final core = context.l10n;
      final ok = await showDialog<bool>(
        context: context,
        useRootNavigator: true,
        builder: (context) => AlertDialog(
          content: Text(l10n.locationsDeleteConfirm(location.name)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(core.actionCancel),
            ),
            TextButton(
              key: const ValueKey('confirm-delete-location'),
              onPressed: () => Navigator.of(context).pop(true),
              style: TextButton.styleFrom(foregroundColor: AppColors.error),
              child: Text(core.actionDelete),
            ),
          ],
        ),
      );
      if (ok == true) await repo.deleteLocation(location.id);
      return;
    }
    if (result.name.isEmpty) return;
    await repo.updateLocation(
      location.copyWith(name: result.name, kind: result.kind),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = InventoryL10n.of(context);
    final locations = ref.watch(storageLocationsProvider);
    final counts = ref.watch(cardsPerLocationProvider).value ?? const {};
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screen,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const DetailBackRow(),
                  Text(
                    selectMode
                        ? l10n.locationsSelectTitle
                        : l10n.locationsTitle,
                    style: AppTextStyles.screenTitle,
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                ],
              ),
            ),
            Expanded(
              child: AsyncValueView(
                value: locations,
                onRetry: () => ref.invalidate(storageLocationsProvider),
                data: (list) => list.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.xxl),
                          child: Text(
                            l10n.locationsEmpty,
                            textAlign: TextAlign.center,
                            style: AppTextStyles.caption,
                          ),
                        ),
                      )
                    : ListView(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.screen,
                        ),
                        children: [
                          AppCard(
                            padding: EdgeInsets.zero,
                            child: Column(
                              children: [
                                for (final loc in list)
                                  AppListRow(
                                    key: ValueKey('location-${loc.id}'),
                                    leading: IconTile(
                                      icon: iconFor(loc.kind),
                                      size: 36,
                                      color: loc.kind == StorageLocationKind.box
                                          ? AppColors.inDeck
                                          : AppColors.accent,
                                      background:
                                          loc.kind == StorageLocationKind.box
                                          ? AppColors.inDeckMuted
                                          : AppColors.accentSurface,
                                    ),
                                    title: loc.name,
                                    subtitle: l10n.locationsSubtitle(
                                      kindLabel(l10n, loc.kind),
                                      context.l10n.cardCount(
                                        counts[loc.id] ?? 0,
                                      ),
                                    ),
                                    showChevron: selectMode,
                                    trailing: selectMode
                                        ? null
                                        : const Icon(
                                            Icons.edit_outlined,
                                            size: 20,
                                            color: AppColors.textSecondary,
                                          ),
                                    divider: loc != list.last,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppSpacing.l,
                                      vertical: AppSpacing.m,
                                    ),
                                    onTap: selectMode
                                        ? () => context.pop(loc)
                                        : () => unawaited(
                                            _edit(context, ref, loc),
                                          ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screen,
                AppSpacing.m,
                AppSpacing.screen,
                AppSpacing.l,
              ),
              child: SecondaryButton(
                key: const ValueKey('locations-add'),
                label: l10n.locationsAdd,
                icon: Icons.add,
                onPressed: () => unawaited(_add(context, ref)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Risultato del dialog di creazione/modifica.
class _LocationEdit {
  const _LocationEdit({
    required this.name,
    required this.kind,
    this.delete = false,
  });

  final String name;
  final StorageLocationKind kind;
  final bool delete;
}

class _LocationDialog extends StatefulWidget {
  const _LocationDialog({this.initial});

  final StorageLocation? initial;

  @override
  State<_LocationDialog> createState() => _LocationDialogState();
}

class _LocationDialogState extends State<_LocationDialog> {
  late final _name = TextEditingController(text: widget.initial?.name ?? '');
  late StorageLocationKind _kind =
      widget.initial?.kind ?? StorageLocationKind.binder;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _submit() =>
      Navigator.of(context)
          .pop(_LocationEdit(name: _name.text.trim(), kind: _kind));

  @override
  Widget build(BuildContext context) {
    final l10n = InventoryL10n.of(context);
    final core = context.l10n;
    return AlertDialog(
      backgroundColor: AppColors.surfaceRaised,
      title: Text(
        widget.initial == null ? l10n.locationsAdd : l10n.locationsEdit,
        style: AppTextStyles.sectionTitle,
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            key: const ValueKey('location-name'),
            controller: _name,
            autofocus: true,
            style: AppTextStyles.body,
            cursorColor: AppColors.accent,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: l10n.locationsName,
              hintText: l10n.locationsNameHint,
            ),
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: AppSpacing.l),
          Text(l10n.locationsKind, style: AppTextStyles.caption),
          const SizedBox(height: AppSpacing.s),
          Wrap(
            spacing: AppSpacing.s,
            runSpacing: AppSpacing.s,
            children: [
              for (final k in StorageLocationKind.values)
                AppChip(
                  key: ValueKey('location-kind-${k.name}'),
                  label: LocationsScreen.kindLabel(l10n, k),
                  selected: _kind == k,
                  onTap: () => setState(() => _kind = k),
                ),
            ],
          ),
        ],
      ),
      actions: [
        if (widget.initial != null)
          TextButton(
            key: const ValueKey('location-delete'),
            onPressed: () =>
                Navigator.of(context)
                    .pop(_LocationEdit(name: '', kind: _kind, delete: true)),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: Text(core.actionDelete),
          ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(core.actionCancel),
        ),
        TextButton(
          key: const ValueKey('location-save'),
          onPressed: _submit,
          child: Text(core.actionSave),
        ),
      ],
    );
  }
}
