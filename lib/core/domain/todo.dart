import 'package:freezed_annotation/freezed_annotation.dart';

import 'enums.dart';

part 'todo.freezed.dart';
part 'todo.g.dart';

/// Voce della sezione "Da fare" in Home.
@freezed
abstract class TodoItem with _$TodoItem {
  const factory TodoItem({
    /// Id stabile, prefissato con l'id della fonte (`sales:42`).
    required String id,
    required TodoKind kind,

    /// Testo già localizzato (`12 carte da confermare`).
    required String title,
    String? subtitle,

    /// Route go_router da aprire al tocco (es. `/confirm`).
    String? route,

    /// Ordinamento: valori più bassi in alto.
    @Default(100) int priority,
    DateTime? createdAt,
  }) = _TodoItem;

  factory TodoItem.fromJson(Map<String, dynamic> json) =>
      _$TodoItemFromJson(json);
}
