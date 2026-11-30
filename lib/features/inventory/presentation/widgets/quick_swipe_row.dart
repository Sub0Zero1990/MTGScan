import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/domain/domain.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_theme.dart';
import '../../l10n/generated/inventory_l10n.dart';

/// Riga con le azioni rapide a scorrimento (Inventario e lista delle carte
/// scansionate):
///
/// - **swipe a destra** (solo per le carte "Da confermare", [onConfirm] non
///   `null`): conferma con lo stato della conferma rapida
///   ([confirmStatus]); la riga resta dov'è e cambia badge;
/// - **swipe a sinistra**: rimuove la riga ([onRemove], tutte le copie:
///   l'etichetta lo dice) o, con [removeCopies], solo quelle copie (lista
///   dello scanner: le copie scansionate). Chi usa la riga deve toglierla dalla lista
///   **subito** in [onRemove] (l'eliminazione vera arriva dopo, dallo
///   stream del repository).
///
/// Le stesse azioni sono azioni di accessibilità della riga (lettori di
/// schermo, controllo vocale), quindi raggiungibili anche senza gesti.
/// Con [enabled] falso (selezione multipla) la riga non scorre.
class QuickSwipeRow extends StatelessWidget {
  const QuickSwipeRow({
    super.key,
    required this.item,
    required this.confirmStatus,
    required this.child,
    this.onConfirm,
    this.onRemove,
    this.enabled = true,
    this.removeCopies,
  });

  final InventoryItem item;

  /// Stato della conferma rapida (`toSell` o `toKeep`).
  final ItemStatus confirmStatus;
  final Widget child;

  /// `null` se la carta non è "Da confermare": niente swipe a destra.
  final VoidCallback? onConfirm;
  final VoidCallback? onRemove;
  final bool enabled;

  /// Copie tolte dallo swipe a sinistra, se non tutta la riga.
  final int? removeCopies;

  /// Swipe a destra possibile per questa riga.
  static bool canConfirm(InventoryItem item) =>
      item.status == ItemStatus.pendingConfirm;

  @override
  Widget build(BuildContext context) {
    final l10n = InventoryL10n.of(context);
    final statusLabel = context.l10n.itemStatus(confirmStatus);
    final part = removeCopies;
    final removeLabel = part != null && part < item.quantity
        ? l10n.inventorySwipeRemoveCopies(part)
        : l10n.inventorySwipeRemove(item.quantity);
    final confirm = enabled ? onConfirm : null;
    final remove = enabled ? onRemove : null;
    final direction = switch ((confirm != null, remove != null)) {
      (true, true) => DismissDirection.horizontal,
      (true, false) => DismissDirection.startToEnd,
      (false, true) => DismissDirection.endToStart,
      (false, false) => DismissDirection.none,
    };
    final confirmColors = confirmStatus == ItemStatus.toKeep
        ? (background: AppColors.keep, foreground: AppColors.background)
        : (background: AppColors.accent, foreground: AppColors.textOnAccent);
    final confirmBackground = _SwipeBackground(
      key: const ValueKey('swipe-confirm-background'),
      color: confirmColors.background,
      foreground: confirmColors.foreground,
      icon: Icons.check,
      label: statusLabel,
      alignment: Alignment.centerLeft,
    );
    final removeBackground = _SwipeBackground(
      key: const ValueKey('swipe-remove-background'),
      color: AppColors.error,
      foreground: AppColors.textPrimary,
      icon: Icons.delete_outline,
      label: removeLabel,
      alignment: Alignment.centerRight,
    );
    return Semantics(
      customSemanticsActions: {
        CustomSemanticsAction(label: l10n.inventoryA11yConfirm(statusLabel)):
            ?confirm,
        CustomSemanticsAction(label: removeLabel): ?remove,
      },
      child: Dismissible(
        key: ValueKey('swipe-${item.id}'),
        direction: direction,
        // Con un solo verso "secondaryBackground" non serve: background è
        // quello del verso possibile.
        background: confirm != null ? confirmBackground : removeBackground,
        secondaryBackground: confirm != null && remove != null
            ? removeBackground
            : null,
        confirmDismiss: (d) async {
          if (d == DismissDirection.startToEnd) {
            // La riga resta (cambia solo il badge).
            confirm?.call();
            return false;
          }
          return true;
        },
        onDismissed: (d) {
          if (d == DismissDirection.endToStart) remove?.call();
        },
        child: child,
      ),
    );
  }
}

class _SwipeBackground extends StatelessWidget {
  const _SwipeBackground({
    super.key,
    required this.color,
    required this.foreground,
    required this.icon,
    required this.label,
    required this.alignment,
  });

  final Color color;
  final Color foreground;
  final IconData icon;
  final String label;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    final start = alignment == Alignment.centerLeft;
    final children = [
      Icon(icon, color: foreground, size: 22),
      const SizedBox(width: AppSpacing.s),
      Flexible(
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.label.copyWith(
            color: foreground,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    ];
    return Container(
      color: color,
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: start ? children : children.reversed.toList(),
      ),
    );
  }
}
