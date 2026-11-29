import '../../../core/contracts/contracts.dart';
import '../../../core/domain/domain.dart';
import '../../../core/utils/text.dart';

/// Una riga del riepilogo inviato all'IA: **solo** nome e quantità.
class CollectionLine {
  const CollectionLine(this.name, this.quantity);

  final String name;
  final int quantity;

  @override
  bool operator ==(Object other) =>
      other is CollectionLine &&
      other.name == name &&
      other.quantity == quantity;

  @override
  int get hashCode => Object.hash(name, quantity);

  @override
  String toString() => '$quantity $name';
}

/// Riepilogo compatto della collezione. Nient'altro lascia il telefono:
/// niente set, lingue, condizioni, prezzi, posizioni, stati o nomi utente.
class CollectionSummary {
  const CollectionSummary(this.lines, {this.truncated = false});

  /// Righe dell'inventario posseduto (escluse le vendute), raggruppate per
  /// nome oracle ([cardNameKey]), ordinate per quantità e poi per nome. Al
  /// massimo [maxLines] righe distinte (le più numerose).
  static Future<CollectionSummary> fromInventory(
    InventoryRepository inventory, {
    int maxLines = kMaxSummaryLines,
  }) async {
    final items = await inventory.getItems();
    final byKey = <String, CollectionLine>{};
    for (final item in items) {
      if (item.status == ItemStatus.sold || item.quantity <= 0) continue;
      final name = item.cardPrint.oracleName.trim();
      if (name.isEmpty) continue;
      final key = cardNameKey(name);
      final prev = byKey[key];
      byKey[key] = CollectionLine(
        prev?.name ?? name,
        (prev?.quantity ?? 0) + item.quantity,
      );
    }
    final lines = byKey.values.toList()
      ..sort((a, b) {
        final q = b.quantity.compareTo(a.quantity);
        return q != 0
            ? q
            : a.name.toLowerCase().compareTo(b.name.toLowerCase());
      });
    return CollectionSummary(
      lines.length > maxLines ? lines.sublist(0, maxLines) : lines,
      truncated: lines.length > maxLines,
    );
  }

  final List<CollectionLine> lines;
  final bool truncated;

  int get totalCards => lines.fold(0, (s, l) => s + l.quantity);

  /// Una riga per carta: `4 Lightning Bolt`.
  String toPromptText() => lines.join('\n');
}

/// Limite di righe distinte (~15 token l'una: ~45k token al massimo).
const int kMaxSummaryLines = 3000;

/// Schema JSON richiesto all'IA (structured outputs, `strict`).
/// I numeri (possesso, costi) **non** si chiedono: si calcolano in locale.
const Map<String, Object?> kDeckIdeasJsonSchema = {
  'type': 'object',
  'additionalProperties': false,
  'required': ['ideas'],
  'properties': {
    'ideas': {
      'type': 'array',
      'items': {
        'type': 'object',
        'additionalProperties': false,
        'required': ['title', 'commander', 'theme', 'tip', 'cards'],
        'properties': {
          'title': {'type': 'string'},
          'commander': {'type': 'string'},
          'theme': {'type': 'string'},
          'tip': {'type': 'string'},
          'cards': {
            'type': 'array',
            'items': {
              'type': 'object',
              'additionalProperties': false,
              'required': ['name', 'quantity'],
              'properties': {
                'name': {'type': 'string'},
                'quantity': {'type': 'integer'},
              },
            },
          },
        },
      },
    },
  },
};

/// `response_format` di OpenRouter per i modelli con structured outputs.
const Map<String, Object?> kDeckIdeasResponseFormat = {
  'type': 'json_schema',
  'json_schema': {
    'name': 'deck_ideas',
    'strict': true,
    'schema': kDeckIdeasJsonSchema,
  },
};

/// Nome del formato per il prompt.
String _formatName(DeckFormat f) => switch (f) {
  DeckFormat.commander => 'Commander (EDH)',
  DeckFormat.modern => 'Modern',
  DeckFormat.standard => 'Standard',
  DeckFormat.pioneer => 'Pioneer',
  DeckFormat.legacy => 'Legacy',
  DeckFormat.vintage => 'Vintage',
  DeckFormat.pauper => 'Pauper',
  DeckFormat.brawl => 'Brawl',
  DeckFormat.other => 'casual',
};

/// Quante idee chiedere: una in più se c'è un budget (alcune verranno
/// scartate dal filtro locale sul costo).
int ideasToAsk(DeckIdeaRequest r) =>
    r.count + (r.maxCostToComplete == null ? 0 : 1);

/// Messaggi della chat (system + user). Istruzioni in inglese (più
/// affidabili per i modelli), testi per l'utente in italiano.
List<Map<String, String>> buildDeckIdeaMessages(
  DeckIdeaRequest request,
  CollectionSummary summary,
) {
  final format = request.format;
  final size = format.typicalSize;
  final isCommander =
      format == DeckFormat.commander || format == DeckFormat.brawl;
  final budget = request.maxCostToComplete;
  final question = request.prompt?.trim();
  final system = StringBuffer()
    ..writeln(
      'You are an expert Magic: The Gathering deck builder. You suggest '
      'decks that the user can almost build with the cards they already '
      'own.',
    )
    ..writeln('Rules:')
    ..writeln(
      '- Use exact English card names as on Scryfall (front face only for '
      'double-faced cards). Never invent cards.',
    )
    ..writeln(
      '- Every deck must be legal in ${_formatName(format)} and contain '
      'exactly $size cards in total, basic lands included.',
    )
    ..writeln(
      isCommander
          ? '- "commander" is the commander\'s exact name; list it also in '
                '"cards" with quantity 1. Singleton: quantity 1 for every '
                'card except basic lands.'
          : '- "commander" must be an empty string. At most 4 copies of '
                'each card except basic lands.',
    )
    ..writeln(
      '- Prefer cards from the collection: maximise the owned cards and '
      'minimise the cards to buy.',
    )
    ..writeln(
      '- "title": the commander name, or a short archetype name for '
      'non-commander decks.',
    )
    ..writeln('- "theme": 2-5 words in Italian (e.g. "Terre e pescate").')
    ..writeln(
      '- "tip": one short sentence in Italian (max 90 characters) with a '
      'useful suggestion, e.g. a key card to add. Do not state numbers of '
      'owned cards or prices: the app computes them.',
    )
    ..writeln(
      'Reply with JSON only, no prose and no code fences: '
      '{"ideas":[{"title":"","commander":"","theme":"","tip":"",'
      '"cards":[{"name":"","quantity":1}]}]}',
    );
  final user = StringBuffer()
    ..writeln(
      'Suggest ${ideasToAsk(request)} different ${_formatName(format)} '
      'decks.',
    );
  if (budget != null) {
    user.writeln(
      'Budget: the missing cards should cost at most ${budget.format()} in '
      'total (Cardmarket prices).',
    );
  }
  if (question != null && question.isNotEmpty) {
    user
      ..writeln('User request (Italian):')
      ..writeln('"""')
      ..writeln(question)
      ..writeln('"""');
  }
  user
    ..writeln()
    ..writeln(
      'My collection (quantity and name per line'
      '${summary.truncated ? ', only the most numerous cards' : ''}):',
    )
    ..write(summary.lines.isEmpty ? '(empty)' : summary.toPromptText());
  return [
    {'role': 'system', 'content': system.toString().trim()},
    {'role': 'user', 'content': user.toString().trim()},
  ];
}
