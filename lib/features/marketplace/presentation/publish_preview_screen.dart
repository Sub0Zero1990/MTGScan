import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/di/providers.dart';
import '../../../core/domain/domain.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../application/listing_publisher.dart';
import '../application/stream_first.dart';
import '../l10n/generated/marketplace_l10n.dart';

/// Anteprima (dry-run) della pubblicazione su CardTrader: carte, avvisi e
/// payload esatto; poi pubblicazione con avanzamento ed esito per carta.
class PublishPreviewScreen extends ConsumerStatefulWidget {
  const PublishPreviewScreen({
    super.key,
    this.strategy = PricingStrategy.market,
  });

  final PricingStrategy strategy;

  @override
  ConsumerState<PublishPreviewScreen> createState() =>
      _PublishPreviewScreenState();
}

class _PreviewData {
  const _PreviewData(this.draft, this.preview);

  final PublishDraft draft;
  final ListingPreview preview;
}

class _PublishPreviewScreenState extends ConsumerState<PublishPreviewScreen> {
  late Future<_PreviewData> _data;
  bool _publishing = false;
  List<ListingResult>? _results;
  String? _error;

  @override
  void initState() {
    super.initState();
    _data = _load();
  }

  Future<_PreviewData> _load() async {
    final plan = await firstValue(
      ref.read(listingPlannerProvider).watchPlan(widget.strategy),
    );
    final publisher = ref.read(listingPublisherProvider);
    final draft = await publisher.draft(plan, Marketplace.cardtrader);
    final preview = await publisher.preview(draft.requests);
    return _PreviewData(draft, preview);
  }

  /// Unico punto che crea annunci su CardTrader: solo dopo il tocco
  /// esplicito su "Pubblica"; un secondo tocco mentre è in corso (o dopo)
  /// viene ignorato.
  Future<void> _publish(List<ListingRequest> requests) async {
    if (_publishing || _results != null) return;
    final l10n = MarketplaceL10n.of(context);
    setState(() {
      _publishing = true;
      _error = null;
    });
    try {
      final results = await ref
          .read(listingPublisherProvider)
          .publish(requests);
      if (mounted) setState(() => _results = results);
    } on Object {
      if (mounted) setState(() => _error = l10n.listingsPublishFailed);
    } finally {
      if (mounted) setState(() => _publishing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = MarketplaceL10n.of(context);
    return Scaffold(
      body: SafeArea(
        child: FutureBuilder<_PreviewData>(
          future: _data,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Column(
                children: [
                  DetailHeader(title: l10n.listingsPreviewTitle),
                  Expanded(
                    child: AsyncValueView<void>(
                      value: AsyncError<void>(
                        snapshot.error!,
                        snapshot.stackTrace ?? StackTrace.empty,
                      ),
                      data: (_) => const SizedBox.shrink(),
                      onRetry: () => setState(() => _data = _load()),
                    ),
                  ),
                ],
              );
            }
            final data = snapshot.data;
            if (data == null) {
              return Column(
                children: [
                  DetailHeader(title: l10n.listingsPreviewTitle),
                  const Expanded(
                    child: Center(child: CircularProgressIndicator()),
                  ),
                ],
              );
            }
            final results = _results;
            return results == null
                ? _buildPreview(context, data)
                : _buildResults(context, results);
          },
        ),
      ),
    );
  }

