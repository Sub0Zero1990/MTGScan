import 'package:meta/meta.dart';

import '../../../core/domain/domain.dart';

/// Regole delle strategie di prezzo (Rapida / Mercato / Massimo) e degli
/// arrotondamenti. Modificabili nella schermata Commissioni, salvate come
/// JSON nella chiave `pricing.rules` di `SettingsStore`.
///
/// Calcolo ([suggest]), tutto in centesimi:
/// - **Rapida**: `più basso × (1 − quickDiscount)`, arrotondato **per
///   difetto** (deve restare sotto il più basso); senza "più basso" si parte
///   dal trend.
/// - **Mercato**: il trend (o il riferimento), arrotondato half-up.
/// - **Massimo**: `trend × (1 + maxMarkup)`, arrotondato half-up.
///
/// L'arrotondamento a [roundingStepCents] si applica solo da
/// [roundingFromCents] in su: le carte da pochi centesimi restano al
/// centesimo (con passo 0,10 € una carta da 0,04 € non deve diventare 0).
/// Il risultato è sempre almeno 0,01 €.
@immutable
class PricingRules {
  const PricingRules({
    this.quickDiscountBp = 200,
    this.maxMarkupBp = 1000,
    this.roundingStepCents = 10,
    this.roundingFromCents = 100,
  });

  /// Lettura tollerante del JSON salvato: campi mancanti o non validi
  /// tornano ai default.
  factory PricingRules.fromJson(Map<String, Object?> json) {
    const d = PricingRules();
    int read(String key, int fallback, {int min = 0, int max = 1000000}) {
      final v = json[key];
      return v is int && v >= min && v <= max ? v : fallback;
    }

    return PricingRules(
      quickDiscountBp: read('quickDiscountBp', d.quickDiscountBp, max: 9000),
      maxMarkupBp: read('maxMarkupBp', d.maxMarkupBp, max: 50000),
      roundingStepCents: read(
        'roundingStepCents',
        d.roundingStepCents,
        min: 1,
        max: 10000,
      ),
      roundingFromCents: read('roundingFromCents', d.roundingFromCents),
    );
  }

  static const PricingRules defaults = PricingRules();

  /// Passi di arrotondamento proposti nelle impostazioni.
  static const List<int> roundingSteps = [1, 5, 10, 50, 100];

  /// Sconto di Rapida rispetto al più basso, in basis point (200 = 2%).
  final int quickDiscountBp;

  /// Ricarico di Massimo rispetto al trend, in basis point (1000 = 10%).
  final int maxMarkupBp;

  /// Passo di arrotondamento in centesimi (10 = 0,10 €).
  final int roundingStepCents;

  /// Sotto questa soglia si arrotonda al centesimo.
  final int roundingFromCents;

  Map<String, Object?> toJson() => {
    'quickDiscountBp': quickDiscountBp,
    'maxMarkupBp': maxMarkupBp,
    'roundingStepCents': roundingStepCents,
    'roundingFromCents': roundingFromCents,
  };

  PricingRules copyWith({
    int? quickDiscountBp,
    int? maxMarkupBp,
    int? roundingStepCents,
    int? roundingFromCents,
  }) => PricingRules(
    quickDiscountBp: quickDiscountBp ?? this.quickDiscountBp,
    maxMarkupBp: maxMarkupBp ?? this.maxMarkupBp,
    roundingStepCents: roundingStepCents ?? this.roundingStepCents,
    roundingFromCents: roundingFromCents ?? this.roundingFromCents,
  );

  /// Prezzo suggerito per [strategy]; `null` se lo snapshot non ha prezzi.
  Money? suggest(PriceSnapshot snapshot, PricingStrategy strategy) {
    final trend = snapshot.trend ?? snapshot.reference;
    if (trend == null) return null;
    final result = switch (strategy) {
      PricingStrategy.quick => round(
        (snapshot.low ?? trend).applyBasisPoints(
          10000 - quickDiscountBp,
          rounding: MoneyRounding.down,
        ),
        MoneyRounding.down,
      ),
      PricingStrategy.market => round(trend, MoneyRounding.halfUp),
      PricingStrategy.max => round(
        trend.applyBasisPoints(10000 + maxMarkupBp),
        MoneyRounding.halfUp,
      ),
    };
    return result.max(const Money(1));
  }

  /// Arrotonda [price] al passo configurato (vedi [roundingFromCents]).
  Money round(Money price, MoneyRounding mode) {
    if (roundingStepCents <= 1 || price.cents < roundingFromCents) return price;
    final rounded = price.roundToStep(roundingStepCents, rounding: mode);
    // Per difetto sotto la soglia: meglio restare al centesimo.
    return rounded.cents < roundingFromCents ? price : rounded;
  }

  @override
  bool operator ==(Object other) =>
      other is PricingRules &&
      other.quickDiscountBp == quickDiscountBp &&
      other.maxMarkupBp == maxMarkupBp &&
      other.roundingStepCents == roundingStepCents &&
      other.roundingFromCents == roundingFromCents;

  @override
  int get hashCode => Object.hash(
    quickDiscountBp,
    maxMarkupBp,
    roundingStepCents,
    roundingFromCents,
  );

  @override
  String toString() => 'PricingRules(${toJson()})';
}
