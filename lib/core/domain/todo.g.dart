// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'todo.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TodoItem _$TodoItemFromJson(Map<String, dynamic> json) => _TodoItem(
  id: json['id'] as String,
  kind: $enumDecode(_$TodoKindEnumMap, json['kind']),
  title: json['title'] as String,
  subtitle: json['subtitle'] as String?,
  route: json['route'] as String?,
  priority: (json['priority'] as num?)?.toInt() ?? 100,
  createdAt: json['createdAt'] == null
      ? null
      : DateTime.parse(json['createdAt'] as String),
);

Map<String, dynamic> _$TodoItemToJson(_TodoItem instance) => <String, dynamic>{
  'id': instance.id,
  'kind': _$TodoKindEnumMap[instance.kind]!,
  'title': instance.title,
  'subtitle': instance.subtitle,
  'route': instance.route,
  'priority': instance.priority,
  'createdAt': instance.createdAt?.toIso8601String(),
};

const _$TodoKindEnumMap = {
  TodoKind.confirmScans: 'confirmScans',
  TodoKind.removeListing: 'removeListing',
  TodoKind.deckMissing: 'deckMissing',
  TodoKind.info: 'info',
};
