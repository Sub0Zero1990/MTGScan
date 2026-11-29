import '../../../../core/domain/domain.dart';
import 'scryfall_client.dart';

/// Conversione degli oggetti Scryfall (`card`, `set`) nei modelli di dominio.
abstract final class ScryfallMapper {
  /// Oggetto `card` → [CardPrint].
  ///
  /// Restituisce `null` per oggetti che non sono carte o per lingue non
  /// gestite da [CardLanguage] (es. `ph`, `he`, `la`, `grc`).
  ///
  /// Carte a più facce (`transform`, `modal_dfc`, …): immagini, colori, costo
  /// e nome stampato vengono dalle `card_faces` quando mancano al livello
  /// principale (verificato su ISD 51 Delver of Secrets in EN e IT).
  static CardPrint? cardPrint(JsonMap json) {
    if (json['object'] != 'card') return null;
    final lang = CardLanguage.tryFromCode(json['lang'] as String?);
    final id = json['id'] as String?;
    final name = json['name'] as String?;
    if (lang == null || id == null || name == null) return null;

    final faces = [
      for (final f in json['card_faces'] as List<Object?>? ?? const [])
        if (f is Map) f.cast<String, Object?>(),
    ];
    final images =
        _map(json['image_uris']) ??
        (faces.isEmpty ? null : _map(faces.first['image_uris']));
    final prices = _map(json['prices']) ?? const {};
    final finishes = [
      for (final f in json['finishes'] as List<Object?>? ?? const [])
        if (f is String) f,
    ];

    return CardPrint(
      scryfallId: id,
      oracleId:
          json['oracle_id'] as String? ??
          (faces.isEmpty ? null : faces.first['oracle_id'] as String?),
      oracleName: name,
      printedName: _printedName(json, faces, name),
      setCode: (json['set'] as String? ?? '').toLowerCase(),
      setName: json['set_name'] as String? ?? '',
      collectorNumber: json['collector_number'] as String? ?? '',
      lang: lang,
      rarity: Rarity.fromScryfall(json['rarity'] as String?),
      colors: _colors(json['colors']) ?? _faceColors(faces),
      colorIdentity: _colors(json['color_identity']) ?? const [],
      typeLine: json['type_line'] as String? ?? _joinFaces(faces, 'type_line'),
      manaCost: _nonEmpty(json['mana_cost']) ?? _joinFaces(faces, 'mana_cost'),
      cmc: (json['cmc'] as num?)?.toDouble() ?? 0,
      cardmarketId: (json['cardmarket_id'] as num?)?.toInt(),
      gameChanger: json['game_changer'] as bool? ?? false,
      imageSmall: images?['small'] as String?,
      imageNormal: images?['normal'] as String?,
      imageArtCrop: images?['art_crop'] as String?,
      priceEur: parseEur(prices['eur']),
      priceEurFoil: parseEur(prices['eur_foil']),
      hasNonFoil: finishes.isEmpty
          ? json['nonfoil'] as bool? ?? true
          : finishes.contains('nonfoil'),
      hasFoil: finishes.isEmpty
          ? json['foil'] as bool? ?? false
          : finishes.contains('foil') || finishes.contains('etched'),
      legalities: {
        for (final e in (_map(json['legalities']) ?? const {}).entries)
          if (e.value is String) e.key: e.value! as String,
      },
      releasedAt: _date(json['released_at']),
    );
  }

  /// Oggetto `set` → [MtgSet].
  static MtgSet? set(JsonMap json) {
    final code = json['code'] as String?;
    final name = json['name'] as String?;
    if (json['object'] != 'set' || code == null || name == null) return null;
    return MtgSet(
      code: code.toLowerCase(),
      name: name,
      releasedAt: _date(json['released_at']),
      iconSvgUri: json['icon_svg_uri'] as String?,
      cardCount: (json['card_count'] as num?)?.toInt() ?? 0,
    );
  }

  /// Prezzo Scryfall (stringa decimale con il punto, es. `"38.5"`,
  /// `"4.34"`) → [Money] senza passare da `double`. `null` se assente o non
  /// valido.
  static Money? parseEur(Object? value) {
    if (value is num) return Money((value * 100).round());
    if (value is! String) return null;
    final match = RegExp(r'^\s*(\d+)(?:\.(\d{1,2})\d*)?\s*$').firstMatch(value);
    if (match == null) return null;
    final units = int.parse(match.group(1)!);
    final frac = (match.group(2) ?? '0').padRight(2, '0');
    return Money(units * 100 + int.parse(frac));
  }

  static String? _printedName(
    JsonMap json,
    List<JsonMap> faces,
    String oracleName,
  ) {
    var printed = _nonEmpty(json['printed_name']);
    if (printed == null && faces.isNotEmpty) {
      final faceNames = [
        for (final f in faces) _nonEmpty(f['printed_name']) ?? f['name'],
      ];
      if (faces.any((f) => _nonEmpty(f['printed_name']) != null)) {
        printed = faceNames.whereType<String>().join(' // ');
      }
    }
    return printed == oracleName ? null : printed;
  }

  static List<MtgColor>? _colors(Object? value) {
    if (value is! List) return null;
    return MtgColor.parseSymbols(value.whereType<String>().join());
  }

  static List<MtgColor> _faceColors(List<JsonMap> faces) =>
      MtgColor.parseSymbols(
        faces
            .map((f) => _colors(f['colors']) ?? const <MtgColor>[])
            .expand((c) => c)
            .map((c) => c.symbol)
            .join(),
      );

  static String? _joinFaces(List<JsonMap> faces, String key) {
    final values = [for (final f in faces) ?_nonEmpty(f[key])];
    return values.isEmpty ? null : values.join(' // ');
  }

  static String? _nonEmpty(Object? value) =>
      value is String && value.trim().isNotEmpty ? value : null;

  static Map<String, Object?>? _map(Object? value) =>
      value is Map ? value.cast<String, Object?>() : null;

  static DateTime? _date(Object? value) {
    if (value is! String) return null;
    final parsed = DateTime.tryParse(value);
    return parsed == null
        ? null
        : DateTime.utc(parsed.year, parsed.month, parsed.day);
  }
}
