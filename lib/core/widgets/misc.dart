import 'package:material_ui/material_ui.dart';

import '../domain/domain.dart';
import '../theme/app_theme.dart';

/// Pallini dei colori di mana (card dei mazzi e delle idee).
class ColorDots extends StatelessWidget {
  const ColorDots({super.key, required this.colors, this.size = 10});

  final List<MtgColor> colors;
  final double size;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (var i = 0; i < colors.length; i++) ...[
        if (i > 0) SizedBox(width: size * 0.4),
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: AppColors.mana(colors[i]),
            shape: BoxShape.circle,
          ),
        ),
      ],
    ],
  );
}

/// Icona su quadrato arrotondato tinto (voci "Da fare", Idee di mazzo).
class IconTile extends StatelessWidget {
  const IconTile({
    super.key,
    required this.icon,
    this.color = AppColors.accent,
    this.background = AppColors.accentSurface,
    this.size = AppSizes.iconTile,
  });

  final IconData icon;
  final Color color;
  final Color background;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(AppRadius.s),
    ),
    child: Icon(icon, color: color, size: size * 0.5),
  );
}

/// Riquadro informativo blu con lucchetto ("96 carte dei tuoi mazzi…",
/// privacy OpenRouter).
class InfoBanner extends StatelessWidget {
  const InfoBanner({
    super.key,
    required this.text,
    this.icon = Icons.lock_outline,
    this.iconInTile = false,
  });

  final String text;
  final IconData icon;

  /// Icona dentro un [IconTile] (pagina Mazzi) o semplice (OpenRouter).
  final bool iconInTile;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpacing.l),
    decoration: const BoxDecoration(
      color: AppColors.infoSurface,
      borderRadius: AppRadius.card,
    ),
    child: Row(
      crossAxisAlignment: iconInTile
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        if (iconInTile)
          IconTile(
            icon: icon,
            color: AppColors.inDeck,
            background: AppColors.inDeckMuted,
            size: 32,
          )
        else
          Icon(icon, color: AppColors.inDeck, size: 18),
        const SizedBox(width: AppSpacing.m),
        Expanded(
          child: Text(
            text,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textPrimary.withValues(alpha: 0.85),
              height: 1.4,
            ),
          ),
        ),
      ],
    ),
  );
}

/// Titolo di sezione con elemento opzionale a destra ("Stampa · 3 possibili").
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.trailing,
    this.padding = const EdgeInsets.only(bottom: AppSpacing.s),
  });

  final String title;
  final String? trailing;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Padding(
    padding: padding,
    child: Row(
      children: [
        Expanded(
          child: Text(
            title,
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

/// Campo di ricerca arrotondato ("Cerca una carta").
class AppSearchField extends StatelessWidget {
  const AppSearchField({
    super.key,
    required this.hint,
    this.controller,
    this.onChanged,
    this.onSubmitted,
    this.prefixIcon = Icons.search,
    this.autofocus = false,
  });

  final String hint;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final IconData prefixIcon;
  final bool autofocus;

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    onChanged: onChanged,
    onSubmitted: onSubmitted,
    autofocus: autofocus,
    style: AppTextStyles.body,
    cursorColor: AppColors.accent,
    decoration: InputDecoration(
      hintText: hint,
      prefixIcon: Icon(prefixIcon, color: AppColors.textSecondary),
    ),
  );
}

/// Intestazione grande delle schermate principali: titolo a sinistra e
/// testo/azione a destra ("Inventario · 355 carte").
class ScreenTitle extends StatelessWidget {
  const ScreenTitle({
    super.key,
    required this.title,
    this.trailing,
    this.trailingWidget,
  });

  final String title;
  final String? trailing;
  final Widget? trailingWidget;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      Expanded(child: Text(title, style: AppTextStyles.screenTitle)),
      if (trailing != null)
        Text(trailing!, style: AppTextStyles.caption.copyWith(fontSize: 14)),
      ?trailingWidget,
    ],
  );
}

/// Barra superiore delle schermate di dettaglio: indietro, titolo centrato,
/// testo/azione a destra ("Conferma carta · 3 di 14").
class DetailHeader extends StatelessWidget {
  const DetailHeader({
    super.key,
    this.title,
    this.trailing,
    this.onBack,
    this.showBack = true,
  });

  final String? title;
  final Widget? trailing;
  final VoidCallback? onBack;
  final bool showBack;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 56,
    child: Stack(
      alignment: Alignment.center,
      children: [
        if (title != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 72),
            child: Text(
              title!,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.sectionTitle.copyWith(fontSize: 17),
            ),
          ),
        if (showBack)
          Align(
            alignment: Alignment.centerLeft,
            child: IconButton(
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              icon: const Icon(Icons.arrow_back_ios_new, size: 20),
              onPressed: onBack ?? () => Navigator.of(context).maybePop(),
            ),
          ),
        if (trailing != null)
          Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: const EdgeInsets.only(right: AppSpacing.screen),
              child: trailing,
            ),
          ),
      ],
    ),
  );
}
