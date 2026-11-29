import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/di/providers.dart';
import '../../../core/domain/domain.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../application/fee_math.dart';
import '../application/price_screen_providers.dart';
import '../l10n/generated/pricing_l10n.dart';

/// Schermata Prezzo (mockup p. 7): prezzo personalizzato di una riga
/// d'inventario, riferimenti di mercato, marketplace su cui venderla con il
/// netto stimato. "Salva prezzo" scrive `askingPrice` e `sellOn` della riga
/// con `InventoryRepository.updateItem`.
class PriceScreen extends ConsumerStatefulWidget {
  const PriceScreen({super.key, required this.itemId});

  /// Riga d'inventario di cui impostare il prezzo.
  final int itemId;

  @override
  ConsumerState<PriceScreen> createState() => _PriceScreenState();
}

class _PriceScreenState extends ConsumerState<PriceScreen> {
  final TextEditingController _price = TextEditingController();
  Set<Marketplace> _sellOn = const {};
  bool _initialized = false;
  bool _saving = false;

  @override
  void dispose() {
    _price.dispose();
    super.dispose();
  }

  Money? get _parsedPrice {
    final m = Money.tryParse(_price.text);
    return m != null && m.isPositive ? m : null;
  }

  void _init(PriceScreenData data) {
    if (_initialized) return;
    _initialized = true;
    _price.text = data.initialPrice?.format(symbol: false) ?? '';
    _sellOn = {...data.item.sellOn};
  }

  void _usePrice(Money price) {
    setState(() {
      _price.text = price.format(symbol: false);
      _price.selection = TextSelection.collapsed(offset: _price.text.length);
    });
  }

  Future<void> _save(InventoryItem item) async {
    final price = _parsedPrice;
    if (price == null) return;
    setState(() => _saving = true);
    final messenger = ScaffoldMessenger.maybeOf(context);
    final navigator = Navigator.of(context);
    final saved = PricingL10n.of(context).priceSaved;
    try {
      await ref
          .read(inventoryRepositoryProvider)
          .updateItem(item.copyWith(askingPrice: price, sellOn: _sellOn));
      messenger?.showSnackBar(SnackBar(content: Text(saved)));
      await navigator.maybePop();
    } on Object {
      if (mounted) {
        messenger?.showSnackBar(
          SnackBar(content: Text(context.l10n.errorGeneric)),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(priceScreenDataProvider(widget.itemId));
    final l10n = PricingL10n.of(context);
    return Scaffold(
      body: AsyncValueView<PriceScreenData?>(
        value: async,
        onRetry: () => ref.invalidate(priceScreenDataProvider(widget.itemId)),
        data: (data) {
          if (data == null) {
            return Column(
              children: [
                _Header(title: l10n.priceTitle),
                Expanded(
                  child: Center(
                    child: Text(
                      l10n.priceItemNotFound,
                      style: AppTextStyles.body,
                    ),
                  ),
                ),
              ],
            );
          }
          _init(data);
          return _content(context, data);
        },
      ),
    );
  }

  Widget _content(BuildContext context, PriceScreenData data) {
    final l10n = PricingL10n.of(context);
    final price = _parsedPrice;
    final snapshot = data.snapshot;
    final fees = ref.read(feeCalculatorProvider);
    final best = price == null
        ? null
        : bestNetMarketplace(data.fees, _sellOn, price);

    return Column(
      children: [
        _Header(title: l10n.priceTitle, item: data.item),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screen,
              AppSpacing.l,
              AppSpacing.screen,
              AppSpacing.xxl,
            ),
            children: [
              _PriceCard(
                controller: _price,
                price: price,
                trend: snapshot.trend ?? snapshot.reference,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: AppSpacing.xxl),
              SectionHeader(title: l10n.priceTapReference),
              _References(
                snapshot: snapshot,
                selected: price,
                onSelected: _usePrice,
              ),
              const SizedBox(height: AppSpacing.xxl),
              SectionHeader(title: l10n.priceWhereToSell),
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (final (i, m) in Marketplace.values.indexed)
                      _MarketplaceRow(
                        marketplace: m,
                        enabled: _sellOn.contains(m),
                        net: price == null
                            ? null
                            : fees.estimate(data.fees, m, price).net,
                        best: best == m,
                        divider: i < Marketplace.values.length - 1,
                        onChanged: (on) => setState(
                          () => _sellOn = on
                              ? {..._sellOn, m}
                              : ({..._sellOn}..remove(m)),
                        ),
                      ),
                  ],
                ),
              ),
              if (_sellOn.isEmpty) ...[
                const SizedBox(height: AppSpacing.s),
                Text(l10n.priceNoMarketplace, style: AppTextStyles.caption),
              ] else if (data.item.quantity == 1 && _sellOn.length > 1) ...[
                const SizedBox(height: AppSpacing.m),
                Text(
                  l10n.priceSingleCopyHint,
                  style: AppTextStyles.caption.copyWith(height: 1.45),
                ),
              ],
            ],
          ),
        ),
        SafeArea(
          top: false,
          minimum: const EdgeInsets.only(bottom: AppSpacing.xxxl),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
            child: PrimaryButton(
              label: l10n.priceSave,
              loading: _saving,
              onPressed: price == null
                  ? null
                  : () => unawaited(_save(data.item)),
            ),
          ),
        ),
      ],
    );
  }
}

/// Intestazione sfumata con indietro, titolo e carta.
class _Header extends StatelessWidget {
  const _Header({required this.title, this.item});

