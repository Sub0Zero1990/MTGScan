import 'dart:async';

import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/domain/domain.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../inventory/application/inventory_controllers.dart';
import '../../../inventory/application/inventory_quick_actions.dart';
import '../../../inventory/application/quick_confirm_settings.dart';
import '../../../inventory/l10n/generated/inventory_l10n.dart';
import '../../../inventory/presentation/widgets/inventory_row_tile.dart';
import '../../../inventory/presentation/widgets/quick_swipe_row.dart';
import '../../../inventory/presentation/widgets/quick_undo_snack_bar.dart';
import '../../application/scan_session.dart';
import '../../l10n/generated/scanner_l10n.dart';

/// Apre la lista delle carte scansionate in questa sessione (modale dal
/// basso, trascinabile). [onReview] apre Conferma carta per le righe date
/// (sopra la lista, che resta aperta sotto).
Future<void> showScannedCardsSheet(
  BuildContext context, {
  required ScanSession session,
  required Future<void> Function(List<int> itemIds) onReview,
}) => showModalBottomSheet<void>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  useSafeArea: true,
  backgroundColor: AppColors.surface,
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
  ),
  clipBehavior: Clip.antiAlias,
  builder: (_) => ScannedCardsSheet(session: session, onReview: onReview),
);

/// Lista delle carte della sessione: nome, set, prezzo, stato aggiornato
/// dal vivo, conteggio e totale. Tocco su una carta → Conferma carta per
/// quella; **Rivedi tutte** → Conferma carta "1 di N"; **Conferma tutte**
/// → le righe ancora da confermare con lo stato della conferma rapida;
/// swipe come nell'Inventario (destra conferma, sinistra rimuove le copie
/// scansionate, non le altre copie della riga), con Annulla.
class ScannedCardsSheet extends ConsumerStatefulWidget {
  const ScannedCardsSheet({
    super.key,
    required this.session,
    required this.onReview,
  });

  final ScanSession session;
  final Future<void> Function(List<int> itemIds) onReview;

  @override
  ConsumerState<ScannedCardsSheet> createState() => _ScannedCardsSheetState();
}

class _ScannedCardsSheetState extends ConsumerState<ScannedCardsSheet> {
  /// Messaggi brevi dentro la lista (sopra il modale, non sotto).
  final _messenger = GlobalKey<ScaffoldMessengerState>();

  /// Righe tolte con lo swipe in attesa della rimozione.
  final Set<int> _hidden = {};
  bool _busy = false;

  ScanSession get _session => widget.session;

