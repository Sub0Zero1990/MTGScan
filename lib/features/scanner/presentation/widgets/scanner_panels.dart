import 'package:material_ui/material_ui.dart';

import '../../../../core/domain/domain.dart';
import '../../../../core/theme/app_theme.dart';
import '../../l10n/generated/scanner_l10n.dart';

/// Pannello inferiore con gli angoli superiori arrotondati (bottom sheet
/// "agganciato" dello scanner).
class ScannerBottomPanel extends StatelessWidget {
  const ScannerBottomPanel({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      padding: EdgeInsets.fromLTRB(
        AppSpacing.screen,
        AppSpacing.xl,
        AppSpacing.screen,
        AppSpacing.xxl + bottom,
      ),
      child: child,
    );
  }
}

/// Pulsante "Carte scansionate (N)" nel pannello in basso: conteggio,
/// totale e carte ancora da confermare; apre la lista delle carte della
/// sessione. Sempre visibile (anche a zero carte, disattivato).
class ScannedCardsButton extends StatelessWidget {
  const ScannedCardsButton({
    super.key,
    required this.count,
    required this.pending,
    required this.total,
    required this.onPressed,
  });

  final int count;
  final int pending;
  final Money total;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = ScannerL10n.of(context);
    final enabled = onPressed != null && count > 0;
    final subtitle = count == 0
        ? l10n.scannerNoneYet
        : pending == 0
        ? l10n.scannerAllConfirmed
        : l10n.scannerToConfirm(pending);
    return Semantics(
      button: true,
      enabled: enabled,
      hint: l10n.scannerOpenList,
      excludeSemantics: true,
      label: [
        l10n.scannerScannedCards(count),
        subtitle,
        if (count > 0) l10n.scannerTotal(total.format()),
      ].join('. '),
      child: Material(
        key: const ValueKey('scan-list-button'),
        color: AppColors.surfaceRaised,
        borderRadius: AppRadius.button,
        child: InkWell(
          onTap: enabled ? onPressed : null,
          borderRadius: AppRadius.button,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.l,
              vertical: AppSpacing.m,
            ),
            child: Row(
              children: [
                Icon(
                  Icons.format_list_bulleted,
                  size: 24,
                  color: enabled ? AppColors.accent : AppColors.textTertiary,
                ),
                const SizedBox(width: AppSpacing.m),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        l10n.scannerScannedCards(count),
                        key: const ValueKey('scan-list-title'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.sectionTitle.copyWith(
                          fontSize: 15,
                          color: enabled
                              ? AppColors.textPrimary
                              : AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              subtitle,
                              key: const ValueKey('scan-list-subtitle'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.caption.copyWith(
                                color: pending > 0
                                    ? AppColors.accent
                                    : AppColors.textSecondary,
                              ),
                            ),
                          ),
                          if (count > 0) ...[
                            const Text(' · ', style: AppTextStyles.caption),
                            Text(
                              l10n.scannerTotal(total.format()),
                              key: const ValueKey('scan-list-total'),
                              maxLines: 1,
                              style: AppTextStyles.caption,
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.s),
                Icon(
                  Icons.keyboard_arrow_up,
                  color: enabled
                      ? AppColors.textPrimary
                      : AppColors.textTertiary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Pulsante circolare scuro della barra in alto (chiudi, flash).
class ScannerRoundButton extends StatelessWidget {
  const ScannerRoundButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.active = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool active;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: Material(
      color: active ? AppColors.accent : AppColors.surfaceRaised,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: SizedBox.square(
          dimension: 46,
          child: Icon(
            icon,
            size: 24,
            color: active ? AppColors.textOnAccent : AppColors.textPrimary,
          ),
        ),
      ),
    ),
  );
}

/// Etichetta di stato sotto il mirino ("✓ Carta riconosciuta").
class ScannerStatusLabel extends StatelessWidget {
  const ScannerStatusLabel({
    super.key,
    required this.text,
    this.highlighted = false,
  });

  final String text;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final color = highlighted ? AppColors.accent : AppColors.textSecondary;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (highlighted) ...[
          Icon(Icons.check, size: 18, color: color),
          const SizedBox(width: AppSpacing.s),
        ],
        Flexible(
          child: Text(
            text,
            key: const ValueKey('scan-status'),
            textAlign: TextAlign.center,
            maxLines: 2,
            style: AppTextStyles.label.copyWith(
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

/// Messaggio breve dopo un'aggiunta ("Lightning Bolt aggiunta") con
/// Annulla, al posto dell'etichetta di stato: non copre l'inquadratura né
/// i pannelli e sparisce da solo.
class ScanFeedbackBar extends StatelessWidget {
  const ScanFeedbackBar({super.key, required this.text, required this.onUndo});

  final String text;
  final VoidCallback? onUndo;

  @override
  Widget build(BuildContext context) {
    final l10n = ScannerL10n.of(context);
    return Container(
      height: 40,
      padding: const EdgeInsets.only(left: AppSpacing.l, right: AppSpacing.xs),
      decoration: const BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: AppRadius.pillAll,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.check, size: 18, color: AppColors.accent),
          const SizedBox(width: AppSpacing.s),
          Flexible(
            child: Text(
              text,
              key: const ValueKey('scan-feedback'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.label.copyWith(
                color: AppColors.accent,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          TextButton(
            key: const ValueKey('scan-undo'),
            onPressed: onUndo,
            child: Text(
              l10n.scannerUndo,
              style: AppTextStyles.label.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
