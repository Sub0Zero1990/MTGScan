import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/domain.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../application/fee_math.dart';
import '../application/fee_settings_providers.dart';
import '../application/pricing_format.dart';
import '../application/pricing_rules.dart';
import '../l10n/generated/pricing_l10n.dart';

/// Impostazioni › Commissioni: tabella commissioni per marketplace,
/// moltiplicatori per condizione, strategie di prezzo e arrotondamento.
/// Tutto modificabile; "Salva" scrive tabella (`FeeCalculator.saveTable`),
/// moltiplicatori (`PriceService.saveConditionMultipliers`) e regole
/// (`pricing.rules`).
class FeeSettingsScreen extends ConsumerWidget {
  const FeeSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(feeSettingsDataProvider);
    return Scaffold(
      body: SafeArea(
        child: AsyncValueView<FeeSettingsData>(
          value: async,
          onRetry: () => ref.invalidate(feeSettingsDataProvider),
          data: (data) => _FeeSettingsForm(initial: data),
        ),
      ),
    );
  }
}

/// Esempio di incasso usato per mostrare il netto sotto ogni marketplace.
const Money _exampleGross = Money(1000);

/// Limiti dei campi commissione: oltre sono quasi certamente errori di
/// battitura (es. `500` invece di `5,00`).
const int _maxFeePercentBp = 5000;
const Money _maxFeeAmount = Money(10000);

class _FeeSettingsForm extends ConsumerStatefulWidget {
  const _FeeSettingsForm({required this.initial});

  final FeeSettingsData initial;

  @override
  ConsumerState<_FeeSettingsForm> createState() => _FeeSettingsFormState();
}

