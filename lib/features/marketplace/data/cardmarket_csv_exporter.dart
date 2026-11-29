import '../../../core/contracts/contracts.dart';
import '../../../core/domain/domain.dart';

/// Export dello stock nel formato CSV di Cardmarket ("Manage Stock").
///
/// Formato (vedi `docs/cardmarket-csv.md`):
/// - separatore `;`, una riga di intestazione, righe terminate da `\n`,
///   UTF-8 senza BOM;
/// - colonne `idProduct;groupCount;price;idLanguage;condition;isFoil;
///   isSigned;isAltered;isPlayset;isReverseHolo;isFirstEd;isFullArt;
///   isUberRare;isWithDie`;
/// - `idProduct` = `cardmarket_id` di Scryfall (stessa stampa: le lingue
///   condividono l'`idProduct`), `groupCount` = copie, `price` = prezzo
///   unitario in euro con il punto e due decimali (`12.00`), `idLanguage`
///   = id lingua Cardmarket (1 = inglese … 11 = cinese tradizionale),
///   `condition` = 1 (MT) … 7 (PO), flag = `1` oppure vuoto.
///
/// Le righe senza `idProduct` non sono importabili e vengono saltate:
/// `ExportFile.rowCount` conta solo le righe scritte.
class CardmarketCsvExporter implements CardmarketExporter {
  CardmarketCsvExporter({DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;

  static const List<String> columns = [
    'idProduct',
    'groupCount',
    'price',
    'idLanguage',
    'condition',
    'isFoil',
    'isSigned',
    'isAltered',
    'isPlayset',
    'isReverseHolo',
    'isFirstEd',
    'isFullArt',
    'isUberRare',
    'isWithDie',
  ];

  static const String separator = ';';

  /// Prezzo in euro con il punto decimale, senza `double`: 1250 → `12.50`.
  static String formatPrice(Money price) {
    final cents = price.cents < 0 ? 0 : price.cents;
    return '${cents ~/ 100}.${(cents % 100).toString().padLeft(2, '0')}';
  }

  /// Riga CSV di una richiesta, `null` se manca l'`idProduct`.
  static String? row(ListingRequest r) {
    final idProduct = r.cardPrint.cardmarketId;
    if (idProduct == null || r.quantity <= 0) return null;
    final values = <String>[
      '$idProduct',
      '${r.quantity}',
      formatPrice(r.price),
      '${r.language.cardmarketId}',
      '${r.condition.cardmarketId}',
      if (r.foil) '1' else '',
      // isSigned … isWithDie: l'app non gestisce questi attributi.
      for (var i = 6; i < columns.length; i++) '',
    ];
    return values.join(separator);
  }

  @override
  ExportFile exportStock(List<ListingRequest> requests) {
    final buf = StringBuffer()..write('${columns.join(separator)}\n');
    var rows = 0;
    for (final r in requests) {
      final line = row(r);
      if (line == null) continue;
      buf.write('$line\n');
      rows++;
    }
    final now = _clock();
    String two(int v) => v.toString().padLeft(2, '0');
    final stamp =
        '${now.year}${two(now.month)}${two(now.day)}-'
        '${two(now.hour)}${two(now.minute)}';
    return ExportFile(
      fileName: 'cardmarket-stock-$stamp.csv',
      mimeType: 'text/csv',
      content: buf.toString(),
      rowCount: rows,
    );
  }
}
