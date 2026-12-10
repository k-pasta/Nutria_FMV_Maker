// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'variable.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BoolVariable _$BoolVariableFromJson(Map<String, dynamic> json) => BoolVariable(
  id: json['id'] as String,
  name: json['name'] as String,
  initial: json['initial'] as bool? ?? false,
  $type: json['type'] as String?,
);

Map<String, dynamic> _$BoolVariableToJson(BoolVariable instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'initial': instance.initial,
      'type': instance.$type,
    };

NumberVariable _$NumberVariableFromJson(Map<String, dynamic> json) =>
    NumberVariable(
      id: json['id'] as String,
      name: json['name'] as String,
      initial: (json['initial'] as num?)?.toDouble() ?? 0.0,
      min: (json['min'] as num?)?.toDouble(),
      max: (json['max'] as num?)?.toDouble(),
      $type: json['type'] as String?,
    );

Map<String, dynamic> _$NumberVariableToJson(NumberVariable instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'initial': instance.initial,
      'min': instance.min,
      'max': instance.max,
      'type': instance.$type,
    };

TextVariable _$TextVariableFromJson(Map<String, dynamic> json) => TextVariable(
  id: json['id'] as String,
  name: json['name'] as String,
  initial: json['initial'] as String? ?? '',
  $type: json['type'] as String?,
);

Map<String, dynamic> _$TextVariableToJson(TextVariable instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'initial': instance.initial,
      'type': instance.$type,
    };

ListVariable _$ListVariableFromJson(Map<String, dynamic> json) => ListVariable(
  id: json['id'] as String,
  name: json['name'] as String,
  initial:
      (json['initial'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  $type: json['type'] as String?,
);

Map<String, dynamic> _$ListVariableToJson(ListVariable instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'initial': instance.initial,
      'type': instance.$type,
    };