  void _showError() {
    if (!mounted) return;
    _messenger.currentState
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(context.l10n.errorGeneric)));
  }

  void _showResult(String text, Future<Object?> Function() onUndo) {
    final messenger = _messenger.currentState;
    if (messenger == null || !mounted) return;
    showQuickUndoSnackBar(
      messenger,
      text: text,
      undoLabel: ScannerL10n.of(context).scannerUndo,
      onUndo: onUndo,
    );
  }

  Future<void> _confirm(ScannedRow row) async {
    final l10n = InventoryL10n.of(context);
    final core = context.l10n;
    final QuickStatusResult result;
    final ItemStatus status;
    try {
      status = await resolveQuickConfirmStatus(ref);
      result = await _session.confirm([row.item.id], status);
    } on Object {
      _showError();
      return;
    }
    if (result.isEmpty) return;
    _showResult(
      l10n.inventoryCardStatusChanged(
        row.item.cardPrint.oracleName,
        core.itemStatus(status),
      ),
      () => _session.undoConfirm(result),
    );
  }

  Future<void> _confirmAll() async {
    if (_busy) return;
    final l10n = ScannerL10n.of(context);
    final core = context.l10n;
    setState(() => _busy = true);
    final QuickStatusResult result;
    final ItemStatus status;
    try {
      status = await resolveQuickConfirmStatus(ref);
      result = await _session.confirmAll(status);
    } on Object {
      if (mounted) setState(() => _busy = false);
      _showError();
      return;
    }
    if (!mounted) return;
    setState(() => _busy = false);
    if (result.isEmpty) return;
    _showResult(
      l10n.scannerConfirmAllDone(result.changedCopies, core.itemStatus(status)),
      () => _session.undoConfirm(result),
    );
  }

  void _remove(ScannedRow row) {
    final id = row.item.id;
    setState(() => _hidden.add(id));
    unawaited(_doRemove(row));
  }

  Future<void> _doRemove(ScannedRow row) async {
    final id = row.item.id;
    final l10n = InventoryL10n.of(context);
    final name = row.item.cardPrint.oracleName;
    final ScanRemoval? removal;
    try {
      removal = await _session.remove(id);
    } on Object {
      await _unhide(id);
      _showError();
      return;
    }
    if (removal == null) {
      await _unhide(id);
      return;
    }
    final copies = removal.copies;
    _showResult(
      copies == 1
          ? l10n.inventoryRemovedCard(name)
          : l10n.inventoryRemovedCards(name, copies),
      () => _session.undoRemove(removal!),
    );
  }

  /// Una riga scorsa via deve uscire dall'albero prima di tornare.
  Future<void> _unhide(int id) async {
    await SchedulerBinding.instance.endOfFrame;
    if (mounted) setState(() => _hidden.remove(id));
  }

  @override
  Widget build(BuildContext context) {
    final status =
        ref.watch(quickConfirmStatusProvider).value ??
        QuickConfirmSettings.defaultStatus;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      minChildSize: 0.4,
      snap: true,
      builder: (context, controller) => ScaffoldMessenger(
        key: _messenger,
        // I messaggi brevi compaiono sopra i pulsanti in basso.
        child: ListenableBuilder(
          listenable: _session,
          builder: (context, _) => Scaffold(
            backgroundColor: Colors.transparent,
            body: _content(context, controller, status),
            bottomNavigationBar: _actions(context, status),
          ),
        ),
      ),
    );
  }

  Widget _content(
    BuildContext context,
    ScrollController controller,
    ItemStatus status,
  ) {
    final l10n = ScannerL10n.of(context);
    final all = _session.rows;
    final ids = {for (final r in all) r.item.id};
    _hidden.removeWhere((id) => !ids.contains(id));
    final rows = [
      for (final r in all)
        if (!_hidden.contains(r.item.id)) r,
    ];
    final pending = _session.pendingCount;
    final summary = [
      l10n.scannerCardsCount(_session.count),
      if (pending > 0) l10n.scannerToConfirm(pending),
    ].join(' · ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            width: 36,
            height: 4,
            margin: const EdgeInsets.symmetric(vertical: AppSpacing.m),
            decoration: const BoxDecoration(
              color: AppColors.surfaceHighlight,
              borderRadius: AppRadius.pillAll,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        l10n.scannerScannedTitle,
                        style: AppTextStyles.titleLarge,
                      ),
                    ),
                  ),
                  Text(
                    l10n.scannerTotal(_session.total.format()),
                    key: const ValueKey('scan-sheet-total'),
                    style: AppTextStyles.caption.copyWith(fontSize: 14),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                summary,
                key: const ValueKey('scan-sheet-summary'),
                style: AppTextStyles.caption.copyWith(
                  color: pending > 0
                      ? AppColors.accent
                      : AppColors.textSecondary,
                ),
              ),
              if (rows.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  l10n.scannerSwipeHint,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.textTertiary,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.s),
        Expanded(
          child: rows.isEmpty
              ? ListView(
                  controller: controller,
                  padding: const EdgeInsets.all(AppSpacing.xxl),
                  children: [
                    Text(
                      l10n.scannerSheetEmpty,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.caption,
                    ),
                  ],
                )
              : ListView.builder(
                  key: const ValueKey('scan-sheet-list'),
                  controller: controller,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.screen,
                  ),
                  itemCount: rows.length,
                  itemBuilder: (context, i) {
                    final row = rows[i];
                    return QuickSwipeRow(
                      key: ValueKey('scan-sheet-row-${row.item.id}'),
                      item: row.item,
                      confirmStatus: status,
                      onConfirm: row.pending
                          ? () => unawaited(_confirm(row))
                          : null,
                      onRemove: () => _remove(row),
                      // Solo le copie scansionate: le altre della riga
                      // (già presenti prima) restano.
                      removeCopies: row.copies,
                      child: InventoryRowTile(
                        row: InventoryRow(
                          item: row.item,
                          unitPrice: row.unitPrice,
                        ),
                        divider: i < rows.length - 1,
                        onTap: () => unawaited(widget.onReview([row.item.id])),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  /// "Conferma tutte" e "Rivedi tutte".
  Widget _actions(BuildContext context, ItemStatus status) {
    final l10n = ScannerL10n.of(context);
    final pending = _session.pendingCount;
    final empty = _session.rows.isEmpty;
    return Container(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.divider)),
      ),
      padding: EdgeInsets.fromLTRB(
        AppSpacing.screen,
        AppSpacing.l,
        AppSpacing.screen,
        AppSpacing.l + MediaQuery.paddingOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          PrimaryButton(
            key: const ValueKey('scan-confirm-all'),
            label: l10n.scannerConfirmAll(context.l10n.itemStatus(status)),
            icon: Icons.done_all,
            loading: _busy,
            onPressed: pending == 0 ? null : () => unawaited(_confirmAll()),
          ),
          const SizedBox(height: AppSpacing.s),
          SecondaryButton(
            key: const ValueKey('scan-review-all'),
            label: l10n.scannerReviewAll,
            onPressed: empty
                ? null
                : () => unawaited(widget.onReview(_session.itemIds)),
          ),
        ],
      ),
    );
  }
}
