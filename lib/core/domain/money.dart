import 'package:meta/meta.dart';

/// Modalità di arrotondamento per le operazioni su [Money].
enum MoneyRounding {
  /// Al centesimo più vicino; a metà si allontana da zero (0,5 → 1).
  halfUp,

  /// Sempre verso +infinito.
  up,

  /// Sempre verso -infinito.
  down,
}

/// Importo in euro rappresentato come **intero in centesimi**.
///
/// Regola di progetto: nessun `double` per i soldi. Percentuali e
/// moltiplicatori si esprimono in *basis point* (10000 = 100%).
@immutable
class Money implements Comparable<Money> {
  const Money(this.cents);

  /// Costruisce da euro e centesimi: `Money.euro(38, 50)` → 38,50 €.
  const Money.euro(int euros, [int cents = 0]) : cents = euros * 100 + cents;

  /// JSON: un intero (centesimi).
  factory Money.fromJson(int json) => Money(json);

  /// Interpreta stringhe come `38,50`, `38.50`, `1.234,50 €`, `€ 3`, `-0,85`.
  ///
  /// Se sono presenti sia `.` sia `,` l'ultimo dei due è il separatore
  /// decimale. Un solo separatore seguito da esattamente 3 cifre è trattato
  /// come separatore delle migliaia (`1.234` → 1234,00 €).
  /// Lancia [FormatException] se il testo non è un importo valido.
  factory Money.parse(String input) {
    var s = input.replaceAll('€', '').replaceAll('EUR', '').trim();
    s = s.replaceAll(RegExp(r'\s'), '');
    if (s.isEmpty) throw FormatException('Importo vuoto', input);
    var negative = false;
    if (s.startsWith('-')) {
      negative = true;
      s = s.substring(1);
    } else if (s.startsWith('+')) {
      s = s.substring(1);
    }
    final lastDot = s.lastIndexOf('.');
    final lastComma = s.lastIndexOf(',');
    String intPart;
    String fracPart;
    if (lastDot >= 0 && lastComma >= 0) {
      final decimalSep = lastDot > lastComma ? '.' : ',';
      final thousandSep = decimalSep == '.' ? ',' : '.';
      s = s.replaceAll(thousandSep, '');
      final i = s.lastIndexOf(decimalSep);
      intPart = s.substring(0, i);
      fracPart = s.substring(i + 1);
    } else if (lastDot >= 0 || lastComma >= 0) {
      final sep = lastDot >= 0 ? '.' : ',';
      final parts = s.split(sep);
      if (parts.length > 2 || (parts.length == 2 && parts[1].length == 3)) {
        // Solo separatori delle migliaia.
        intPart = parts.join();
        fracPart = '';
      } else {
        intPart = parts[0];
        fracPart = parts[1];
      }
    } else {
      intPart = s;
      fracPart = '';
    }
    if (intPart.isEmpty) intPart = '0';
    if (!RegExp(r'^\d+$').hasMatch(intPart) ||
        !RegExp(r'^\d{0,2}$').hasMatch(fracPart)) {
      throw FormatException('Importo non valido', input);
    }
    final cents =
        int.parse(intPart) * 100 + int.parse(fracPart.padRight(2, '0'));
    return Money(negative ? -cents : cents);
  }

  /// Come [Money.parse] ma restituisce `null` se il testo non è valido.
  static Money? tryParse(String input) {
    try {
      return Money.parse(input);
    } on FormatException {
      return null;
    }
  }

  static const Money zero = Money(0);

  /// Somma di una sequenza di importi.
  static Money sum(Iterable<Money> values) =>
      values.fold(zero, (acc, m) => acc + m);

  final int cents;

  int toJson() => cents;

  bool get isZero => cents == 0;
  bool get isNegative => cents < 0;
  bool get isPositive => cents > 0;

  Money operator +(Money other) => Money(cents + other.cents);
  Money operator -(Money other) => Money(cents - other.cents);
  Money operator -() => Money(-cents);

  /// Moltiplica per una quantità intera.
  Money operator *(int quantity) => Money(cents * quantity);

  bool operator <(Money other) => cents < other.cents;
  bool operator <=(Money other) => cents <= other.cents;
  bool operator >(Money other) => cents > other.cents;
  bool operator >=(Money other) => cents >= other.cents;

  /// Moltiplica per `numerator / denominator` con arrotondamento intero.
  Money multiplyRatio(
    int numerator,
    int denominator, {
    MoneyRounding rounding = MoneyRounding.halfUp,
  }) {
    if (denominator == 0) throw ArgumentError.value(denominator, 'denominator');
    return Money(_divRound(cents * numerator, denominator, rounding));
  }

  /// Applica una percentuale in basis point (10000 = 100%, 750 = 7,5%).
  Money applyBasisPoints(
    int basisPoints, {
    MoneyRounding rounding = MoneyRounding.halfUp,
  }) => multiplyRatio(basisPoints, 10000, rounding: rounding);

  /// Arrotonda a multipli di [stepCents] (es. 10 → 0,10 €).
  Money roundToStep(
    int stepCents, {
    MoneyRounding rounding = MoneyRounding.halfUp,
  }) {
    if (stepCents <= 0) throw ArgumentError.value(stepCents, 'stepCents');
    return Money(_divRound(cents, stepCents, rounding) * stepCents);
  }

  Money max(Money other) => cents >= other.cents ? this : other;
  Money min(Money other) => cents <= other.cents ? this : other;

  /// Formato italiano: `38,50 €`, `1.234,50 €`, `-0,85 €`.
  ///
  /// Usa uno spazio normale prima di `€` (semplifica i `find.text` nei test).
  String format({bool symbol = true}) {
    final abs = cents.abs();
    final euros = abs ~/ 100;
    final rest = (abs % 100).toString().padLeft(2, '0');
    final grouped = _groupThousands(euros.toString());
    final sign = cents < 0 ? '-' : '';
    return symbol ? '$sign$grouped,$rest €' : '$sign$grouped,$rest';
  }

  @override
  int compareTo(Money other) => cents.compareTo(other.cents);

  @override
  bool operator ==(Object other) => other is Money && other.cents == cents;

  @override
  int get hashCode => cents.hashCode;

  @override
  String toString() => format();

  static String _groupThousands(String digits) {
    final buf = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buf.write('.');
      buf.write(digits[i]);
    }
    return buf.toString();
  }

  static int _divRound(int value, int divisor, MoneyRounding rounding) {
    var n = value;
    var d = divisor;
    if (d < 0) {
      n = -n;
      d = -d;
    }
    switch (rounding) {
      case MoneyRounding.down:
        // Divisione intera con floor (in Dart `%` è sempre >= 0 se d > 0).
        return (n - n % d) ~/ d;
      case MoneyRounding.up:
        return -((-n - (-n) % d) ~/ d);
      case MoneyRounding.halfUp:
        final q = n.abs() ~/ d;
        final r = n.abs() % d;
        final rounded = r * 2 >= d ? q + 1 : q;
        return n < 0 ? -rounded : rounded;
    }
  }
}
