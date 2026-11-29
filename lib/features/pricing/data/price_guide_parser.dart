import 'dart:convert';

import 'price_guide_entry.dart';

/// Parser **in streaming** del price guide Cardmarket
/// (`price_guide_1.json`, ~27 MB, ~130.000 prodotti):
///
/// ```json
/// {"version":1,"createdAt":"2026-11-29T02:46:32+0100",
///  "priceGuides":[{"idProduct":1,"idCategory":1,"avg":0.07,…},…]}
/// ```
///
/// Non decodifica mai l'intero documento: scorre i caratteri tenendo conto
/// di profondità e stringhe, isola ogni oggetto di `priceGuides` e decodifica
/// solo quello (pochi centinaia di byte). I membri scalari di primo livello
/// (`version`, `createdAt`) vengono letti al volo. Un documento troncato
/// (download interrotto) fa fallire lo stream con [FormatException].
///
/// Un'istanza va usata per un solo documento.
class PriceGuideStreamParser {
  /// Versione del formato (`version`), se presente.
  int? version;

  /// Data di generazione del file (`createdAt`, es. `2026-11-29T02:46:32+0100`).
  String? createdAtRaw;

  /// Prodotti letti finora (inclusi quelli scartati da [parse]).
  int entriesSeen = 0;

  int _depth = 0;
  bool _inString = false;
  bool _escape = false;
  bool _done = false;

  /// Dentro l'array `priceGuides`.
  bool _inGuides = false;

  /// Testo del membro di primo livello in lettura (`"key":value`), escluso
  /// `priceGuides`.
  final StringBuffer _member = StringBuffer();

  /// Parte di un elemento di `priceGuides` iniziato in un chunk precedente.
  final StringBuffer _pendingElement = StringBuffer();
  bool _inElement = false;

  static final RegExp _guidesKey = RegExp(r'^\s*"priceGuides"\s*:\s*$');

  /// `createdAt` interpretato (gestisce l'offset `+0100` senza i due punti).
  DateTime? get createdAt {
    final raw = createdAtRaw;
    if (raw == null) return null;
    final fixed = raw.replaceFirstMapped(
      RegExp(r'([+-]\d{2})(\d{2})$'),
      (m) => '${m[1]}:${m[2]}',
    );
    return DateTime.tryParse(fixed);
  }

  /// Decodifica i [chunks] (testo) ed emette i prodotti di ogni chunk.
  Stream<List<PriceGuideEntry>> parse(Stream<String> chunks) async* {
    await for (final chunk in chunks) {
      final out = <PriceGuideEntry>[];
      _consume(chunk, out);
      if (out.isNotEmpty) yield out;
    }
    _finish();
  }

  /// Come [parse] su byte UTF-8 (es. il corpo di una risposta HTTP).
  Stream<List<PriceGuideEntry>> parseBytes(Stream<List<int>> bytes) =>
      parse(utf8.decoder.bind(bytes));

  /// Documento intero già in memoria (test, fixture).
  List<PriceGuideEntry> parseString(String json) {
    final out = <PriceGuideEntry>[];
    _consume(json, out);
    _finish();
    return out;
  }

  void _finish() {
    if (_depth != 0 || _inString || !_done) {
      throw const FormatException('Price guide incompleto o non valido');
    }
  }

  void _consume(String chunk, List<PriceGuideEntry> out) {
    var elementStart = _inElement ? 0 : -1;
    for (var i = 0; i < chunk.length; i++) {
      final c = chunk.codeUnitAt(i);
      if (_done) {
        if (!_isWhitespace(c)) {
          throw const FormatException('Dati dopo la fine del price guide');
        }
        continue;
      }
      final capturingMember = _depth >= 1 && !_inGuides;

      if (_inString) {
        if (_escape) {
          _escape = false;
        } else if (c == _backslash) {
          _escape = true;
        } else if (c == _quote) {
          _inString = false;
        }
        if (capturingMember) _member.writeCharCode(c);
        continue;
      }

      switch (c) {
        case _quote:
          _inString = true;
          if (capturingMember) _member.writeCharCode(c);
        case _openBrace || _openBracket:
          if (_depth == 0) {
            if (c != _openBrace) {
              throw const FormatException('Il price guide non è un oggetto');
            }
            _depth = 1;
            continue;
          }
          if (_depth == 1 &&
              c == _openBracket &&
              _guidesKey.hasMatch(_member.toString())) {
            _inGuides = true;
            _member.clear();
            _depth = 2;
            continue;
          }
          _depth++;
          if (_inGuides && _depth == 3) {
            _inElement = true;
            elementStart = i;
          } else if (capturingMember) {
            _member.writeCharCode(c);
          }
        case _closeBrace || _closeBracket:
          _depth--;
          if (_depth < 0) {
            throw const FormatException('Parentesi non bilanciate');
          }
          if (_inGuides) {
            if (_depth == 2 && _inElement) {
              _pendingElement.write(chunk.substring(elementStart, i + 1));
              _emit(_pendingElement.toString(), out);
              _pendingElement.clear();
              _inElement = false;
              elementStart = -1;
            } else if (_depth == 1) {
              // Fine di `priceGuides`.
              _inGuides = false;
            }
          } else if (_depth == 0) {
            _flushMember();
            _done = true;
          } else {
            _member.writeCharCode(c);
          }
        case _comma when _depth == 1 && !_inGuides:
          _flushMember();
        default:
          if (capturingMember) _member.writeCharCode(c);
      }
    }
    if (_inElement && elementStart >= 0) {
      _pendingElement.write(chunk.substring(elementStart));
    }
  }

  void _emit(String elementJson, List<PriceGuideEntry> out) {
    final decoded = jsonDecode(elementJson);
    if (decoded is! Map<String, Object?>) return;
    entriesSeen++;
    final entry = PriceGuideEntry.fromJson(decoded);
    if (entry != null) out.add(entry);
  }

  void _flushMember() {
    final text = _member.toString().trim();
    _member.clear();
    if (text.isEmpty) return;
    final Object? decoded;
    try {
      decoded = jsonDecode('{$text}');
    } on FormatException {
      return;
    }
    if (decoded is! Map<String, Object?>) return;
    final v = decoded['version'];
    if (v is int) version = v;
    final created = decoded['createdAt'];
    if (created is String) createdAtRaw = created;
  }

  static bool _isWhitespace(int c) =>
      c == 0x20 || c == 0x0A || c == 0x0D || c == 0x09;

  static const int _quote = 0x22;
  static const int _backslash = 0x5C;
  static const int _openBrace = 0x7B;
  static const int _closeBrace = 0x7D;
  static const int _openBracket = 0x5B;
  static const int _closeBracket = 0x5D;
  static const int _comma = 0x2C;
}