  Widget _buildPreview(BuildContext context, _PreviewData data) {
    final l10n = MarketplaceL10n.of(context);
    final draft = data.draft;
    final requests = draft.requests;
    final notes = <String>[
      if (draft.alreadyPublished > 0)
        l10n.listingsPreviewAlreadyPublished(draft.alreadyPublished),
      if (draft.bulkCopies > 0)
        l10n.listingsPreviewBulkExcluded(draft.bulkCopies),
      if (draft.notOnMarketplace > 0)
        l10n.listingsPreviewNotOnCardTrader(draft.notOnMarketplace),
    ];
    return Column(
      children: [
        DetailHeader(title: l10n.listingsPreviewTitle),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
            children: [
              Text(l10n.listingsPreviewBody, style: AppTextStyles.body),
              const SizedBox(height: AppSpacing.l),
              if (requests.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
                  child: Center(
                    child: Text(
                      l10n.listingsPreviewNothing,
                      style: AppTextStyles.caption,
                    ),
                  ),
                )
              else ...[
                SectionHeader(
                  title: l10n.listingsPreviewSummary(
                    requests.length,
                    draft.total.format(),
                  ),
                ),
                AppCard(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
                  child: Column(
                    children: [
                      for (var i = 0; i < requests.length; i++)
                        _RequestRow(
                          request: requests[i],
                          divider: i < requests.length - 1,
                        ),
                    ],
                  ),
                ),
              ],
              if (notes.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.l),
                InfoBanner(icon: Icons.info_outline, text: notes.join('\n')),
              ],
              if (data.preview.warnings.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.xl),
                SectionHeader(title: l10n.listingsPreviewWarnings),
                for (final w in data.preview.warnings)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.s),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.warning_amber_rounded,
                          size: 18,
                          color: AppColors.warning,
                        ),
                        const SizedBox(width: AppSpacing.s),
                        Expanded(child: Text(w, style: AppTextStyles.caption)),
                      ],
                    ),
                  ),
              ],
              if (requests.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.l),
                _PayloadTile(payload: data.preview.payload),
              ],
              if (_error != null) ...[
                const SizedBox(height: AppSpacing.l),
                Text(
                  _error!,
                  style: AppTextStyles.caption.copyWith(color: AppColors.error),
                ),
              ],
              const SizedBox(height: AppSpacing.l),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screen,
            AppSpacing.s,
            AppSpacing.screen,
            AppSpacing.l,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_publishing) ...[
                Text(l10n.listingsPublishing, style: AppTextStyles.caption),
                const SizedBox(height: AppSpacing.s),
              ],
              PrimaryButton(
                label: l10n.listingsPublishConfirm,
                loading: _publishing,
                onPressed: requests.isEmpty
                    ? null
                    : () => unawaited(_publish(requests)),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildResults(BuildContext context, List<ListingResult> results) {
    final l10n = MarketplaceL10n.of(context);
    final ok = results.where((r) => r.success).length;
    final pending = results
        .where((r) => ListingPublisher.statusFor(r) == ListingStatus.draft)
        .length;
    final failed = results.length - ok - pending;
    return Column(
      children: [
        DetailHeader(title: l10n.listingsPreviewTitle, showBack: false),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
            children: [
              if (ok > 0)
                Text(
                  l10n.listingsPublished(ok),
                  style: AppTextStyles.titleLarge,
                ),
              if (pending > 0) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  l10n.listingsPublishPending(pending),
                  style: AppTextStyles.sectionTitle.copyWith(
                    color: AppColors.warning,
                  ),
                ),
              ],
              if (failed > 0) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  l10n.listingsPublishErrors(failed),
                  style: AppTextStyles.sectionTitle.copyWith(
                    color: AppColors.error,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.l),
              AppCard(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
                child: Column(
                  children: [
                    for (var i = 0; i < results.length; i++)
                      _ResultRow(
                        result: results[i],
                        divider: i < results.length - 1,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screen,
            AppSpacing.s,
            AppSpacing.screen,
            AppSpacing.l,
          ),
          child: PrimaryButton(
            label: l10n.listingsPublishDone,
            onPressed: () => Navigator.of(context).maybePop(),
          ),
        ),
      ],
    );
  }
}

/// Esito di una carta: pubblicata (o già online), da verificare, fallita.
class _ResultRow extends StatelessWidget {
  const _ResultRow({required this.result, required this.divider});

  final ListingResult result;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final l10n = MarketplaceL10n.of(context);
    final status = ListingPublisher.statusFor(result);
    final (icon, color) = switch (status) {
      ListingStatus.published => (
        Icons.check_circle_outline,
        AppColors.success,
      ),
      ListingStatus.draft => (Icons.help_outline, AppColors.warning),
      _ => (Icons.error_outline, AppColors.error),
    };
    final request = result.request;
    return AppListRow(
      leading: Icon(icon, color: color),
      title: request.cardPrint.oracleName,
      titleSuffix: request.quantity > 1
          ? context.l10n.quantityTimes(request.quantity)
          : null,
      subtitle: result.success
          ? result.errorMessage ?? l10n.listingsResultOk
          : result.errorMessage,
      subtitleColor: result.success ? null : color,
      divider: divider,
      trailing: Text(request.price.format(), style: AppTextStyles.label),
    );
  }
}

class _RequestRow extends StatelessWidget {
  const _RequestRow({required this.request, required this.divider});

  final ListingRequest request;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final l10n = MarketplaceL10n.of(context);
    final base = l10n.listingsCardSubtitle(
      request.cardPrint.setLabel,
      request.language.shortLabel,
      request.condition.code,
    );
    return AppListRow(
      title: request.cardPrint.oracleName,
      titleSuffix: request.quantity > 1
          ? context.l10n.quantityTimes(request.quantity)
          : null,
      subtitle: request.foil ? l10n.listingsFoilSuffix(base) : base,
      divider: divider,
      trailing: Text(request.price.format(), style: AppTextStyles.label),
    );
  }
}

/// Payload JSON esatto, a scomparsa.
class _PayloadTile extends StatelessWidget {
  const _PayloadTile({required this.payload});

  final String payload;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: EdgeInsets.zero,
    child: Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        title: Text(
          MarketplaceL10n.of(context).listingsPreviewPayload,
          style: AppTextStyles.label,
        ),
        iconColor: AppColors.textSecondary,
        collapsedIconColor: AppColors.textSecondary,
        childrenPadding: const EdgeInsets.fromLTRB(
          AppSpacing.l,
          0,
          AppSpacing.l,
          AppSpacing.l,
        ),
        children: [
          SelectableText(
            payload,
            style: AppTextStyles.caption.copyWith(fontSize: 12),
          ),
        ],
      ),
    ),
  );
}
