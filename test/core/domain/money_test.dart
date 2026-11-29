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
      expect(() => Money.parse('3,5055'), throwsFormatException);
      expect(Money.tryParse('1.2.3,4.5'), isNull);
    });

    test('parse: niente errori ×1000 sui separatori', () {
      // La virgola da sola è sempre decimale: 3 decimali = errore, non 3505 €.
      expect(Money.tryParse('3,505'), isNull);
      expect(Money.tryParse('1,234'), isNull);
      // Il punto da solo con gruppi da 3 è il separatore delle migliaia…
      expect(Money.parse('1.234'), const Money(123400));
      expect(Money.parse('1.234.567'), const Money(123456700));
      // …ma non se la parte intera inizia con 0 (0.850 non è 850 €).
      expect(Money.tryParse('0.850'), isNull);
      expect(Money.parse('0.85'), const Money(85));
      expect(Money.parse('.5'), const Money(50));
      // Gruppi delle migliaia malformati.
      expect(Money.tryParse('12.34,50'), isNull);
      expect(Money.tryParse('1234.567,50'), isNull);
      expect(Money.tryParse('1.2.3'), isNull);
      expect(Money.tryParse('1,2,3'), isNull);
      expect(Money.parse('12.345.678,90 €'), const Money(1234567890));
    });

    test('parse: segni, spazi, valori limite', () {
      expect(Money.tryParse('-'), isNull);
      expect(Money.tryParse('+'), isNull);
      expect(Money.tryParse('€'), isNull);
      expect(Money.tryParse('   '), isNull);
      expect(Money.parse('+3'), const Money(300));
      expect(Money.parse(' 38 , 50 '), const Money(3850));
      expect(Money.parse('38,50\u00a0€'), const Money(3850));
      expect(Money.parse('38.50 EUR'), const Money(3850));
      expect(Money.parse('0'), Money.zero);
      expect(Money.parse('-0,05'), const Money(-5));
      expect(Money.tryParse('1e3'), isNull);
      expect(Money.tryParse('--1'), isNull);
      expect(Money.tryParse('38,-5'), isNull);
      // Overflow: più di 13 cifre intere rifiutate.
      expect(Money.tryParse('99999999999999'), isNull);
      expect(Money.parse('9999999999999'), const Money(999999999999900));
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

    test('format: valori limite e soglie dei separatori', () {
      expect(Money.zero.format(), '0,00 €');
      expect(const Money(-5).format(), '-0,05 €');
      expect(const Money(99999).format(), '999,99 €');
      expect(const Money(100000).format(symbol: false), '1.000,00');
      expect(const Money(-123456789).format(), '-1.234.567,89 €');
      expect(const Money(10).format(), '0,10 €');
    });

    test('Money.euro e confronto', () {
      expect(const Money.euro(0, 10), const Money(10));
      expect(const Money.euro(184, 20).format(), '184,20 €');
      final sorted = [const Money(3), const Money(-1), Money.zero]..sort();
      expect(sorted, [const Money(-1), Money.zero, const Money(3)]);
      expect(const Money(3) == const Money(3), isTrue);
      expect(const Money(3).isPositive, isTrue);
    });

    test('arrotondamenti half-up esatti a metà e con divisore negativo', () {
      // 5% di 38,50 = 1,925 → 1,93; 0,5 centesimi esatti salgono.
      expect(const Money(3850).applyBasisPoints(500), const Money(193));
      expect(const Money(1).multiplyRatio(1, 2), const Money(1));
      expect(const Money(1).multiplyRatio(1, 3), Money.zero);
      // Divisore negativo: il segno si sposta sul numeratore.
      expect(const Money(100).multiplyRatio(1, -3), const Money(-33));
      expect(
        const Money(100).multiplyRatio(1, -3, rounding: MoneyRounding.down),
        const Money(-34),
      );
      expect(
        const Money(100).multiplyRatio(1, -3, rounding: MoneyRounding.up),
        const Money(-33),
      );
      // Già multiplo: nessun cambiamento con qualsiasi modalità.
      for (final r in MoneyRounding.values) {
        expect(
          const Money(3850).roundToStep(10, rounding: r),
          const Money(3850),
        );
        expect(
          const Money(-3850).roundToStep(50, rounding: r),
          const Money(-3850),
        );
      }
      expect(const Money(-3845).roundToStep(10), const Money(-3850));
      expect(
        const Money(-3841).roundToStep(10, rounding: MoneyRounding.up),
        const Money(-3840),
      );
      expect(
        const Money(-3841).roundToStep(10, rounding: MoneyRounding.down),
        const Money(-3850),
      );
    });

    test('JSON come intero', () {
      expect(const Money(3850).toJson(), 3850);
      expect(Money.fromJson(3850), const Money(3850));
    });
  });
}
