/// Percentuale scritta dall'utente (`5`, `5,3`, `6.47`, `7 %`) → basis
/// point (`500`, `530`, `647`). Massimo due decimali; `null` se non valida.
int? parsePercentBp(String input) {
  final s = input.replaceAll('%', '').replaceAll(RegExp(r'\s'), '');
  final m = RegExp(r'^(\d{1,5})(?:[.,](\d{0,2}))?$').firstMatch(s);
  if (m == null) return null;
  final whole = int.parse(m[1]!);
  final frac = (m[2] ?? '').padRight(2, '0');
  return whole * 100 + int.parse(frac);
}

/// Basis point → percentuale in formato italiano senza zeri inutili:
/// `647` → `6,47`, `530` → `5,3`, `500` → `5`.
String formatPercentBp(int bp) {
  final sign = bp < 0 ? '-' : '';
  final abs = bp.abs();
  final whole = abs ~/ 100;
  var frac = (abs % 100).toString().padLeft(2, '0');
  frac = frac.replaceFirst(RegExp(r'0+$'), '');
  return frac.isEmpty ? '$sign$whole' : '$sign$whole,$frac';
}
