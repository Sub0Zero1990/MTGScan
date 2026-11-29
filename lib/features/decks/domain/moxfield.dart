import '../../../core/domain/domain.dart';

/// Link e JSON di Moxfield (API **non ufficiale**, vedi `docs/decks.md`).
abstract final class Moxfield {
  static final RegExp _deckUrl = RegExp(
    r'^(?:https?://)?(?:www\.)?moxfield\.com/decks/([A-Za-z0-9_\-]+)'
    r'(?:[/?#].*)?$',
    caseSensitive: false,
  );

  /// `publicId` del mazzo da un link (`https://www.moxfield.com/decks/abc`,
  /// anche senza schema/`www`, con `/primer`, query o frammento).
  static String? publicIdOf(String text) =>
      _deckUrl.firstMatch(text.trim())?.group(1);

  /// Endpoint JSON (v3) usato dal sito web.
  static Uri apiUri(String publicId) =>
      Uri.parse('https://api2.moxfield.com/v3/decks/all/$publicId');

  /// Link pubblico canonico.
  static String deckUrl(String publicId) =>
      'https://www.moxfield.com/decks/$publicId';

  static DeckFormat? formatOf(String? value) => switch (value?.toLowerCase()) {
    'commander' || 'edh' => DeckFormat.commander,
    'modern' => DeckFormat.modern,
    'standard' => DeckFormat.standard,
    'pioneer' => DeckFormat.pioneer,
    'legacy' => DeckFormat.legacy,
    'vintage' => DeckFormat.vintage,
    'pauper' => DeckFormat.pauper,
    'brawl' ||
    'historicbrawl' ||
    'standardbrawl' ||
    'historic brawl' => DeckFormat.brawl,
    null || '' => null,
    _ => DeckFormat.other,
  };

  static DeckSection? _sectionOfBoard(String board) =>
      switch (board.toLowerCase()) {
        'commanders' || 'commander' => DeckSection.commander,
        'mainboard' || 'main' => DeckSection.mainboard,
        'sideboard' => DeckSection.sideboard,
        // Il compagno sta fuori dal mazzo: come MTGA lo mettiamo nel side.
        'companions' || 'companion' => DeckSection.sideboard,
        'maybeboard' || 'considering' => DeckSection.maybeboard,
        // tokens, attractions, stickers, signatureSpells, …: ignorate.
        _ => null,
      };

  /// Converte la risposta JSON del mazzo in [DeckImportResult].
  ///
  /// Supporta la forma v3 (`boards.{mainboard,commanders,…}.cards.{id}`
  /// con `quantity`, `finish`, `card{name,scryfall_id,set,cn}`) e, per
  /// tolleranza, la vecchia v2 (`mainboard`, `commanders`… al primo
  /// livello, mappe nome → `{quantity, isFoil, card}`).
  /// Lancia [FormatException] se il JSON non ha la forma attesa.
  static DeckImportResult parseDeckJson(
    Map<String, dynamic> json, {
    required String publicId,
  }) {
    final boards = <String, Map<String, dynamic>>{};
    final v3 = json['boards'];
    if (v3 is Map<String, dynamic>) {
      for (final MapEntry(:key, :value) in v3.entries) {
        if (value is Map<String, dynamic> &&
            value['cards'] is Map<String, dynamic>) {
          boards[key] = value['cards'] as Map<String, dynamic>;
        }
      }
    } else {
      for (final key in const [
        'commanders',
        'mainboard',
        'sideboard',
        'companions',
        'maybeboard',
      ]) {
        final value = json[key];
        if (value is Map<String, dynamic>) boards[key] = value;
      }
    }
    if (boards.isEmpty) {
      throw const FormatException('Risposta Moxfield senza carte');
    }

    final entries = <DeckEntryDraft>[];
    for (final MapEntry(key: board, value: cards) in boards.entries) {
      final section = _sectionOfBoard(board);
      if (section == null) continue;
      for (final MapEntry(key: cardKey, value: raw) in cards.entries) {
        if (raw is! Map<String, dynamic>) continue;
        final card = raw['card'];
        final cardMap = card is Map<String, dynamic>
            ? card
            : const <String, dynamic>{};
        final name = _str(cardMap['name']) ?? cardKey;
        final q = raw['quantity'];
        final qty = q is num ? q.toInt() : 1;
        if (qty <= 0 || name.trim().isEmpty) continue;
        final finish = _str(raw['finish'])?.toLowerCase();
        entries.add(
          DeckEntryDraft(
            cardName: name.trim(),
            quantity: qty,
            section: section,
            scryfallId: _str(cardMap['scryfall_id']),
            setCode: _str(cardMap['set'])?.toLowerCase(),
            collectorNumber: _str(cardMap['cn']),
            foil:
                finish == 'foil' || finish == 'etched' || raw['isFoil'] == true,
          ),
        );
      }
    }
    // Ordine stabile: comandanti, poi mainboard, side, maybe; per nome.
    entries.sort((a, b) {
      final s = a.section.index.compareTo(b.section.index);
      return s != 0 ? s : a.cardName.compareTo(b.cardName);
    });
    return DeckImportResult(
      name: _str(json['name'])?.trim(),
      format: formatOf(_str(json['format'])),
      entries: entries,
      source: DeckSource.moxfield,
      sourceUrl: deckUrl(publicId),
    );
  }

  static String? _str(Object? v) => v is String && v.isNotEmpty ? v : null;
}
