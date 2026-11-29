import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/features/pricing/application/fee_math.dart';

import '../../fakes/fakes.dart';

FeeTable table({
  int bp = 0,
  int fixed = 0,
  int min = 0,
  Marketplace m = Marketplace.cardtrader,
}) => FeeTable(
  fees: {
    m: MarketplaceFee(
      marketplace: m,
      percentBp: bp,
      fixed: Money(fixed),
      minFee: Money(min),
    ),
  },
);

void main() {
  group('estimateFee', () {
    test('FeeTable.defaults riproduce il mockup (38,50 → 35,40 / 36,05)', () {
      final ct = estimateFee(
        FeeTable.defaults,
        Marketplace.cardtrader,
        const Money(3850),
      );
      final cm = estimateFee(
        FeeTable.defaults,
        Marketplace.cardmarket,
        const Money(3850),
      );
      expect(ct.net, const Money(3540));
      expect(ct.fee, const Money(310));
      expect(cm.net, const Money(3605));
      expect(cm.fee, const Money(245));
    });

    test('tariffe pubbliche: 38,50 → CardTrader 36,01, Cardmarket 36,57', () {
      // CardTrader 6,47% = 2,49095 → 2,49; Cardmarket 5% = 1,925 → 1,93.
      final ct = estimateFee(
        kPublicFeeTable,
        Marketplace.cardtrader,
        const Money(3850),
      );
      final cm = estimateFee(
        kPublicFeeTable,
        Marketplace.cardmarket,
        const Money(3850),
      );
      expect(ct.fee, const Money(249));
      expect(ct.net, const Money(3601));
      expect(cm.fee, const Money(193));
      expect(cm.net, const Money(3657));
    });

    test('arrotonda la commissione half-up, poi sottrae', () {
      // 5% di 0,30 = 1,5 cent → 2; netto 28.
      expect(
        estimateFee(
          table(bp: 500),
          Marketplace.cardtrader,
          const Money(30),
        ).net,
        const Money(28),
      );
      // 5% di 0,29 = 1,45 cent → 1; netto 28.
      expect(
        estimateFee(
          table(bp: 500),
          Marketplace.cardtrader,
          const Money(29),
        ).net,
        const Money(28),
      );
      // 7% di 38,55 = 2,6985 → 2,70 (non 38,55 − 2,6985 = 35,8515 → 35,85).
      expect(
        estimateFee(
          table(bp: 700),
          Marketplace.cardtrader,
          const Money(3855),
        ).fee,
        const Money(270),
      );
    });

    test('quota fissa e minimo', () {
      final t = table(bp: 500, fixed: 10, min: 50);
      // 5% di 2,00 = 10 + 10 = 20 < minimo 50.
      final small = estimateFee(t, Marketplace.cardtrader, const Money(200));
      expect(small.fee, const Money(50));
      expect(small.net, const Money(150));
      // 5% di 20,00 = 100 + 10 = 110 > minimo.
      expect(
        estimateFee(t, Marketplace.cardtrader, const Money(2000)).fee,
        const Money(110),
      );
    });

    test(
      'il netto non è mai negativo e la commissione non supera il lordo',
      () {
        final e = estimateFee(
          FeeTable.defaults,
          Marketplace.cardtrader,
          const Money(10),
        );
        expect(e.net, Money.zero);
        expect(e.fee, const Money(10));
      },
    );

    test('lordo zero: commissione zero anche con quota fissa/minimo', () {
      final e = estimateFee(
        table(bp: 500, fixed: 40, min: 10),
        Marketplace.cardtrader,
        Money.zero,
      );
      expect(e.fee, Money.zero);
      expect(e.net, Money.zero);
    });

    test('marketplace assente dalla tabella: nessuna commissione', () {
      final e = estimateFee(
        table(bp: 500),
        Marketplace.cardmarket,
        const Money(1000),
      );
      expect(e.net, const Money(1000));
    });

    test(
      'stesso risultato del FakeFeeCalculator (specifica del contratto)',
      () {
        final fake = FakeFeeCalculator();
        for (final cents in [0, 1, 10, 29, 30, 99, 3850, 3855, 123456]) {
          for (final m in Marketplace.values) {
            for (final t in [FeeTable.defaults, kPublicFeeTable]) {
              expect(
                estimateFee(t, m, Money(cents)),
                fake.estimate(t, m, Money(cents)),
                reason: '$m $cents',
              );
            }
          }
        }
      },
    );
  });

  group('bestNetMarketplace', () {
    const both = [Marketplace.cardtrader, Marketplace.cardmarket];

    test('il mockup evidenzia Cardmarket', () {
      expect(
        bestNetMarketplace(FeeTable.defaults, both, const Money(3850)),
        Marketplace.cardmarket,
      );
    });

    test('nessuna evidenza con un solo marketplace o a pari merito', () {
      expect(
        bestNetMarketplace(FeeTable.defaults, [
          Marketplace.cardtrader,
        ], const Money(3850)),
        isNull,
      );
      expect(
        bestNetMarketplace(const FeeTable(fees: {}), both, const Money(3850)),
        isNull,
      );
    });
  });
}
