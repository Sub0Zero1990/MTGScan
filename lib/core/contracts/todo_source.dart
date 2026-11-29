import '../domain/domain.dart';

/// Fonte pluggable di voci "Da fare" per la Home.
///
/// Ogni fonte è esposta da un proprio provider (vedi
/// `lib/core/di/todo_providers.dart`) e la Home mostra l'unione ordinata per
/// [TodoItem.priority]. Gli id delle voci devono iniziare con `'$id:'`.
abstract interface class TodoSource {
  /// Id stabile della fonte (`scan`, `sales`, `decks`).
  String get id;

  Stream<List<TodoItem>> watch();
}
