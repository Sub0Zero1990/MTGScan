import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../core/db/app_database.dart';
import '../../../core/domain/domain.dart';

/// Cache delle idee nella tabella `ai_deck_ideas` (owner WP-G).
///
/// Ogni idea è una riga; le idee di una stessa risposta hanno lo stesso
/// `created_at` e la stessa richiesta. L'id dell'idea è l'id della riga.
class DeckIdeaStore {
  DeckIdeaStore(this._db, {this.maxRows = 60});

  final AppDatabase _db;

  /// Righe conservate al massimo (le più vecchie vengono eliminate).
  final int maxRows;

  /// Chiave stabile della richiesta (stesso JSON per richieste uguali).
  static String requestKey(DeckIdeaRequest r) =>
      jsonEncode(r.copyWith(prompt: _normalizePrompt(r.prompt)).toJson());

  static String? _normalizePrompt(String? p) {
    final t = p?.trim().replaceAll(RegExp(r'\s+'), ' ');
    return t == null || t.isEmpty ? null : t;
  }

  /// Salva le idee di una risposta e le restituisce con il loro id.
  Future<List<DeckIdea>> save(
    DeckIdeaRequest request,
    List<DeckIdea> ideas, {
    required String? modelId,
    required DateTime createdAt,
  }) => _db.transaction(() async {
    final key = requestKey(request);
    final saved = <DeckIdea>[];
    for (final idea in ideas) {
      final id = await _db
          .into(_db.aiDeckIdeas)
          .insert(
            AiDeckIdeasCompanion.insert(
              requestJson: key,
              ideaJson: jsonEncode(idea.copyWith(id: '').toJson()),
              modelId: Value(modelId),
              createdAt: createdAt.toUtc(),
            ),
          );
      saved.add(idea.copyWith(id: '$id'));
    }
    await _prune();
    return saved;
  });

  /// Ultima risposta salvata per questa richiesta (`null` se assente o più
  /// vecchia di [maxAge]).
  Future<CachedIdeas?> latestFor(
    DeckIdeaRequest request, {
    DateTime? now,
    Duration? maxAge,
  }) async {
    final key = requestKey(request);
    final newest =
        await (_db.select(_db.aiDeckIdeas)
              ..where((t) => t.requestJson.equals(key))
              ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
              ..limit(1))
            .getSingleOrNull();
    if (newest == null) return null;
    if (maxAge != null &&
        now != null &&
        now.difference(newest.createdAt) > maxAge) {
      return null;
    }
    final rows =
        await (_db.select(_db.aiDeckIdeas)
              ..where(
                (t) =>
                    t.requestJson.equals(key) &
                    t.createdAt.equals(newest.createdAt),
              )
              ..orderBy([(t) => OrderingTerm.asc(t.id)]))
            .get();
    return CachedIdeas(
      ideas: [for (final r in rows) ?_decode(r)],
      createdAt: newest.createdAt,
      modelId: newest.modelId,
    );
  }

  /// Idea per id (dettaglio). `null` se assente o non decodificabile.
  Future<DeckIdea?> byId(String ideaId) async {
    final id = int.tryParse(ideaId);
    if (id == null) return null;
    final row = await (_db.select(
      _db.aiDeckIdeas,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    return row == null ? null : _decode(row);
  }

  Future<void> clear() => _db.delete(_db.aiDeckIdeas).go();

  DeckIdea? _decode(AiDeckIdeaRow row) {
    try {
      final json = jsonDecode(row.ideaJson) as Map<String, dynamic>;
      return DeckIdea.fromJson(json).copyWith(id: '${row.id}');
    } on Object {
      return null; // riga di una versione incompatibile: ignorata
    }
  }

  Future<void> _prune() async {
    final keep =
        await (_db.selectOnly(_db.aiDeckIdeas)
              ..addColumns([_db.aiDeckIdeas.id])
              ..orderBy([OrderingTerm.desc(_db.aiDeckIdeas.id)])
              ..limit(1, offset: maxRows - 1))
            .map((r) => r.read(_db.aiDeckIdeas.id))
            .getSingleOrNull();
    if (keep == null) return;
    await (_db.delete(
      _db.aiDeckIdeas,
    )..where((t) => t.id.isSmallerThanValue(keep))).go();
  }
}

class CachedIdeas {
  const CachedIdeas({
    required this.ideas,
    required this.createdAt,
    this.modelId,
  });

  final List<DeckIdea> ideas;
  final DateTime createdAt;
  final String? modelId;
}
