import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/domain.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../application/marketplace_ui_providers.dart';
import '../l10n/generated/marketplace_l10n.dart';
import 'widgets/plan_rows.dart';

/// Lotto bulk: carte sotto soglia (o scansionate in modalità Lotto) che si
/// vendono insieme, con il valore complessivo.
class BulkLotScreen extends ConsumerWidget {
  const BulkLotScreen({super.key, this.showImages = true});

  final bool showImages;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = MarketplaceL10n.of(context);
    final strategy = ref.watch(listingsStrategyProvider);
    final planValue = ref.watch(sellPlanProvider(strategy));
    return Scaffold(
      body: SafeArea(
        child: AsyncValueView<SellPlan>(
          value: planValue,
          onRetry: () => ref.invalidate(sellPlanProvider(strategy)),
          data: (plan) {
            final lines = plan.bulkLines;
            final value = Money.sum(lines.map((l) => l.total));
            return Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.screen,
                    ),
                    children: [
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: DetailBackRow(),
                      ),
                      Text(
                        l10n.listingsBulkLot,
                        style: AppTextStyles.screenTitle,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        l10n.listingsBulkLotSubtitle(
                          plan.bulkCount,
                          plan.bulkThreshold.format(),
                        ),
                        style: AppTextStyles.caption.copyWith(fontSize: 14),
                      ),
                      const SizedBox(height: AppSpacing.l),
                      InfoBanner(
                        icon: Icons.info_outline,
                        text: l10n.listingsBulkLotInfo(
                          plan.bulkThreshold.format(),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s),
                      if (lines.isEmpty)
                        Padding(
                          padding: const EdgeInsets.all(AppSpacing.xxl),
                          child: Center(
                            child: Text(
                              l10n.listingsBulkLotEmpty,
                              style: AppTextStyles.caption,
                            ),
                          ),
                        ),
                      for (var i = 0; i < lines.length; i++)
                        PlanLineRow(
                          line: lines[i],
                          showImage: showImages,
                          divider: i < lines.length - 1,
                          onTap: () => unawaited(
                            context.push<void>(
                              AppRoutes.price(lines[i].item.id),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Container(
                  decoration: const BoxDecoration(
                    border: Border(top: BorderSide(color: AppColors.divider)),
                  ),
                  padding: const EdgeInsets.all(AppSpacing.screen),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.listingsBulkLotValue,
                          style: AppTextStyles.caption,
                        ),
                      ),
                      Text(
                        value.format(),
                        style: AppTextStyles.amount.copyWith(fontSize: 24),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
