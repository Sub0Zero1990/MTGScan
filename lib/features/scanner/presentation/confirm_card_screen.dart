import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/di/providers.dart';
import '../../../core/domain/domain.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../application/confirm_session.dart';
import '../l10n/generated/scanner_l10n.dart';

/// Conferma carta (mockup p. 4): una riga d'inventario alla volta, "x di N",
/// stampa, lingua, foil, posizione, condizione, Vendi/Tieni, Salta/Conferma.
class ConfirmCardScreen extends ConsumerStatefulWidget {
  const ConfirmCardScreen({super.key, this.itemIds, this.initialIndex = 0});

  /// Righe d'inventario da confermare; `null` = tutte le `pendingConfirm`.
  final List<int>? itemIds;
  final int initialIndex;

  @override
  ConsumerState<ConfirmCardScreen> createState() => _ConfirmCardScreenState();
}

class _ConfirmCardScreenState extends ConsumerState<ConfirmCardScreen> {
  late final ConfirmSession _session;

  @override
  void initState() {
    super.initState();
    _session = ConfirmSession(
      inventory: ref.read(inventoryRepositoryProvider),
      catalog: ref.read(catalogRepositoryProvider),
      prices: ref.read(priceServiceProvider),
      settings: ref.read(settingsStoreProvider),
      itemIds: widget.itemIds,
      initialIndex: widget.initialIndex,
    );
    unawaited(_session.load());
  }

  @override
  void dispose() {
    _session.dispose();
    super.dispose();
  }

