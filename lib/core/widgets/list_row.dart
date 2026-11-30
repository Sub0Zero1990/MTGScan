import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Riga di lista del mockup: miniatura/icona, titolo, sottotitolo, a destra
/// prezzo/badge e chevron opzionale. Separatore inferiore opzionale.
class AppListRow extends StatelessWidget {
  const AppListRow({
    super.key,
    this.leading,
    required this.title,
    this.titleSuffix,
    this.subtitle,
    this.subtitleColor,
    this.trailing,
    this.showChevron = false,
    this.onTap,
    this.onLongPress,
    this.divider = true,
    this.dimmed = false,
    this.padding = const EdgeInsets.symmetric(vertical: AppSpacing.m),
  });

  final Widget? leading;
  final String title;

  /// Testo secondario accanto al titolo (es. "×3").
  final String? titleSuffix;
  final String? subtitle;
  final Color? subtitleColor;
  final Widget? trailing;
  final bool showChevron;
  final VoidCallback? onTap;

  /// Pressione lunga (es. selezione multipla dell'Inventario).
  final VoidCallback? onLongPress;
  final bool divider;

  /// Titolo attenuato (carte escluse).
  final bool dimmed;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final titleStyle = AppTextStyles.rowTitle.copyWith(
      color: dimmed ? AppColors.textSecondary : AppColors.textPrimary,
    );
    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        padding: padding,
        decoration: divider
            ? const BoxDecoration(
                border: Border(bottom: BorderSide(color: AppColors.divider)),
              )
            : null,
        child: Row(
          children: [
            if (leading != null) ...[
              leading!,
              const SizedBox(width: AppSpacing.m),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text.rich(
                    TextSpan(
                      text: title,
                      children: [
                        if (titleSuffix != null)
                          TextSpan(
                            text: ' $titleSuffix',
                            style: titleStyle.copyWith(
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                      ],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: titleStyle,
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.rowSubtitle.copyWith(
                        color: subtitleColor,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: AppSpacing.m),
              trailing!,
            ],
            if (showChevron) ...[
              const SizedBox(width: AppSpacing.s),
              const Icon(
                Icons.chevron_right,
                color: AppColors.textSecondary,
                size: 22,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
