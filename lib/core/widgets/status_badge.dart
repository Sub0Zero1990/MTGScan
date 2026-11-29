import 'package:material_ui/material_ui.dart';

import '../domain/domain.dart';
import '../l10n/l10n.dart';
import '../theme/app_theme.dart';

/// Badge colorato di stato: "Da vendere" (giallo), "Da tenere" (grigio),
/// "🔒 In mazzo" (blu).
class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status, this.label});

  final ItemStatus status;

  /// Testo alternativo (es. "Esclusa"); default = etichetta dello stato.
  final String? label;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.status(status);
    return AppBadge(
      label: label ?? context.l10n.itemStatus(status),
      foreground: colors.foreground,
      background: colors.background,
      icon: status == ItemStatus.inDeck ? Icons.lock_outline : null,
    );
  }
}

/// Badge generico a pillola.
class AppBadge extends StatelessWidget {
  const AppBadge({
    super.key,
    required this.label,
    required this.foreground,
    required this.background,
    this.icon,
  });

  final String label;
  final Color foreground;
  final Color background;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.s,
      vertical: AppSpacing.xs,
    ),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(AppRadius.xs),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 12, color: foreground),
          const SizedBox(width: AppSpacing.xs),
        ],
        Text(label, style: AppTextStyles.badge.copyWith(color: foreground)),
      ],
    ),
  );
}
