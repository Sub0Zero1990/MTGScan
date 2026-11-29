import '../../../core/domain/domain.dart';

/// Wantlist testuale delle carte mancanti.
///
/// Formato (vedi `docs/decks.md`): una riga per carta, `quantità nome`
/// (nome inglese), senza set né condizione, righe terminate da `\n`. È il
/// minimo comune denominatore accettato dall'import "decklist" delle wants di
/// Cardmarket e dall'import testuale di CardTrader (Deck/Wishlist), che
/// risolvono il nome e lasciano scegliere la stampa.
abstract final class Wantlist {
  static String format(List<MissingCard> missing) {
    final buf = StringBuffer();
    for (final m in missing) {
      if (m.quantity <= 0) continue;
      final name = m.cardPrint?.oracleName ?? m.cardName;
      buf.writeln('${m.quantity} ${_clean(name)}');
    }
    return buf.toString();
  }

  /// Rimuove ritorni a capo e spazi multipli dal nome.
  static String _clean(String name) =>
      name.replaceAll(RegExp(r'\s+'), ' ').trim();
}
