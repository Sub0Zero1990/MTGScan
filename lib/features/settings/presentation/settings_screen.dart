import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/contracts/contracts.dart';
import '../../../core/di/providers.dart';
import '../../../core/domain/domain.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../inventory/application/quick_confirm_settings.dart';
import '../../pricing/data/price_guide_updater.dart';
import '../../pricing/data/pricing_settings.dart';
import '../l10n/generated/settings_l10n.dart';

/// Hub Impostazioni (icona in alto a destra della Home). OWNER: WP-H.
/// Le sotto-pagine appartengono ai rispettivi package; qui stanno solo le
/// impostazioni trasversali (nome del saluto, conferma rapida, download del
/// price guide).
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = SettingsL10n.of(context);
    final cardTrader = ref.watch(_cardTraderConnectedProvider).value ?? false;
    final ai = ref.watch(_aiConnectedProvider).value ?? false;
    final userName = ref.watch(_userNameProvider).value;
    String status(bool connected) =>
        connected ? l10n.settingsConnected : l10n.settingsNotConnected;

    Widget row(
      String title,
      IconData icon,
      String route, {
      String? subtitle,
      bool last = false,
    }) => AppListRow(
      leading: IconTile(icon: icon, size: 36),
      title: title,
      subtitle: subtitle,
      showChevron: true,
      divider: !last,
      padding: _rowPadding,
      // Al ritorno da una sotto-pagina (es. Collega CardTrader) lo stato
      // "Collegato" va riletto: `isConnected()` non è uno stream.
      onTap: () => unawaited(
        context.push<Object?>(route).then((_) {
          if (context.mounted) ref.invalidate(_cardTraderConnectedProvider);
        }),
      ),
    );

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
          children: [
            const DetailBackRow(),
            Text(l10n.settingsTitle, style: AppTextStyles.screenTitle),
            const SizedBox(height: AppSpacing.xxl),
            _group(l10n.settingsSectionAccounts, [
              row(
                l10n.settingsCardTrader,
                Icons.storefront_outlined,
                AppRoutes.settingsCardTrader,
                subtitle: status(cardTrader),
              ),
              row(
                l10n.settingsOpenRouter,
                Icons.auto_awesome_outlined,
                AppRoutes.aiConnect,
                subtitle: status(ai),
                last: true,
              ),
            ]),
            _group(l10n.settingsSectionCollection, [
              AppListRow(
                key: const ValueKey('settings-user-name'),
                leading: const IconTile(icon: Icons.person_outline, size: 36),
                title: l10n.settingsUserName,
                subtitle: userName ?? l10n.settingsUserNameHint,
                showChevron: true,
                padding: _rowPadding,
                onTap: () => unawaited(_editUserName(context, ref, userName)),
              ),
              const _QuickConfirmRow(),
              row(
                l10n.settingsLocations,
                Icons.inventory_2_outlined,
                AppRoutes.settingsLocations,
              ),
              row(
                l10n.settingsBackup,
                Icons.backup_outlined,
                AppRoutes.settingsBackup,
                last: true,
              ),
            ]),
            _group(l10n.settingsSectionSelling, [
              row(
                l10n.settingsFees,
                Icons.percent,
                AppRoutes.settingsFees,
                last: true,
              ),
            ]),
            _group(l10n.settingsSectionPrices, const [
              _PriceGuideRow(),
              _MobileDataRow(),
            ]),
          ],
        ),
      ),
    );
  }

  static const _rowPadding = EdgeInsets.symmetric(
    horizontal: AppSpacing.l,
    vertical: AppSpacing.m,
  );

  static Widget _group(String title, List<Widget> rows) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: title),
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(children: rows),
        ),
      ],
    ),
  );

  Future<void> _editUserName(
    BuildContext context,
    WidgetRef ref,
    String? current,
  ) async {
    final settings = ref.read(settingsStoreProvider);
    final name = await showDialog<String>(
      context: context,
      useRootNavigator: true,
      builder: (_) => _UserNameDialog(initial: current ?? ''),
    );
    if (name == null) return;
    final trimmed = name.trim();
    await settings.setString(
      SettingsKeys.userName,
      trimmed.isEmpty ? null : trimmed,
    );
  }
}

/// Dialog del nome: possiede il proprio controller (rilasciato quando il
/// dialog esce davvero dall'albero, dopo l'animazione di chiusura).
class _UserNameDialog extends StatefulWidget {
  const _UserNameDialog({required this.initial});

  final String initial;

  @override
  State<_UserNameDialog> createState() => _UserNameDialogState();
}

class _UserNameDialogState extends State<_UserNameDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initial,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = SettingsL10n.of(context);
    return AlertDialog(
      title: Text(l10n.settingsUserNameDialogTitle),
      content: TextField(
        key: const ValueKey('settings-user-name-field'),
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        onSubmitted: (v) => Navigator.of(context).pop(v),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.settingsUserNameCancel),
        ),
        TextButton(
          key: const ValueKey('settings-user-name-save'),
          onPressed: () => Navigator.of(context).pop(_controller.text),
          child: Text(l10n.settingsUserNameSave),
        ),
      ],
    );
  }
}

/// "Listino prezzi Cardmarket · Aggiornato il …" con "Aggiorna ora"
/// (download forzato, anche su rete mobile: è una scelta esplicita).
class _PriceGuideRow extends ConsumerStatefulWidget {
  const _PriceGuideRow();

  @override
  ConsumerState<_PriceGuideRow> createState() => _PriceGuideRowState();
}

class _PriceGuideRowState extends ConsumerState<_PriceGuideRow> {
  bool _running = false;

