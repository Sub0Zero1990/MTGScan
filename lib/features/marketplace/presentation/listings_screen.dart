import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/di/providers.dart';
import '../../../core/domain/domain.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../application/marketplace_ui_providers.dart';
import '../l10n/generated/marketplace_l10n.dart';
import 'widgets/plan_rows.dart';

/// Annunci (mockup p. 6): strategia di prezzo, carte da vendere con le
/// esclusioni per i mazzi, lotto bulk, totali e pubblicazione.
class ListingsScreen extends ConsumerStatefulWidget {
  const ListingsScreen({super.key, this.showImages = true});

  /// `false` nei golden test (miniature segnaposto).
  final bool showImages;

  @override
  ConsumerState<ListingsScreen> createState() => _ListingsScreenState();
}

class _ListingsScreenState extends ConsumerState<ListingsScreen> {
  bool _exporting = false;

  @override
  void initState() {
    super.initState();
    // Polling singolo all'apertura: le vendite su CardTrader aggiornano
    // inventario e to-do senza aspettare il polling periodico.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_syncOrders(silent: true));
    });
  }

  Future<void> _syncOrders({bool silent = false}) async {
    final l10n = MarketplaceL10n.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final result = await ref.read(orderSyncServiceProvider).poll();
      if (!mounted || result.newSales.isEmpty) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text(l10n.listingsOrdersSynced(result.newSales.length)),
        ),
      );
    } on Object {
      if (!mounted || silent) return;
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.listingsOrdersSyncFailed)),
      );
    }
  }

  Future<void> _publish(PricingStrategy strategy) async {
    final l10n = MarketplaceL10n.of(context);
    final connected = await ref.read(cardTraderClientProvider).isConnected();
    if (!mounted) return;
    if (!connected) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.listingsNotConnected),
          action: SnackBarAction(
            label: l10n.listingsConnectAction,
            onPressed: () =>
                unawaited(context.push<void>(AppRoutes.settingsCardTrader)),
          ),
        ),
      );
      return;
    }
    await context.push<void>(AppRoutes.listingsPublish(strategy));
  }

  Future<void> _export(SellPlan plan) async {
    final l10n = MarketplaceL10n.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _exporting = true);
    try {
      final export = await ref
          .read(listingPublisherProvider)
          .exportCardmarket(plan);
      final skipped = export.skipped > 0
          ? ' ${l10n.listingsExportSkipped(export.skipped)}'
          : '';
      if (export.file.rowCount == 0) {
        messenger.showSnackBar(
          SnackBar(content: Text('${l10n.listingsExportNothing}.$skipped')),
        );
        return;
      }
      await ref
          .read(fileSharerProvider)
          .share(export.file, subject: l10n.listingsExportSubject);
      await ref.read(listingPublisherProvider).recordCardmarketExport(export);
      messenger.showSnackBar(
        SnackBar(content: Text('${l10n.listingsExportDone}.$skipped')),
      );
    } on Object {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.listingsExportFailed)),
      );
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = MarketplaceL10n.of(context);
    final strategy = ref.watch(listingsStrategyProvider);
    final planValue = ref.watch(sellPlanProvider(strategy));
    final plan = planValue.value;
    final sales = ref.watch(unresolvedSalesProvider).value ?? const [];

    final hint = switch (strategy) {
      PricingStrategy.quick => l10n.listingsStrategyQuickHint,
      PricingStrategy.market => l10n.listingsStrategyMarketHint,
      PricingStrategy.max => l10n.listingsStrategyMaxHint,
    };

    final rows = <Widget>[];
    if (plan != null) {
      final hasBulk = plan.bulkLines.isNotEmpty;
      // Come nel mockup: prima le carte in vendita, poi le escluse.
      final lines = [
        ...plan.lines.where((l) => !l.excluded),
        ...plan.lines.where((l) => l.excluded),
      ];
      for (var i = 0; i < lines.length; i++) {
        final line = lines[i];
        rows.add(
          PlanLineRow(
            line: line,
            showImage: widget.showImages,
            divider: hasBulk || i < lines.length - 1,
            onTap: () => unawaited(
              context.push<void>(
                line.excluded
                    ? AppRoutes.inventoryItem(line.item.id)
                    : AppRoutes.price(line.item.id),
              ),
            ),
          ),
        );
      }
      if (hasBulk) {
        rows.add(
          AppListRow(
            leading: const BulkLotIcon(),
            title: l10n.listingsBulkLot,
            subtitle: l10n.listingsBulkLotSubtitle(
              plan.bulkCount,
              plan.bulkThreshold.format(),
            ),
            showChevron: true,
            divider: false,
            onTap: () => unawaited(context.push<void>(AppRoutes.listingsBulk)),
          ),
        );
      }
    }

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Expanded(
              child: RefreshIndicator(
                color: AppColors.accent,
                onRefresh: _syncOrders,
                child: ListView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.screen,
                  ),
                  children: [
                    const SizedBox(height: AppSpacing.xxxl),
                    ScreenTitle(
                      title: l10n.listingsTitle,
                      trailing: plan == null
                          ? null
                          : l10n.listingsReadyCount(plan.singlesCount),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    AppSegmentedControl<PricingStrategy>(
                      height: 52,
                      segments: [
                        for (final s in PricingStrategy.values)
                          AppSegment(
                            value: s,
                            label: context.l10n.pricingStrategy(s),
                          ),
                      ],
                      selected: strategy,
                      onChanged: (s) => unawaited(
                        ref.read(listingsStrategyProvider.notifier).select(s),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s),
                    Text(hint, style: AppTextStyles.caption),
                    if (sales.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.l),
                      _SalesToResolve(sales: sales),
                    ],
                    const SizedBox(height: AppSpacing.xs),
                    if (planValue.hasError && plan == null)
                      AsyncValueView<SellPlan>(
                        value: planValue,
                        data: (_) => const SizedBox.shrink(),
                        onRetry: () =>
                            ref.invalidate(sellPlanProvider(strategy)),
                      )
                    else if (plan == null)
                      const Padding(
                        padding: EdgeInsets.all(AppSpacing.xxl),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (rows.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.xxxl,
                        ),
                        child: Center(
                          child: Text(
                            l10n.listingsEmpty,
                            style: AppTextStyles.caption,
                          ),
                        ),
                      )
                    else
                      ...rows,
                    const SizedBox(height: AppSpacing.l),
                  ],
                ),
              ),
            ),
            _ListingsFooter(
              plan: plan,
              exporting: _exporting,
              onPublish: plan == null || plan.singlesCount == 0
                  ? null
                  : () => unawaited(_publish(strategy)),
              onExport: plan == null || plan.singlesCount == 0 || _exporting
                  ? null
                  : () => unawaited(_export(plan)),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Sol Ring venduta su CardTrader · Rimuovila da Cardmarket" con "Fatto".
class _SalesToResolve extends ConsumerWidget {
  const _SalesToResolve({required this.sales});

  final List<SaleEvent> sales;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = MarketplaceL10n.of(context);
    Marketplace other(Marketplace m) =>
        Marketplace.values.firstWhere((x) => x != m);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: l10n.listingsSalesTitle),
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
          child: Column(
            children: [
              for (var i = 0; i < sales.length; i++)
                AppListRow(
                  leading: const IconTile(icon: Icons.sell_outlined, size: 36),
                  title: l10n.saleSoldOn(
                    sales[i].cardName,
                    sales[i].marketplace.displayName,
                  ),
                  subtitle: l10n.saleRemoveFrom(
                    other(sales[i].marketplace).displayName,
                  ),
                  divider: i < sales.length - 1,
                  trailing: TextButton(
                    onPressed: () => unawaited(
                      ref
                          .read(salesRepositoryProvider)
                          .markResolved(sales[i].id),
                    ),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.accent,
                    ),
                    child: Text(l10n.listingsSaleResolve),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Totali e azioni in fondo alla schermata.
class _ListingsFooter extends StatelessWidget {
  const _ListingsFooter({
    required this.plan,
    required this.exporting,
    required this.onPublish,
    required this.onExport,
  });

  final SellPlan? plan;
  final bool exporting;
  final VoidCallback? onPublish;
  final VoidCallback? onExport;

  @override
  Widget build(BuildContext context) {
    final l10n = MarketplaceL10n.of(context);
    final total = plan?.total ?? Money.zero;
    final net = plan?.estimatedNet ?? Money.zero;
    return Container(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.divider)),
      ),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screen,
        AppSpacing.l,
        AppSpacing.screen,
        AppSpacing.xs,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.listingsTotal, style: AppTextStyles.caption),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      total.format(),
                      style: AppTextStyles.amount.copyWith(fontSize: 24),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(l10n.listingsEstimatedNet, style: AppTextStyles.caption),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    net.format(),
                    style: AppTextStyles.sectionTitle.copyWith(fontSize: 17),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.m),
          PrimaryButton(
            label: l10n.listingsPublishCardTrader,
            onPressed: onPublish,
          ),
          const SizedBox(height: AppSpacing.xs),
          AppTextButton(
            label: l10n.listingsExportCardmarket,
            icon: Icons.file_upload_outlined,
            onPressed: onExport,
          ),
        ],
      ),
    );
  }
}