class _FeeSettingsFormState extends ConsumerState<_FeeSettingsForm> {
  final Map<
    Marketplace,
    ({
      TextEditingController percent,
      TextEditingController fixed,
      TextEditingController minimum,
    })
  >
  _fees = {};
  final Map<Condition, TextEditingController> _multipliers = {};
  final TextEditingController _quick = TextEditingController();
  final TextEditingController _max = TextEditingController();
  int _step = PricingRules.defaults.roundingStepCents;
  int _roundingFrom = PricingRules.defaults.roundingFromCents;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    for (final m in Marketplace.values) {
      _fees[m] = (
        percent: TextEditingController(),
        fixed: TextEditingController(),
        minimum: TextEditingController(),
      );
    }
    for (final c in Condition.values) {
      _multipliers[c] = TextEditingController();
    }
    _fill(widget.initial);
  }

  @override
  void dispose() {
    for (final f in _fees.values) {
      f.percent.dispose();
      f.fixed.dispose();
      f.minimum.dispose();
    }
    for (final c in _multipliers.values) {
      c.dispose();
    }
    _quick.dispose();
    _max.dispose();
    super.dispose();
  }

  void _fill(FeeSettingsData data) {
    for (final m in Marketplace.values) {
      final fee = data.fees.of(m);
      final c = _fees[m]!;
      c.percent.text = formatPercentBp(fee.percentBp);
      c.fixed.text = fee.fixed.format(symbol: false);
      c.minimum.text = fee.minFee.format(symbol: false);
    }
    for (final c in Condition.values) {
      _multipliers[c]!.text = formatPercentBp(data.multipliers.of(c));
    }
    _quick.text = formatPercentBp(data.rules.quickDiscountBp);
    _max.text = formatPercentBp(data.rules.maxMarkupBp);
    _step = data.rules.roundingStepCents;
    _roundingFrom = data.rules.roundingFromCents;
  }

  // --- Lettura e validazione dei campi ------------------------------------

  static int? _percent(TextEditingController c, {int max = 10000}) {
    final bp = parsePercentBp(c.text);
    return bp != null && bp <= max ? bp : null;
  }

  static Money? _money(TextEditingController c) {
    if (c.text.trim().isEmpty) return Money.zero;
    final m = Money.tryParse(c.text);
    return m != null && !m.isNegative && m <= _maxFeeAmount ? m : null;
  }

  MarketplaceFee? _feeOf(Marketplace m) {
    final c = _fees[m]!;
    final percent = _percent(c.percent, max: _maxFeePercentBp);
    final fixed = _money(c.fixed);
    final minimum = _money(c.minimum);
    if (percent == null || fixed == null || minimum == null) return null;
    return MarketplaceFee(
      marketplace: m,
      percentBp: percent,
      fixed: fixed,
      minFee: minimum,
    );
  }

  /// `null` se almeno un campo non è valido.
  FeeSettingsData? _collect() {
    final fees = <Marketplace, MarketplaceFee>{};
    for (final m in Marketplace.values) {
      final fee = _feeOf(m);
      if (fee == null) return null;
      fees[m] = fee;
    }
    final multipliers = <Condition, int>{};
    for (final c in Condition.values) {
      final bp = _percent(_multipliers[c]!);
      if (bp == null) return null;
      multipliers[c] = bp;
    }
    final quick = _percent(_quick, max: 9000);
    final max = _percent(_max, max: 50000);
    if (quick == null || max == null) return null;
    return FeeSettingsData(
      fees: FeeTable(fees: fees),
      multipliers: ConditionMultipliers(basisPoints: multipliers),
      rules: PricingRules(
        quickDiscountBp: quick,
        maxMarkupBp: max,
        roundingStepCents: _step,
        roundingFromCents: _roundingFrom,
      ),
    );
  }

  void _restoreDefaults() => setState(
    () => _fill(
      const FeeSettingsData(
        fees: kPublicFeeTable,
        multipliers: ConditionMultipliers(),
        rules: PricingRules.defaults,
      ),
    ),
  );

  Future<void> _save() async {
    final l10n = PricingL10n.of(context);
    final messenger = ScaffoldMessenger.maybeOf(context);
    final data = _collect();
    if (data == null) {
      messenger?.showSnackBar(SnackBar(content: Text(l10n.feesFixErrors)));
      return;
    }
    setState(() => _saving = true);
    final error = context.l10n.errorGeneric;
    try {
      await saveFeeSettings(ref, data);
      messenger?.showSnackBar(SnackBar(content: Text(l10n.feesSaved)));
    } on Object {
      messenger?.showSnackBar(SnackBar(content: Text(error)));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = PricingL10n.of(context);
    final core = context.l10n;
    void changed(String _) => setState(() {});

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screen,
              0,
              AppSpacing.screen,
              AppSpacing.xxl,
            ),
            children: [
              const Align(
                alignment: Alignment.centerLeft,
                child: DetailBackRow(),
              ),
              Text(l10n.feesTitle, style: AppTextStyles.screenTitle),
              const SizedBox(height: AppSpacing.s),
              Text(
                l10n.feesIntro,
                style: AppTextStyles.caption.copyWith(height: 1.45),
              ),
              const SizedBox(height: AppSpacing.xxl),
              for (final m in Marketplace.values) ...[
                SectionHeader(title: m.displayName),
                _Group(
                  footer: _example(m, l10n),
                  children: [
                    _NumberField(
                      key: ValueKey('fee-${m.name}-percent'),
                      label: l10n.feesPercent,
                      controller: _fees[m]!.percent,
                      suffix: '%',
                      valid:
                          _percent(_fees[m]!.percent, max: _maxFeePercentBp) !=
                          null,
                      onChanged: changed,
                    ),
                    _NumberField(
                      key: ValueKey('fee-${m.name}-fixed'),
                      label: l10n.feesFixed,
                      controller: _fees[m]!.fixed,
                      suffix: '€',
                      valid: _money(_fees[m]!.fixed) != null,
                      onChanged: changed,
                    ),
                    _NumberField(
                      key: ValueKey('fee-${m.name}-minimum'),
                      label: l10n.feesMinimum,
                      controller: _fees[m]!.minimum,
                      suffix: '€',
                      valid: _money(_fees[m]!.minimum) != null,
                      onChanged: changed,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xxl),
              ],
              SectionHeader(title: l10n.feesConditionMultipliers),
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.s),
                child: Text(
                  l10n.feesMultipliersHint,
                  style: AppTextStyles.caption,
                ),
              ),
              _Group(
                children: [
                  for (final c in Condition.values)
                    _NumberField(
                      key: ValueKey('multiplier-${c.code}'),
                      label: '${c.code} · ${core.condition(c)}',
                      controller: _multipliers[c]!,
                      suffix: '%',
                      valid: _percent(_multipliers[c]!) != null,
                      onChanged: changed,
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.xxl),
              SectionHeader(title: l10n.feesStrategies),
              _Group(
                children: [
                  _NumberField(
                    key: const ValueKey('rules-quick'),
                    label: l10n.feesQuickDiscount,
                    controller: _quick,
                    suffix: '%',
                    valid: _percent(_quick, max: 9000) != null,
                    onChanged: changed,
                  ),
                  _NumberField(
                    key: const ValueKey('rules-max'),
                    label: l10n.feesMaxMarkup,
                    controller: _max,
                    suffix: '%',
                    valid: _percent(_max, max: 50000) != null,
                    onChanged: changed,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xxl),
              SectionHeader(title: l10n.feesRounding),
              AppSegmentedControl<int>(
                segments: [
                  for (final step in PricingRules.roundingSteps)
                    AppSegment(
                      value: step,
                      label: Money(step).format(symbol: false),
                    ),
                ],
                selected: _step,
                onChanged: (s) => setState(() => _step = s),
              ),
              const SizedBox(height: AppSpacing.s),
              Text(l10n.feesRoundingHint, style: AppTextStyles.caption),
              const SizedBox(height: AppSpacing.l),
              Center(
                child: AppTextButton(
                  label: l10n.feesRestoreDefaults,
                  icon: Icons.restart_alt,
                  onPressed: _restoreDefaults,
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
            label: l10n.feesSave,
            loading: _saving,
            onPressed: () => unawaited(_save()),
          ),
        ),
      ],
    );
  }

  Widget _example(Marketplace m, PricingL10n l10n) {
    final fee = _feeOf(m);
    final text = fee == null
        ? l10n.feesInvalidValue
        : l10n.feesExample(
            _exampleGross.format(),
            estimateFee(
              FeeTable(fees: {m: fee}),
              m,
              _exampleGross,
            ).net.format(),
          );
    return Text(
      text,
      style: AppTextStyles.caption.copyWith(
        color: fee == null ? AppColors.error : AppColors.textSecondary,
      ),
    );
  }
}

/// Card con righe separate e piè di pagina opzionale.
class _Group extends StatelessWidget {
  const _Group({required this.children, this.footer});

  final List<Widget> children;
  final Widget? footer;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: EdgeInsets.zero,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, child) in children.indexed)
          DecoratedBox(
            decoration: BoxDecoration(
              border: i < children.length - 1 || footer != null
                  ? const Border(bottom: BorderSide(color: AppColors.divider))
                  : null,
            ),
            child: child,
          ),
        if (footer != null)
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.l,
              vertical: AppSpacing.m,
            ),
            child: footer,
          ),
      ],
    ),
  );
}