  Future<void> _refresh() async {
    final l10n = SettingsL10n.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _running = true);
    String message;
    try {
      final outcome = await ref
          .read(priceGuideUpdaterProvider)
          .refresh(force: true);
      // Con `force` l'updater scarica sempre (anche se era in corso un
      // controllo automatico): `skipped`/`deferred` non dovrebbero
      // arrivare, restano gestiti per sicurezza.
      message = switch (outcome) {
        PriceGuideRefreshOutcome.updated => l10n.settingsPriceGuideRefreshed,
        PriceGuideRefreshOutcome.notModified ||
        PriceGuideRefreshOutcome.skipped => l10n.settingsPriceGuideNotModified,
        PriceGuideRefreshOutcome.deferred =>
          l10n.settingsPriceGuideRefreshFailed,
      };
    } on Object {
      message = l10n.settingsPriceGuideRefreshFailed;
    }
    if (!mounted) return;
    setState(() => _running = false);
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = SettingsL10n.of(context);
    final meta = ref.watch(_priceGuideMetaProvider).value;
    final last = meta?.lastSuccess;
    final failed =
        meta?.lastAttempt != null &&
        meta?.lastError != null &&
        (last == null || meta!.lastAttempt!.isAfter(last));
    final subtitle = failed
        ? l10n.settingsPriceGuideFailed
        : last == null
        ? l10n.settingsPriceGuideNever
        : l10n.settingsPriceGuideUpdated(formatSettingsDate(last.toLocal()));
    return AppListRow(
      key: const ValueKey('settings-price-guide'),
      leading: const IconTile(icon: Icons.sync, size: 36),
      title: l10n.settingsPriceGuide,
      subtitle: subtitle,
      padding: SettingsScreen._rowPadding,
      trailing: _running
          ? const SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : TextButton(
              key: const ValueKey('settings-price-guide-refresh'),
              onPressed: () => unawaited(_refresh()),
              style: TextButton.styleFrom(foregroundColor: AppColors.accent),
              child: Text(l10n.settingsPriceGuideRefresh),
            ),
    );
  }
}

/// "Swipe a destra / conferma rapida": Da vendere (default) o Da tenere.
/// Vale per lo swipe a destra dell'Inventario e della lista dello scanner
/// e per "Conferma tutte".
class _QuickConfirmRow extends ConsumerWidget {
  const _QuickConfirmRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = SettingsL10n.of(context);
    final status =
        ref.watch(quickConfirmStatusProvider).value ??
        QuickConfirmSettings.defaultStatus;
    return Container(
      key: const ValueKey('settings-quick-confirm'),
      padding: SettingsScreen._rowPadding,
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.divider)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const IconTile(icon: Icons.swipe_right_outlined, size: 36),
              const SizedBox(width: AppSpacing.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.settingsQuickConfirm,
                      style: AppTextStyles.rowTitle,
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      l10n.settingsQuickConfirmHint,
                      style: AppTextStyles.rowSubtitle,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.m),
          AppSegmentedControl<ItemStatus>(
            key: const ValueKey('settings-quick-confirm-choice'),
            segments: [
              for (final s in QuickConfirmSettings.options)
                AppSegment(value: s, label: context.l10n.itemStatus(s)),
            ],
            selected: status,
            selectedColor: AppColors.accent,
            selectedTextColor: AppColors.textOnAccent,
            onChanged: (s) =>
                unawaited(ref.read(quickConfirmSettingsProvider).save(s)),
          ),
        ],
      ),
    );
  }
}

/// Interruttore "Consenti download su rete mobile" (default: solo Wi-Fi).
class _MobileDataRow extends ConsumerWidget {
  const _MobileDataRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = SettingsL10n.of(context);
    final allowed = ref.watch(_mobileDataProvider).value ?? false;
    void toggle(bool v) => unawaited(
      ref.read(pricingSettingsProvider).savePriceGuideOnMobileData(allowed: v),
    );
    return AppListRow(
      key: const ValueKey('settings-mobile-data'),
      leading: const IconTile(icon: Icons.signal_cellular_alt, size: 36),
      title: l10n.settingsMobileData,
      subtitle: l10n.settingsMobileDataHint,
      divider: false,
      padding: SettingsScreen._rowPadding,
      onTap: () => toggle(!allowed),
      trailing: Switch(
        key: const ValueKey('settings-mobile-data-switch'),
        value: allowed,
        activeThumbColor: AppColors.textOnAccent,
        activeTrackColor: AppColors.accent,
        onChanged: toggle,
      ),
    );
  }
}

/// `29/11/2026 18:05` (formato fisso, indipendente dalla lingua).
String formatSettingsDate(DateTime d) {
  String two(int v) => v.toString().padLeft(2, '0');
  return '${two(d.day)}/${two(d.month)}/${d.year} ${two(d.hour)}:${two(d.minute)}';
}

final _cardTraderConnectedProvider = FutureProvider.autoDispose<bool>(
  (ref) => ref.watch(cardTraderClientProvider).isConnected(),
);

final _aiConnectedProvider = StreamProvider.autoDispose<bool>(
  (ref) => ref
      .watch(aiConnectionServiceProvider)
      .watchStatus()
      .map((s) => s.connected),
);

final _userNameProvider = StreamProvider.autoDispose<String?>(
  (ref) => ref
      .watch(settingsStoreProvider)
      .watchString(SettingsKeys.userName)
      .map((n) => n == null || n.trim().isEmpty ? null : n.trim()),
);

final _priceGuideMetaProvider = StreamProvider.autoDispose<PriceGuideMeta>(
  (ref) => ref.watch(pricingSettingsProvider).watchPriceGuideMeta(),
);

final _mobileDataProvider = StreamProvider.autoDispose<bool>(
  (ref) => ref.watch(pricingSettingsProvider).watchPriceGuideOnMobileData(),
);
