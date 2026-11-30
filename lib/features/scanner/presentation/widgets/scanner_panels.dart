import 'package:material_ui/material_ui.dart';

import '../../../../core/domain/domain.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../application/scan_session.dart';
import '../../application/scanner_options.dart';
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

/// Una riga dei pannelli a lista: carta e prezzo (se già noto).
typedef ScanPanelRow = ({CardPrint cardPrint, Money? price});

/// Righe dalle carte aggiunte in questa sessione.
List<ScanPanelRow> rowsOfEntries(List<ScannedEntry> entries) => [
  for (final e in entries) (cardPrint: e.cardPrint, price: e.price),
];

/// Carte della sessione (da confermare o aggiunte): intestazione con
/// conteggio e totale, ultime carte e azione opzionale (mockup p. 3).
/// Con [onRowTap] le righe si toccano (indice in [rows]).
class ScanListPanel extends StatelessWidget {
  const ScanListPanel({
    super.key,
    required this.title,
    required this.summary,
    required this.rows,
    this.emptyText = '',
    this.action,
    this.onRowTap,
    this.visibleRows = 3,
  });

  final String title;
  final String summary;
  final List<ScanPanelRow> rows;
  final String emptyText;
  final Widget? action;
  final ValueChanged<int>? onRowTap;
  final int visibleRows;

  @override
  Widget build(BuildContext context) {
    final first = rows.length <= visibleRows ? 0 : rows.length - visibleRows;
    final shown = rows.sublist(first);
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
              _EntryRow(
                key: ValueKey('scan-row-${first + i}'),
                entry: shown[i],
                divider: i < shown.length - 1,
                onTap: onRowTap == null ? null : () => onRowTap!(first + i),
              ),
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
  const _EntryRow({
    super.key,
    required this.entry,
    required this.divider,
    this.onTap,
  });

  final ScanPanelRow entry;
  final bool divider;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final card = entry.cardPrint;
    return AppListRow(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.m),
      divider: divider,
      onTap: onTap,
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

/// Opzioni rapide dello scanner, sotto l'inquadratura (a portata di
/// pollice): "Conferma" on/off e la destinazione "Da vendere" / "Lotto
/// bulk". Un tocco cambia l'opzione; si rimpicciolisce sugli schermi
/// stretti invece di andare a capo.
class ScannerQuickOptions extends StatelessWidget {
  const ScannerQuickOptions({
    super.key,
    required this.options,
    required this.onConfirmChanged,
    required this.onDestinationChanged,
  });

  final ScannerOptions options;
  final ValueChanged<bool> onConfirmChanged;
  final ValueChanged<ScanDestination> onDestinationChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = ScannerL10n.of(context);
    return Semantics(
      container: true,
      label: l10n.scannerQuickOptions,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _ConfirmToggle(
              on: options.confirmCards,
              onChanged: onConfirmChanged,
            ),
            const SizedBox(width: AppSpacing.s),
            AppSegmentedControl<ScanDestination>(
              key: const ValueKey('scan-destination'),
              height: 46,
              pill: true,
              expanded: false,
              segments: [
                AppSegment(
                  value: ScanDestination.toSell,
                  label: l10n.scannerDestinationToSell,
                ),
                AppSegment(
                  value: ScanDestination.bulk,
                  label: l10n.scannerDestinationBulk,
                ),
              ],
              selected: options.destination,
              onChanged: onDestinationChanged,
            ),
          ],
        ),
      ),
    );
  }
}

/// Interruttore "Conferma" a pillola: giallo con la spunta quando è
/// attivo.
class _ConfirmToggle extends StatelessWidget {
  const _ConfirmToggle({required this.on, required this.onChanged});

  final bool on;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = ScannerL10n.of(context);
    final color = on ? AppColors.textOnAccent : AppColors.textPrimary;
    return Tooltip(
      message: on ? l10n.scannerConfirmCardsOn : l10n.scannerConfirmCardsOff,
      child: Semantics(
        button: true,
        toggled: on,
        child: Material(
          key: const ValueKey('scan-option-confirm'),
          color: on ? AppColors.accent : AppColors.surface,
          shape: const StadiumBorder(),
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: () => onChanged(!on),
            child: Container(
              height: 46,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    on ? Icons.check_circle : Icons.radio_button_unchecked,
                    size: 20,
                    color: color,
                  ),
                  const SizedBox(width: AppSpacing.s),
                  Text(
                    l10n.scannerConfirmCards,
                    style: AppTextStyles.label.copyWith(
                      fontWeight: FontWeight.w600,
                      color: color,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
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