/// Riga etichetta + campo numerico compatto allineato a destra.
class _NumberField extends StatelessWidget {
  const _NumberField({
    super.key,
    required this.label,
    required this.controller,
    required this.suffix,
    required this.valid,
    required this.onChanged,
  });

  final String label;
  final TextEditingController controller;
  final String suffix;
  final bool valid;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.s),
      borderSide: valid
          ? BorderSide.none
          : const BorderSide(color: AppColors.error, width: 1.5),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.l,
        vertical: AppSpacing.s,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.label,
            ),
          ),
          const SizedBox(width: AppSpacing.m),
          SizedBox(
            width: 112,
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              textAlign: TextAlign.end,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                LengthLimitingTextInputFormatter(8),
              ],
              cursorColor: AppColors.accent,
              style: AppTextStyles.label.copyWith(fontWeight: FontWeight.w600),
              decoration: InputDecoration(
                isDense: true,
                filled: true,
                fillColor: AppColors.surfaceRaised,
                suffixText: suffix,
                suffixStyle: AppTextStyles.caption,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.m,
                  vertical: AppSpacing.s + 2,
                ),
                border: border,
                enabledBorder: border,
                focusedBorder: border.copyWith(
                  borderSide: BorderSide(
                    color: valid ? AppColors.accent : AppColors.error,
                    width: 1.5,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
