import 'dart:convert';

import 'ai_exception.dart';

/// Carta proposta dall'IA, prima della validazione.
class RawCard {
  const RawCard(this.name, this.quantity);

  final String name;
  final int quantity;

  @override
  bool operator ==(Object other) =>
      other is RawCard && other.name == name && other.quantity == quantity;

  @override
  int get hashCode => Object.hash(name, quantity);

  @override
  String toString() => '$quantity $name';
}

/// Idea così come arriva dall'IA (nessun numero viene preso per buono).
class RawDeckIdea {
  const RawDeckIdea({
    required this.title,
    required this.commander,
    required this.theme,
    required this.tip,
    required this.cards,
  });

  final String title;
  final String? commander;
  final String theme;
  final String? tip;
  final List<RawCard> cards;
}

/// Interpreta la risposta dell'IA in modo tollerante: blocchi ```json,
/// testo prima/dopo, virgole finali, lista di idee al primo livello,
/// chiavi alternative (`name`/`card`, `qty`/`count`), carte come stringhe
/// (`"2 Lightning Bolt"`). Le idee senza titolo/carte vengono scartate.
/// Lancia [AiException] (`invalidResponse`) se non c'è JSON valido.
List<RawDeckIdea> parseDeckIdeasResponse(String content) {
  final decoded = decodeJsonLoosely(content);
  final list = switch (decoded) {
    final Map<String, Object?> m => _firstList(m),
    final List<Object?> l => l,
    _ => null,
  };
  if (list == null) {
    throw const AiException(AiErrorKind.invalidResponse, 'manca "ideas"');
  }
  return [
    for (final entry in list)
      if (entry is Map<String, Object?>) ?_idea(entry),
  ];
}

List<Object?>? _firstList(Map<String, Object?> m) {
  for (final key in const ['ideas', 'decks', 'deck_ideas', 'suggestions']) {
    final v = m[key];
    if (v is List<Object?>) return v;
  }
  // Una sola idea al primo livello.
  if (m['cards'] is List) return [m];
  return null;
}

RawDeckIdea? _idea(Map<String, Object?> m) {
  final commander = _string(m['commander'] ?? m['commander_name']);
  final title = _string(m['title'] ?? m['name']) ?? commander;
  final cards = <RawCard>[];
  final rawCards = m['cards'] ?? m['decklist'] ?? m['list'];
  if (rawCards is List) {
    for (final c in rawCards) {
      final card = _card(c);
      if (card != null) cards.add(card);
    }
  }
  if (title == null || cards.isEmpty) return null;
  return RawDeckIdea(
    title: title,
    commander: commander,
    theme: _string(m['theme'] ?? m['archetype']) ?? '',
    tip: _string(m['tip'] ?? m['note']),
    cards: cards,
  );
}

final RegExp _quantityPrefix = RegExp(r'^(\d{1,3})\s*[xX]?\s+(.+)$');

RawCard? _card(Object? c) {
  if (c is String) {
    final line = c.trim();
    final match = _quantityPrefix.firstMatch(line);
    if (match != null) {
      return RawCard(match.group(2)!.trim(), int.parse(match.group(1)!));
    }
    return line.isEmpty ? null : RawCard(line, 1);
  }
  if (c is Map<String, Object?>) {
    final name = _string(c['name'] ?? c['card'] ?? c['card_name']);
    if (name == null) return null;
    final q = c['quantity'] ?? c['qty'] ?? c['count'] ?? 1;
    final quantity = switch (q) {
      final num n => n.toInt(),
      final String s => int.tryParse(s.trim()) ?? 1,
      _ => 1,
    };
    return quantity <= 0 ? null : RawCard(name, quantity);
  }
  return null;
}

String? _string(Object? v) {
  if (v is! String) return null;
  final s = v.trim();
  return s.isEmpty ? null : s;
}

/// Estrae e decodifica il JSON da un testo (anche con prosa o fence).
Object? decodeJsonLoosely(String content) {
  var text = content.trim();
  if (text.isEmpty) {
    throw const AiException(AiErrorKind.invalidResponse, 'risposta vuota');
  }
  final fence = RegExp(r'```(?:json|JSON)?\s*([\s\S]*?)```').firstMatch(text);
  if (fence != null) text = fence.group(1)!.trim();
  final direct = _tryDecode(text);
  if (direct != null) return direct;
  final block = _balancedBlock(text);
  if (block != null) {
    final decoded =
        _tryDecode(block) ?? _tryDecode(_stripTrailingCommas(block));
    if (decoded != null) return decoded;
  }
  throw const AiException(AiErrorKind.invalidResponse, 'JSON non valido');
}

Object? _tryDecode(String s) {
  try {
    return jsonDecode(s);
  } on FormatException {
    return null;
  }
}

/// Primo blocco `{…}` o `[…]` bilanciato (rispettando le stringhe).
String? _balancedBlock(String text) {
  final start = text.indexOf(RegExp(r'[\[{]'));
  if (start < 0) return null;
  final stack = <String>[];
  var inString = false;
  var escaped = false;
  for (var i = start; i < text.length; i++) {
    final ch = text[i];
    if (inString) {
      if (escaped) {
        escaped = false;
      } else if (ch == r'\') {
        escaped = true;
      } else if (ch == '"') {
        inString = false;
      }
      continue;
    }
    switch (ch) {
      case '"':
        inString = true;
      case '{':
        stack.add('}');
      case '[':
        stack.add(']');
      case '}' || ']':
        if (stack.isEmpty || stack.removeLast() != ch) return null;
        if (stack.isEmpty) return text.substring(start, i + 1);
    }
  }
  return null;
}

/// Rimuove le virgole prima di `}`/`]` fuori dalle stringhe.
String _stripTrailingCommas(String s) {
  final out = StringBuffer();
  var inString = false;
  var escaped = false;
  for (var i = 0; i < s.length; i++) {
    final ch = s[i];
    if (inString) {
      out.write(ch);
      if (escaped) {
        escaped = false;
      } else if (ch == r'\') {
        escaped = true;
      } else if (ch == '"') {
        inString = false;
      }
      continue;
    }
    if (ch == '"') inString = true;
    if (ch == ',') {
      var j = i + 1;
      while (j < s.length && ' \n\r\t'.contains(s[j])) {
        j++;
      }
      if (j < s.length && (s[j] == '}' || s[j] == ']')) continue;
    }
    out.write(ch);
  }
  return out.toString();
}
