import 'dart:convert';

import 'package:drift/drift.dart';

import '../domain/domain.dart';

/// Money <-> INTEGER (centesimi).
class MoneyConverter extends TypeConverter<Money, int> {
  const MoneyConverter();

  @override
  Money fromSql(int fromDb) => Money(fromDb);

  @override
  int toSql(Money value) => value.cents;
}

/// Colori <-> TEXT `"WUG"`.
class MtgColorsConverter extends TypeConverter<List<MtgColor>, String> {
  const MtgColorsConverter();

  @override
  List<MtgColor> fromSql(String fromDb) => MtgColor.parseSymbols(fromDb);

  @override
  String toSql(List<MtgColor> value) => MtgColor.toSymbols(value);
}

/// Set di marketplace <-> TEXT `"cardtrader,cardmarket"`.
class MarketplaceSetConverter extends TypeConverter<Set<Marketplace>, String> {
  const MarketplaceSetConverter();

  @override
  Set<Marketplace> fromSql(String fromDb) => fromDb
      .split(',')
      .where((s) => s.isNotEmpty)
      .map((s) => Marketplace.values.byName(s))
      .toSet();

  @override
  String toSql(Set<Marketplace> value) =>
      (value.map((m) => m.name).toList()..sort()).join(',');
}

/// Lista di stringhe <-> TEXT JSON.
class StringListConverter extends TypeConverter<List<String>, String> {
  const StringListConverter();

  @override
  List<String> fromSql(String fromDb) =>
      (jsonDecode(fromDb) as List<Object?>).cast<String>();

  @override
  String toSql(List<String> value) => jsonEncode(value);
}

/// Mappa stringa→stringa <-> TEXT JSON (legalities).
class StringMapConverter extends TypeConverter<Map<String, String>, String> {
  const StringMapConverter();

  @override
  Map<String, String> fromSql(String fromDb) =>
      (jsonDecode(fromDb) as Map<String, Object?>).cast<String, String>();

  @override
  String toSql(Map<String, String> value) => jsonEncode(value);
}
