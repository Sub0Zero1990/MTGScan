import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/features/pricing/application/pricing_rules.dart';

PriceSnapshot snap({int? low, int? trend, int? avg}) => PriceSnapshot(
  scryfallId: 'x',
  low: low == null ? null : Money(low),
  trend: trend == null ? null : Money(trend),
  avgRecent: avg == null ? null : Money(avg),
  fetchedAt: DateTime(2026),
);

void main() {
  const rules = PricingRules.defaults;

  group('strategie (default: −2% dal più basso, trend, +10%, passo 0,10)', () {
    final mockup = snap(low: 3600, trend: 3850, avg: 3780);

    test('Mercato = trend', () {
      expect(rules.suggest(mockup, PricingStrategy.market), const Money(3850));
    });

    test('Rapida: sotto il più basso, arrotondata per difetto', () {
      // 36,00 × 0,98 = 35,28 → 35,20.
      final quick = rules.suggest(mockup, PricingStrategy.quick)!;
      expect(quick, const Money(3520));
      expect(quick < mockup.low!, isTrue);
    });

    test('Massimo: sopra il trend, arrotondato half-up', () {
      // 38,50 × 1,10 = 42,35 → 42,40.
      expect(rules.suggest(mockup, PricingStrategy.max), const Money(4240));
    });

    test('Mercato arrotonda al passo: 38,47 → 38,50, 38,44 → 38,40', () {
      expect(
        rules.suggest(snap(trend: 3847), PricingStrategy.market),
        const Money(3850),
      );
      expect(
        rules.suggest(snap(trend: 3844), PricingStrategy.market),
        const Money(3840),
      );
    });

    test('senza più basso Rapida parte dal trend', () {
      expect(
        rules.suggest(snap(trend: 1000), PricingStrategy.quick),
        const Money(980),
      );
    });

    test('senza trend usa il riferimento (media, poi minimo)', () {
      expect(
        rules.suggest(snap(avg: 500), PricingStrategy.market),
        const Money(500),
      );
      expect(
        rules.suggest(snap(low: 200), PricingStrategy.market),
        const Money(200),
      );
    });

    test('nessun prezzo → null', () {
      for (final s in PricingStrategy.values) {
        expect(rules.suggest(snap(), s), isNull);
      }
    });
  });

  group('arrotondamenti', () {
    test('sotto 1 € si resta al centesimo', () {
      // 0,04 € con passo 0,10 non diventa 0.
      expect(
        rules.suggest(snap(trend: 4), PricingStrategy.market),
        const Money(4),
      );
      expect(
        rules.suggest(snap(low: 10, trend: 12), PricingStrategy.quick),
        const Money(9),
      );
    });

    test('per difetto sotto la soglia resta al centesimo', () {
      // 1,02 × 0,98 = 0,9996 → giù 0,99 (sotto soglia: niente passo).
      expect(
        rules.suggest(snap(low: 102, trend: 110), PricingStrategy.quick),
        const Money(99),
      );
    });

    test('passo configurabile (1,00 €) e passo 1 = nessun arrotondamento', () {
      const euro = PricingRules(roundingStepCents: 100);
      expect(
        euro.suggest(snap(trend: 3850), PricingStrategy.market),
        const Money(3900),
      );
      expect(
        euro.suggest(snap(low: 3600, trend: 3850), PricingStrategy.quick),
        const Money(3500),
      );
      const cents = PricingRules(roundingStepCents: 1);
      expect(
        cents.suggest(snap(low: 3600, trend: 3850), PricingStrategy.quick),
        const Money(3528),
      );
    });

    test('percentuali configurabili', () {
      const r = PricingRules(quickDiscountBp: 1000, maxMarkupBp: 2500);
      final s = snap(low: 1000, trend: 2000);
      expect(r.suggest(s, PricingStrategy.quick), const Money(900));
      expect(r.suggest(s, PricingStrategy.max), const Money(2500));
    });

    test('mai sotto 0,01 €', () {
      const r = PricingRules(quickDiscountBp: 9000);
      expect(
        r.suggest(snap(low: 1, trend: 1), PricingStrategy.quick),
        const Money(1),
      );
    });
  });

  group('JSON', () {
    test('andata e ritorno', () {
      const r = PricingRules(
        quickDiscountBp: 350,
        maxMarkupBp: 1500,
        roundingStepCents: 50,
        roundingFromCents: 200,
      );
      expect(PricingRules.fromJson(r.toJson()), r);
    });

    test('valori mancanti o non validi tornano ai default', () {
      expect(PricingRules.fromJson(const {}), PricingRules.defaults);
      expect(
        PricingRules.fromJson(const {
          'quickDiscountBp': -5,
          'maxMarkupBp': 'tanto',
          'roundingStepCents': 0,
        }),
        PricingRules.defaults,
      );
    });
  });
}
