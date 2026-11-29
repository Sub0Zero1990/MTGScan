import 'dart:convert';
import 'dart:ui' show Locale;

import 'package:dio/dio.dart';

import '../../../core/contracts/contracts.dart';
import '../../../core/domain/domain.dart';
import '../domain/deck_text_parser.dart';
import '../domain/moxfield.dart';
import '../l10n/generated/decks_l10n.dart';

/// [DeckImporter] reale: parser testuale tollerante + link Moxfield
/// best-effort (API non ufficiale, spesso bloccata da Cloudflare).
class TextDeckImporter implements DeckImporter {
  TextDeckImporter({
    required this.dio,
    DecksL10n? l10n,
    this.parser = const DeckTextParser(),
  }) : _l10n = l10n ?? lookupDecksL10n(const Locale('it'));

  final Dio dio;
  final DecksL10n _l10n;
  final DeckTextParser parser;

  /// User-Agent dichiarato (nessun dato personale).
  static const String userAgent = 'MTGScanner/0.1';

  @override
  DeckImportResult parseText(String text) => parser.parse(text);

  @override
  bool isSupportedUrl(String text) => Moxfield.publicIdOf(text) != null;

  @override
  Future<DeckImportResult> importFromUrl(Uri url) async {
    final id = Moxfield.publicIdOf(url.toString());
    if (id == null) {
      throw DeckImportException(_l10n.deckImportUnsupportedLink);
    }
    final Response<Object?> response;
    try {
      response = await dio.getUri<Object?>(
        Moxfield.apiUri(id),
        options: Options(
          headers: {'Accept': 'application/json', 'User-Agent': userAgent},
          responseType: ResponseType.plain,
          validateStatus: (s) => s != null && s >= 200 && s < 300,
        ),
      );
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      if (status == 404) {
        throw DeckImportException(_l10n.deckImportNotFound);
      }
      if (status == 403 || status == 429 || status == 503) {
        throw DeckImportException(_l10n.deckImportBlocked);
      }
      throw DeckImportException(_l10n.deckImportNetworkError);
    }
    final body = response.data;
    try {
      final json = body is String ? jsonDecode(body) : body;
      if (json is! Map<String, dynamic>) throw const FormatException();
      return Moxfield.parseDeckJson(json, publicId: id);
    } on FormatException {
      // Pagina HTML di Cloudflare o formato cambiato.
      throw DeckImportException(_l10n.deckImportBlocked);
    }
  }
}
