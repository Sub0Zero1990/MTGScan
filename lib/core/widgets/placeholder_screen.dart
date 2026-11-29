import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../theme/app_theme.dart';

/// Schermata segnaposto usata da WP0 per ogni route. Il package
/// proprietario la sostituisce con la schermata vera (stesso nome di classe
/// e stesso costruttore, vedi docs/ARCHITECTURE.md).
class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({
    super.key,
    required this.title,
    required this.owner,
    this.details,
    this.showBack = false,
    this.icon = Icons.construction_outlined,
  });

  final String title;

  /// Work package proprietario (es. `WP-C`).
  final String owner;

  /// Parametri ricevuti dalla route, mostrati per debug.
  final String? details;
  final bool showBack;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (showBack)
              const DetailBackRow()
            else
              const SizedBox(height: AppSpacing.xxxl),
            Text(title, style: AppTextStyles.screenTitle),
            const SizedBox(height: AppSpacing.xxl),
            Expanded(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: 48, color: AppColors.textTertiary),
                    const SizedBox(height: AppSpacing.l),
                    Text(
                      context.l10n.placeholderTitle,
                      style: AppTextStyles.sectionTitle,
                    ),
                    const SizedBox(height: AppSpacing.s),
                    Text(
                      context.l10n.placeholderBody(owner),
                      textAlign: TextAlign.center,
                      style: AppTextStyles.caption,
                    ),
                    if (details != null) ...[
                      const SizedBox(height: AppSpacing.s),
                      Text(
                        details!,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.textTertiary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Riga con solo il pulsante indietro (allineato al margine).
class DetailBackRow extends StatelessWidget {
  const DetailBackRow({super.key});

  // `Align`: in una `ListView` (che allarga i figli) la freccia resterebbe
  // altrimenti al centro.
  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: Padding(
      padding: const EdgeInsets.only(top: AppSpacing.s, bottom: AppSpacing.s),
      child: Transform.translate(
        offset: const Offset(-12, 0),
        child: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
    ),
  );
}
