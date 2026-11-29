import 'package:material_ui/material_ui.dart';

import '../../../../core/domain/domain.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../application/scan_session.dart';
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

/// Singola: carta riconosciuta con Correggi / Conferma (mockup p. 2).
class ScanResultSheet extends StatelessWidget {
  const ScanResultSheet({
    super.key,
    required this.result,
    required this.onFix,
    required this.onConfirm,
    this.busy = false,
  });

  final ScanResult result;
  final VoidCallback onFix;
  final VoidCallback onConfirm;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final l10n = ScannerL10n.of(context);
    final core = context.l10n;
    final card = result.cardPrint;
    final price = result.price;
    return ScannerBottomPanel(
      child: Column(
        key: const ValueKey('scan-result-sheet'),
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CardThumbnail(cardPrint: card, width: 46),
              const SizedBox(width: AppSpacing.l),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      card.oracleName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.titleLarge,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      l10n.scannerSetAndNumber(
                        card.setName,
                        card.collectorNumber,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.rowSubtitle.copyWith(fontSize: 14),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      l10n.scannerCardDetails(
                        core.language(result.language),
                        result.foil ? core.foil : core.nonFoil,
                        result.condition.code,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.rowSubtitle.copyWith(fontSize: 14),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.s),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const SizedBox(height: AppSpacing.s),
                  Text(price?.format() ?? '—', style: AppTextStyles.amount),
                  Text(core.trend, style: AppTextStyles.caption),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.l),
          Row(
            children: [
              SizedBox(
                width: 120,
                child: SecondaryButton(
                  key: const ValueKey('scan-fix'),
                  label: l10n.scannerFix,
                  onPressed: busy ? null : onFix,
                ),
              ),
              const SizedBox(width: AppSpacing.s),
              Expanded(
                child: PrimaryButton(
                  key: const ValueKey('scan-confirm'),
                  label: l10n.scannerConfirm,
                  icon: Icons.check,
                  loading: busy,
                  onPressed: onConfirm,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Una riga dei pannelli a lista: carta e prezzo (se già noto).
typedef ScanPanelRow = ({CardPrint cardPrint, Money? price});

/// Righe da carte aggiunte in Raffica/Lotto.
List<ScanPanelRow> rowsOfEntries(List<ScannedEntry> entries) => [
  for (final e in entries) (cardPrint: e.cardPrint, price: e.price),
];

/// Singola con più carte riconosciute insieme: elenco, totale e "Rivedi N
/// carte" (Conferma carta "1 di N") o Annulla.
class ScanGroupSheet extends StatelessWidget {
  const ScanGroupSheet({
    super.key,
    required this.results,
    required this.total,
    required this.onDismiss,
    required this.onReview,
    this.busy = false,
  });

  final List<ScanResult> results;
  final Money total;
  final VoidCallback onDismiss;
  final VoidCallback onReview;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final l10n = ScannerL10n.of(context);
    return ScanListPanel(
      key: const ValueKey('scan-group-sheet'),
      title: l10n.scannerCardsRecognized(results.length),
      summary: total.format(),
      rows: [for (final r in results) (cardPrint: r.cardPrint, price: r.price)],
      emptyText: '',
      action: Row(
        children: [
          SizedBox(
            width: 120,
            child: SecondaryButton(
              key: const ValueKey('scan-group-dismiss'),
              label: l10n.scannerGroupDismiss,
              onPressed: busy ? null : onDismiss,
            ),
          ),
          const SizedBox(width: AppSpacing.s),
          Expanded(
            child: PrimaryButton(
              key: const ValueKey('scan-group-review'),
              label: l10n.scannerReviewCards(results.length),
              loading: busy,
              onPressed: onReview,
            ),
          ),
        ],
      ),
    );
  }
}

/// Raffica ("In coda") e Lotto: intestazione con conteggio e totale, ultime
/// carte aggiunte e azione opzionale (mockup p. 3).
class ScanListPanel extends StatelessWidget {
  const ScanListPanel({
    super.key,
    required this.title,
    required this.summary,
    required this.rows,
    required this.emptyText,
    this.action,
    this.visibleRows = 3,
  });

  final String title;
  final String summary;
  final List<ScanPanelRow> rows;
  final String emptyText;
  final Widget? action;
  final int visibleRows;

  @override
  Widget build(BuildContext context) {
    final shown = rows.length <= visibleRows
        ? rows
        : rows.sublist(rows.length - visibleRows);
    return ScannerBottomPanel(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: AppTextStyles.sectionTitle.copyWith(fontSize: 15),
                ),
              ),
              Text(
                summary,
                key: const ValueKey('scan-list-summary'),
                style: AppTextStyles.caption.copyWith(fontSize: 14),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          if (shown.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.l),
              child: Text(emptyText, style: AppTextStyles.caption),
            )
          else
            for (var i = 0; i < shown.length; i++)
              _EntryRow(entry: shown[i], divider: i < shown.length - 1),
          if (action != null) ...[
            const SizedBox(height: AppSpacing.l),
            action!,
          ],
        ],
      ),
    );
  }
}

class _EntryRow extends StatelessWidget {
  const _EntryRow({required this.entry, required this.divider});

  final ScanPanelRow entry;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final card = entry.cardPrint;
    return AppListRow(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.m),
      divider: divider,
      leading: CardThumbnail(cardPrint: card, width: 22),
      title: card.oracleName,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            card.setLabel,
            style: AppTextStyles.caption.copyWith(fontSize: 14),
          ),
          const SizedBox(width: AppSpacing.xl),
          Text(entry.price?.format() ?? '—', style: AppTextStyles.rowTitle),
        ],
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