  void _close() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.home);
    }
  }

  Future<void> _confirm() async {
    try {
      await _session.confirm();
    } on Object {
      if (!mounted) return;
      ScaffoldMessenger.maybeOf(context)
          ?.showSnackBar(SnackBar(content: Text(context.l10n.errorGeneric)));
    }
  }

  // ---------------------------------------------------------------- Selettori

  Future<void> _pickOtherPrint() async {
    final draft = _session.draft;
    if (draft == null) return;
    final picked = await context.push<CardPrint>(
      AppRoutes.catalogSearch(query: draft.cardPrint.oracleName, select: true),
    );
    if (picked != null && mounted) _session.selectPrint(picked);
  }

  Future<void> _pickLanguage() async {
    final draft = _session.draft;
    if (draft == null) return;
    final l10n = ScannerL10n.of(context);
    final core = context.l10n;
    final options = [
      for (final l in CardLanguage.values)
        if (l.latin || l == draft.language) l,
    ];
    final picked = await showModalBottomSheet<CardLanguage>(
      context: context,
      useRootNavigator: true,
      backgroundColor: AppColors.surface,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screen,
            0,
            AppSpacing.screen,
            AppSpacing.l,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.confirmChooseLanguage, style: AppTextStyles.titleLarge),
              const SizedBox(height: AppSpacing.s),
              for (final l in options)
                AppListRow(
                  key: ValueKey('language-${l.code}'),
                  title: core.language(l),
                  divider: l != options.last,
                  trailing: l == draft.language
                      ? const Icon(Icons.check, color: AppColors.accent)
                      : Text(l.shortLabel, style: AppTextStyles.caption),
                  onTap: () => Navigator.of(context).pop(l),
                ),
            ],
          ),
        ),
      ),
    );
    if (picked != null && mounted) _session.setLanguage(picked);
  }

  Future<void> _pickLocation() async {
    final location = await context.push<StorageLocation>(
      AppRoutes.settingsLocationsPicker,
    );
    if (location == null || !mounted) return;
    int? page;
    if (location.kind == StorageLocationKind.binder) {
      page = await _askPage(
        location.id == _session.draft?.location?.id
            ? _session.draft?.page
            : null,
      );
      if (!mounted) return;
    }
    _session.setLocation(location, page: page);
  }

  /// Pagina del binder (facoltativa): `null` = nessuna pagina.
  Future<int?> _askPage(int? initial) async {
    final result = await showDialog<int>(
      context: context,
      useRootNavigator: true,
      builder: (context) => _PageDialog(initial: initial),
    );
    return result != null && result > 0 ? result : null;
  }

  // ------------------------------------------------------------------- UI

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    body: ListenableBuilder(
      listenable: _session,
      builder: (context, _) {
        final s = _session;
        if (s.loading && s.item == null) {
          return const SafeArea(
            child: Column(
              children: [
                DetailHeader(),
                Expanded(child: Center(child: CircularProgressIndicator())),
              ],
            ),
          );
        }
        if (s.loadFailed) return _errorView(context);
        if (s.finished) return _doneView(context);
        return Column(
          children: [
            _header(context),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screen,
                  AppSpacing.xl,
                  AppSpacing.screen,
                  AppSpacing.l,
                ),
                child: _body(context),
              ),
            ),
            _actions(context),
          ],
        );
      },
    ),
  );

  Widget _header(BuildContext context) {
    final l10n = ScannerL10n.of(context);
    final core = context.l10n;
    final s = _session;
    final card = s.draft!.cardPrint;
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.headerGradientTop, AppColors.headerGradientBottom],
        ),
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(AppRadius.xl),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.xl),
          child: Column(
            children: [
              DetailHeader(
                title: l10n.confirmTitle,
                onBack: _close,
                trailing: Text(
                  core.positionOf(s.position, s.total),
                  key: const ValueKey('confirm-position'),
                  style: AppTextStyles.caption.copyWith(fontSize: 14),
                ),
              ),
              const SizedBox(height: AppSpacing.s),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.screen,
                ),
                child: Row(
                  children: [
                    CardThumbnail(cardPrint: card, width: 104),
                    const SizedBox(width: AppSpacing.l + 2),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            card.oracleName,
                            key: const ValueKey('confirm-card-name'),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.titleLarge.copyWith(
                              fontSize: 26,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            l10n.confirmSetAndNumber(
                              card.setName,
                              card.collectorNumber,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.rowSubtitle.copyWith(
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.l),
                          Text(
                            s.price?.format() ?? l10n.confirmNoPrice,
                            key: const ValueKey('confirm-price'),
                            style: s.price == null
                                ? AppTextStyles.caption
                                : AppTextStyles.amount.copyWith(fontSize: 24),
                          ),
                          const SizedBox(height: AppSpacing.xxs),
                          Text(
                            l10n.confirmMarketTrend,
                            style: AppTextStyles.caption,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _body(BuildContext context) {
    final l10n = ScannerL10n.of(context);
    final core = context.l10n;
    final s = _session;
    final d = s.draft!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: l10n.confirmPrint,
          trailing: l10n.confirmPrintCandidates(s.prints.length),
        ),
        _printChips(context, d),
        const SizedBox(height: AppSpacing.l),
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              _OptionRow(
                key: const ValueKey('confirm-language'),
                label: l10n.confirmLanguage,
                value: core.language(d.language),
                onTap: () => unawaited(_pickLanguage()),
              ),
              _OptionRow(
                label: l10n.confirmFoil,
                trailing: Switch(
                  key: const ValueKey('confirm-foil'),
                  value: d.foil,
                  onChanged: (v) => _session.setFoil(foil: v),
                ),
              ),
              _OptionRow(
                key: const ValueKey('confirm-location'),
                label: l10n.confirmLocation,
                value: d.location == null
                    ? l10n.confirmNoLocation
                    : core.locationLong(d.location, d.page),
                onTap: () => unawaited(_pickLocation()),
                divider: false,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        SectionHeader(
          title: l10n.confirmCondition,
          trailing: s.conditionEstimated
              ? l10n.confirmConditionEstimated(Condition.defaultScanned.code)
              : null,
        ),
        Row(
          children: [
            for (final c in Condition.values) ...[
              if (c != Condition.values.first)
                const SizedBox(width: AppSpacing.s - 1),
              Expanded(
                child: AppChip(
                  shape: AppChipShape.rounded,
                  expanded: true,
                  dense: true,
                  height: 46,
                  key: ValueKey('condition-${c.code}'),
                  label: c.code,
                  selected: c == d.condition,
                  onTap: () => _session.setCondition(c),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        SectionHeader(title: l10n.confirmWhatToDo),
        AppSegmentedControl<ItemStatus>(
          key: const ValueKey('confirm-sell-keep'),
          height: 54,
          selectedColor: AppColors.accent,
          selectedTextColor: AppColors.textOnAccent,
          segments: [
            AppSegment(value: ItemStatus.toSell, label: l10n.confirmSell),
            AppSegment(value: ItemStatus.toKeep, label: l10n.confirmKeep),
            AppSegment(value: ItemStatus.bulk, label: l10n.confirmBulk),
          ],
          selected: d.outcome,
          onChanged: _session.setOutcome,
        ),
      ],
    );
  }

  /// Fino a tre stampe (quella scelta sempre visibile) + "Altre".
  Widget _printChips(BuildContext context, ConfirmDraft d) {
    final l10n = ScannerL10n.of(context);
    var visible = _session.prints.take(3).toList();
    if (!visible.any((p) => p.scryfallId == d.cardPrint.scryfallId)) {
      visible = [...visible.take(2), d.cardPrint];
    }
    Widget chip(Widget child) => Expanded(child: child);
    return Row(
      children: [
        for (final p in visible) ...[
          chip(
            AppChip(
              shape: AppChipShape.rounded,
              expanded: true,
              dense: true,
              height: 46,
              key: ValueKey('print-${p.scryfallId}'),
              label: l10n.confirmSetAndNumber(p.setLabel, p.collectorNumber),
              selected: p.scryfallId == d.cardPrint.scryfallId,
              onTap: () => _session.selectPrint(p),
            ),
          ),
          const SizedBox(width: AppSpacing.s),
        ],
        chip(
          AppChip(
            shape: AppChipShape.rounded,
            expanded: true,
            dense: true,
            height: 46,
            key: const ValueKey('print-other'),
            label: l10n.confirmOtherPrints,
            onTap: () => unawaited(_pickOtherPrint()),
          ),
        ),
      ],
    );
  }

  Widget _actions(BuildContext context) {
    final l10n = ScannerL10n.of(context);
    final saving = _session.saving;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screen,
          AppSpacing.m,
          AppSpacing.screen,
          AppSpacing.xxxl,
        ),
        child: Row(
          children: [
            SizedBox(
              width: 120,
              child: SecondaryButton(
                key: const ValueKey('confirm-skip'),
                label: l10n.confirmSkip,
                onPressed: saving ? null : () => unawaited(_session.skip()),
              ),
            ),
            const SizedBox(width: AppSpacing.s),
            Expanded(
              child: PrimaryButton(
                key: const ValueKey('confirm-save'),
                label: l10n.confirmSave,
                icon: Icons.check,
                loading: saving,
                onPressed: () => unawaited(_confirm()),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Inventario non leggibile: messaggio e Riprova (la carta già
  /// confermata resta salvata).
  Widget _errorView(BuildContext context) {
    final l10n = ScannerL10n.of(context);
    return SafeArea(
      child: Column(
        children: [
          DetailHeader(title: l10n.confirmTitle, onBack: _close),
          Expanded(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
                child: Text(
                  context.l10n.errorGeneric,
                  key: const ValueKey('confirm-error'),
                  textAlign: TextAlign.center,
                  style: AppTextStyles.sectionTitle,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screen,
              0,
              AppSpacing.screen,
              AppSpacing.xxl,
            ),
            child: PrimaryButton(
              key: const ValueKey('confirm-retry'),
              label: l10n.scannerRetry,
              onPressed: () => unawaited(_session.retry()),
            ),
          ),
        ],
      ),
    );
  }

  Widget _doneView(BuildContext context) {
    final l10n = ScannerL10n.of(context);
    final s = _session;
    final message = s.total == 0
        ? l10n.confirmEmpty
        : s.skippedCount > 0
        ? l10n.confirmRemaining(s.skippedCount)
        : l10n.confirmDone;
    return SafeArea(
      child: Column(
        children: [
          DetailHeader(title: l10n.confirmTitle, onBack: _close),
          Expanded(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const IconTile(icon: Icons.check, size: 56),
                    const SizedBox(height: AppSpacing.l),
                    Text(
                      message,
                      key: const ValueKey('confirm-done'),
                      textAlign: TextAlign.center,
                      style: AppTextStyles.sectionTitle,
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screen,
              0,
              AppSpacing.screen,
              AppSpacing.xxl,
            ),
            child: PrimaryButton(
              key: const ValueKey('confirm-close'),
              label: l10n.confirmClose,
              onPressed: _close,
            ),
          ),
        ],
      ),
    );
  }
}

/// Riga del gruppo Lingua / Foil / Posizione.
class _OptionRow extends StatelessWidget {
  const _OptionRow({
    super.key,
    required this.label,
    this.value,
    this.trailing,
    this.onTap,
    this.divider = true,
  });

  final String label;
  final String? value;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool divider;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Container(
      constraints: const BoxConstraints(minHeight: 55),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
      decoration: divider
          ? const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.divider)),
            )
          : null,
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: AppTextStyles.body.copyWith(
                color: AppColors.textPrimary.withValues(alpha: 0.75),
              ),
            ),
          ),
          if (value != null)
            Flexible(
              child: Text(
                value!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.end,
                style: AppTextStyles.label.copyWith(fontSize: 15),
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
  );
}

/// Chiede la pagina del binder; il controller vive con il dialog.
class _PageDialog extends StatefulWidget {
  const _PageDialog({this.initial});

  final int? initial;

  @override
  State<_PageDialog> createState() => _PageDialogState();
}

class _PageDialogState extends State<_PageDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initial?.toString() ?? '',
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() =>
      Navigator.of(context).pop(int.tryParse(_controller.text.trim()));

  @override
  Widget build(BuildContext context) {
    final l10n = ScannerL10n.of(context);
    return AlertDialog(
      backgroundColor: AppColors.surfaceRaised,
      title: Text(l10n.confirmPageTitle, style: AppTextStyles.titleLarge),
      content: TextField(
        key: const ValueKey('confirm-page-field'),
        controller: _controller,
        autofocus: true,
        keyboardType: TextInputType.number,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(4),
        ],
        decoration: InputDecoration(hintText: l10n.confirmPageHint),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.confirmPageNone),
        ),
        TextButton(
          key: const ValueKey('confirm-page-save'),
          onPressed: _submit,
          child: Text(l10n.confirmPageSave),
        ),
      ],
    );
  }
}
