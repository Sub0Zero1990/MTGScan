import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';

/// Gruppo di righe su superficie scura (come "Lingua / Foil / Posizione"
/// della schermata Conferma carta).
class FormGroup extends StatelessWidget {
  const FormGroup({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
    decoration: const BoxDecoration(
      color: AppColors.surface,
      borderRadius: AppRadius.card,
    ),
    clipBehavior: Clip.antiAlias,
    child: Column(
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0)
            const Divider(height: 1, thickness: 1, color: AppColors.divider),
          children[i],
        ],
      ],
    ),
  );
}

/// Riga etichetta → valore (con chevron se toccabile) o controllo a destra.
class FormRow extends StatelessWidget {
  const FormRow({
    super.key,
    required this.label,
    this.value,
    this.trailing,
    this.onTap,
  });

  final String label;
  final String? value;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.l,
          vertical: AppSpacing.xs,
        ),
        child: Row(
          children: [
            Text(
              label,
              style: AppTextStyles.body.copyWith(
                fontSize: 16,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(width: AppSpacing.m),
            Expanded(
              child: value == null
                  ? const SizedBox.shrink()
                  : Text(
                      value!,
                      textAlign: TextAlign.right,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.rowTitle,
                    ),
            ),
            ?trailing,
            if (onTap != null) ...[
              const SizedBox(width: AppSpacing.xs),
              const Icon(
                Icons.chevron_right,
                color: AppColors.textSecondary,
                size: 22,
              ),
            ],
          ],
        ),
      ),
    ),
  );
}

/// Stepper compatto `−  3  +`.
class QuantityStepper extends StatelessWidget {
  const QuantityStepper({
    super.key,
    required this.value,
    required this.onChanged,
    required this.decreaseTooltip,
    required this.increaseTooltip,
    this.min = 1,
  });

  /// `null` = nessun valore (mostra "—").
  final int? value;
  final ValueChanged<int?> onChanged;
  final String decreaseTooltip;
  final String increaseTooltip;

  /// Sotto [min] il valore diventa `null` solo se [min] è 0 (pagina).
  final int min;

  @override
  Widget build(BuildContext context) {
    final v = value;
    final canDecrease = v != null && (min == 0 || v > min);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _StepButton(
          icon: Icons.remove,
          tooltip: decreaseTooltip,
          onTap: canDecrease
              ? () => onChanged(min == 0 && v <= 1 ? null : v - 1)
              : null,
        ),
        SizedBox(
          width: 44,
          child: Text(
            v?.toString() ?? '—',
            textAlign: TextAlign.center,
            style: AppTextStyles.rowTitle.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        _StepButton(
          icon: Icons.add,
          tooltip: increaseTooltip,
          onTap: () => onChanged((v ?? 0) + 1),
        ),
      ],
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({required this.icon, required this.tooltip, this.onTap});

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: Material(
      color: AppColors.surfaceRaised,
      borderRadius: BorderRadius.circular(AppRadius.s),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.s),
        child: SizedBox.square(
          dimension: 36,
          child: Icon(
            icon,
            size: 20,
            color: onTap == null
                ? AppColors.textTertiary
                : AppColors.textPrimary,
          ),
        ),
      ),
    ),
  );
}

/// Titolo piccolo di sezione ("Condizione", "Stato").
class FormSectionLabel extends StatelessWidget {
  const FormSectionLabel(this.text, {super.key, this.trailing});

  final String text;
  final String? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.l, bottom: AppSpacing.s),
    child: Row(
      children: [
        Expanded(
          child: Text(
            text,
            style: AppTextStyles.label.copyWith(
              color: AppColors.textPrimary.withValues(alpha: 0.85),
            ),
          ),
        ),
        if (trailing != null) Text(trailing!, style: AppTextStyles.caption),
      ],
    ),
  );
}
