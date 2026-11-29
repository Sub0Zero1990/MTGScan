/// Normalizzazione dei nomi carta per confronti e ricerche:
/// minuscolo, senza accenti, punteggiatura ridotta a spazi singoli.
String normalizeCardName(String input) =>
    _foldAccents(input.toLowerCase())
        .replaceAll(RegExp(r"[’‘`']"), '')
        .replaceAll(RegExp(r'[^a-z0-9]+'), ' ')
        .trim();

/// Chiave per il matching per nome tra inventario, mazzi, IA e protezione
/// annunci. Regole:
/// - minuscolo, spazi normalizzati, accenti rimossi (`Lim-Dûl` = `Lim-Dul`);
/// - apostrofi tipografici equivalenti a `'` (`Urza’s` = `Urza's`);
/// - per le carte a più facce (`Fire // Ice`, `Delver of Secrets //
///   Insectile Aberration`) conta solo la **prima faccia**, perché le liste
///   MTGA/Moxfield spesso riportano solo quella mentre Scryfall usa il nome
///   completo.
String cardNameKey(String name) {
  var n = name.replaceAll(RegExp('[’‘`]'), "'");
  final faces = n.indexOf('//');
  if (faces >= 0) n = n.substring(0, faces);
  return _foldAccents(n.trim().toLowerCase()).replaceAll(RegExp(r'\s+'), ' ');
}

String _foldAccents(String lower) {
  const accents = {
    'à': 'a',
    'á': 'a',
    'â': 'a',
    'ä': 'a',
    'ã': 'a',
    'å': 'a',
    'è': 'e',
    'é': 'e',
    'ê': 'e',
    'ë': 'e',
    'ì': 'i',
    'í': 'i',
    'î': 'i',
    'ï': 'i',
    'ò': 'o',
    'ó': 'o',
    'ô': 'o',
    'ö': 'o',
    'õ': 'o',
    'ù': 'u',
    'ú': 'u',
    'û': 'u',
    'ü': 'u',
    'ç': 'c',
    'ñ': 'n',
    'ß': 'ss',
    'æ': 'ae',
    'œ': 'oe',
  };
  final buf = StringBuffer();
  for (final rune in lower.runes) {
    final ch = String.fromCharCode(rune);
    buf.write(accents[ch] ?? ch);
  }
  return buf.toString();
}
