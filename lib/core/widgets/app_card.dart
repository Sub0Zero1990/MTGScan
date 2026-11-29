import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Contenitore arrotondato su superficie scura (card dei mazzi, gruppi di
/// impostazioni, riquadri prezzo). Con [onTap] diventa toccabile.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.l),
    this.color = AppColors.surface,
    this.borderColor,
    this.borderRadius = AppRadius.card,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final Color? borderColor;
  final BorderRadius borderRadius;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: color,
    shape: RoundedRectangleBorder(
      borderRadius: borderRadius,
      side: borderColor == null
          ? BorderSide.none
          : BorderSide(color: borderColor!, width: 1.5),
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(padding: padding, child: child),
    ),
  );
}