  final String title;
  final InventoryItem? item;

  @override
  Widget build(BuildContext context) {
    final item = this.item;
    return Container(
      width: double.infinity,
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
              const SizedBox(height: AppSpacing.l),
              DetailHeader(title: title),
              if (item != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screen,
                    AppSpacing.s,
                    AppSpacing.screen,
                    0,
                  ),
                  child: _CardSummary(item: item),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CardSummary extends StatelessWidget {
  const _CardSummary({required this.item});

  final InventoryItem item;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = item.cardPrint;
    final subtitle = [
      p.setName,
      l10n.collectorNumber(p.collectorNumber),
      item.language.shortLabel,
      item.condition.code,
      if (item.foil) l10n.foil,
    ].join(' · ');
    return Row(
      children: [
        CardThumbnail(cardPrint: p, width: AppSizes.thumbnailMedium),
        const SizedBox(width: AppSpacing.m),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                p.displayName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.titleLarge,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.rowSubtitle.copyWith(fontSize: 14),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// "Il tuo prezzo": importo grande modificabile e posizione rispetto al
/// mercato.
class _PriceCard extends StatelessWidget {
  const _PriceCard({
    required this.controller,
    required this.price,
    required this.trend,
    required this.onChanged,
  });

  final TextEditingController controller;
  final Money? price;
  final Money? trend;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = PricingL10n.of(context);
    final price = this.price;
    final position = price == null ? null : marketPosition(price, trend);
    final (hint, color) = switch (position) {
      _ when price == null && trend == null && controller.text.isEmpty => (
        l10n.priceNoData,
        AppColors.textSecondary,
      ),
      _ when price == null => (l10n.priceInvalid, AppColors.error),
      MarketPosition.aligned => (l10n.priceAlignedToMarket, AppColors.accent),
      MarketPosition.above => (l10n.priceAboveMarket, AppColors.textSecondary),
      MarketPosition.below => (l10n.priceBelowMarket, AppColors.textSecondary),
      null => (l10n.priceNoData, AppColors.textSecondary),
    };
    return AppCard(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.xl,
        AppSpacing.xl,
        AppSpacing.xl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.priceYourPrice,
            style: AppTextStyles.caption.copyWith(fontSize: 14),
          ),
          const SizedBox(height: AppSpacing.s),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              IntrinsicWidth(
                child: TextField(
                  controller: controller,
                  onChanged: onChanged,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                    LengthLimitingTextInputFormatter(10),
                  ],
                  cursorColor: AppColors.accent,
                  style: AppTextStyles.amountHero,
                  decoration: InputDecoration.collapsed(
                    hintText: '0,00',
                    hintStyle: AppTextStyles.amountHero.copyWith(
                      color: AppColors.textTertiary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.l),
              Text(
                '€',
                style: AppTextStyles.amountHero.copyWith(
                  fontSize: 28,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s),
          Text(
            hint,
            style: AppTextStyles.caption.copyWith(fontSize: 14, color: color),
          ),
        ],
      ),
    );
  }
}

/// Riferimenti di mercato toccabili: Più basso / Trend / Media recente.
class _References extends StatelessWidget {
  const _References({
    required this.snapshot,
    required this.selected,
    required this.onSelected,
  });

  final PriceSnapshot snapshot;
  final Money? selected;
  final ValueChanged<Money> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = PricingL10n.of(context);
    final refs = [
      (l10n.priceLowest, snapshot.low),
      (l10n.priceTrend, snapshot.trend),
      (l10n.priceRecentAverage, snapshot.avgRecent),
    ];
    return Row(
      children: [
        for (final (i, (label, value)) in refs.indexed) ...[
          if (i > 0) const SizedBox(width: AppSpacing.s),
          Expanded(
            child: _ReferenceTile(
              label: label,
              value: value,
              selected: value != null && value == selected,
              onTap: value == null ? null : () => onSelected(value),
            ),
          ),
        ],
      ],
    );
  }
}

class _ReferenceTile extends StatelessWidget {
  const _ReferenceTile({
    required this.label,
    required this.value,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final Money? value;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: onTap != null,
    selected: selected,
    child: AppCard(
      onTap: onTap,
      borderRadius: AppRadius.tile,
      borderColor: selected ? AppColors.accent : null,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.m,
      ),
      child: Column(
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.caption.copyWith(fontSize: 14),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            value?.format() ?? '—',
            maxLines: 1,
            style: AppTextStyles.amount.copyWith(fontSize: 18),
          ),
        ],
      ),
    ),
  );
}

/// Riga "Dove la vendi": marketplace, netto stimato e interruttore.
class _MarketplaceRow extends StatelessWidget {
  const _MarketplaceRow({
    required this.marketplace,
    required this.enabled,
    required this.net,
    required this.best,
    required this.divider,
    required this.onChanged,
  });

  final Marketplace marketplace;
  final bool enabled;
  final Money? net;
  final bool best;
  final bool divider;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = PricingL10n.of(context);
    final net = this.net;
    var subtitle = l10n.priceEstimatedNet(net?.format() ?? '—');
    if (best) subtitle = '$subtitle · ${l10n.priceBestNet}';
    return AppListRow(
      title: marketplace.displayName,
      subtitle: subtitle,
      subtitleColor: best ? AppColors.accent : null,
      divider: divider,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.l,
        vertical: AppSpacing.m,
      ),
      onTap: () => onChanged(!enabled),
      trailing: Switch(value: enabled, onChanged: onChanged),
    );
  }
}
