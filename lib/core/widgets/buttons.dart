import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Pulsante primario giallo a tutta larghezza ("Conferma", "Salva prezzo").
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.expanded = true,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool expanded;
  final bool loading;

  @override
  Widget build(BuildContext context) => _AppButton(
    label: label,
    onPressed: loading ? null : onPressed,
    icon: icon,
    expanded: expanded,
    loading: loading,
    background: AppColors.accent,
    foreground: AppColors.textOnAccent,
  );
}

/// Pulsante secondario scuro ("Correggi", "Salta").
class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.expanded = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool expanded;

  @override
  Widget build(BuildContext context) => _AppButton(
    label: label,
    onPressed: onPressed,
    icon: icon,
    expanded: expanded,
    background: AppColors.surfaceRaised,
    foreground: AppColors.textPrimary,
  );
}

/// Pulsante quasi nero su sfondo giallo ("Rivedi e pubblica").
class InkButton extends StatelessWidget {
  const InkButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.trailingIcon,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? trailingIcon;

  @override
  Widget build(BuildContext context) => _AppButton(
    label: label,
    onPressed: onPressed,
    trailingIcon: trailingIcon,
    expanded: true,
    background: AppColors.accentInk,
    foreground: AppColors.textPrimary,
  );
}

/// Link testuale centrato con icona ("Esporta file per Cardmarket", "Non ora").
class AppTextButton extends StatelessWidget {
  const AppTextButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onPressed,
    style: TextButton.styleFrom(
      minimumSize: const Size(AppSizes.minTouch, AppSizes.minTouch),
      foregroundColor: AppColors.textPrimary,
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 20),
          const SizedBox(width: AppSpacing.s),
        ],
        Text(label, style: AppTextStyles.button),
      ],
    ),
  );
}

class _AppButton extends StatelessWidget {
  const _AppButton({
    required this.label,
    required this.onPressed,
    required this.background,
    required this.foreground,
    required this.expanded,
    this.icon,
    this.trailingIcon,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final Color background;
  final Color foreground;
  final bool expanded;
  final IconData? icon;
  final IconData? trailingIcon;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (loading)
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.s),
            child: SizedBox.square(
              dimension: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: foreground,
              ),
            ),
          )
        else if (icon != null) ...[
          Icon(icon, size: 20, color: foreground),
          const SizedBox(width: AppSpacing.s),
        ],
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.button.copyWith(color: foreground),
          ),
        ),
        if (trailingIcon != null) ...[
          const SizedBox(width: AppSpacing.s),
          Icon(trailingIcon, size: 20, color: foreground),
        ],
      ],
    );
    return SizedBox(
      width: expanded ? double.infinity : null,
      height: AppSizes.buttonHeight,
      child: Material(
        color: enabled ? background : background.withValues(alpha: 0.4),
        borderRadius: AppRadius.button,
        child: InkWell(
          onTap: onPressed,
          borderRadius: AppRadius.button,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
            child: Center(child: content),
          ),
        ),
      ),
    );
  }
}
