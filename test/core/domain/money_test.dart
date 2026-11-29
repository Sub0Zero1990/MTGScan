import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_scanner/core/domain/domain.dart';

void main() {
  group('Money', () {
    test('costruttori e uguaglianza', () {
      expect(const Money.euro(38, 50), const Money(3850));
      expect(const Money(3850).hashCode, const Money(3850).hashCode);
      expect(Money.zero.isZero, isTrue);
      expect(const Money(-1).isNegative, isTrue);
    });

    test('aritmetica in centesimi', () {
      const a = Money(3850);
      const b = Money(2490);
      expect(a + b, const Money(6340));
      expect(a - b, const Money(1360));
      expect(-a, const Money(-3850));
      expect(const Money(120) * 3, const Money(360));
      expect(Money.sum([a, b, const Money(360)]), const Money(6700));
      expect(Money.sum(const []), Money.zero);
      expect(a > b && b < a && a >= a && a <= a, isTrue);
      expect(a.max(b), a);
      expect(a.min(b), b);
    });

    test('format italiano', () {
      expect(const Money(3850).format(), '38,50 €');
      expect(const Money(18420).format(), '184,20 €');
      expect(const Money(85).format(), '0,85 €');
      expect(const Money(5).format(), '0,05 €');
      expect(const Money(123456789).format(), '1.234.567,89 €');
      expect(const Money(-120).format(), '-1,20 €');
      expect(const Money(3850).format(symbol: false), '38,50');
      expect(const Money(100000).toString(), '1.000,00 €');
    });

    test('parse', () {
      expect(Money.parse('38,50'), const Money(3850));
      expect(Money.parse('38.50'), const Money(3850));
      expect(Money.parse('38,5'), const Money(3850));
      expect(Money.parse('38'), const Money(3800));
      expect(Money.parse('38,50 €'), const Money(3850));
      expect(Money.parse('€ 3'), const Money(300));
      expect(Money.parse('1.234,50'), const Money(123450));
      expect(Money.parse('1,234.50'), const Money(123450));
      expect(Money.parse('1.234'), const Money(123400));
      expect(Money.parse('-0,85'), const Money(-85));
      expect(Money.parse(',99'), const Money(99));
      expect(Money.tryParse('abc'), isNull);
      expect(Money.tryParse(''), isNull);
      expect(Money.tryParse('1,234'), const Money(123400));
      expect(() => Money.parse('3,5055'), throwsFormatException);
      // Un solo separatore + 3 cifre = migliaia.
      expect(Money.parse('3,505'), const Money(350500));
      expect(Money.tryParse('1.2.3,4.5'), isNull);
    });

    test('round-trip format/parse', () {
      for (final cents in [0, 1, 9, 10, 99, 100, 3850, 123456, -4510]) {
        expect(Money.parse(Money(cents).format()), Money(cents));
      }
    });

    test('basis point e arrotondamenti', () {
      // 7% di 38,50 = 2,695 → 2,70 (half up)
      expect(const Money(3850).applyBasisPoints(700), const Money(270));
      expect(
        const Money(3850).applyBasisPoints(700, rounding: MoneyRounding.down),
        const Money(269),
      );
      expect(
        const Money(3850).applyBasisPoints(701, rounding: MoneyRounding.up),
        const Money(270),
      );
      // Negativi: half-up si allontana da zero.
      expect(const Money(-5).multiplyRatio(1, 2), const Money(-3));
      expect(
        const Money(-5).multiplyRatio(1, 2, rounding: MoneyRounding.down),
        const Money(-3),
      );
      expect(
        const Money(-5).multiplyRatio(1, 2, rounding: MoneyRounding.up),
        const Money(-2),
      );
      expect(const Money(1000).multiplyRatio(1, 3), const Money(333));
      expect(() => const Money(1).multiplyRatio(1, 0), throwsArgumentError);
    });

    test('roundToStep', () {
      expect(const Money(3847).roundToStep(10), const Money(3850));
      expect(const Money(3844).roundToStep(10), const Money(3840));
      expect(
        const Money(3841).roundToStep(10, rounding: MoneyRounding.up),
        const Money(3850),
      );
      expect(
        const Money(3849).roundToStep(50, rounding: MoneyRounding.down),
        const Money(3800),
      );
      expect(() => const Money(1).roundToStep(0), throwsArgumentError);
    });

    test('JSON come intero', () {
      expect(const Money(3850).toJson(), 3850);
      expect(Money.fromJson(3850), const Money(3850));
    });
  });
}
