// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'compare.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CompareRow _$CompareRowFromJson(Map<String, dynamic> json) => _CompareRow(
  variableId: json['variableId'] as String?,
  sign:
      $enumDecodeNullable(_$ConditionSignEnumMap, json['sign']) ??
      ConditionSign.equal,
  value: json['value'] as String? ?? '',
);

Map<String, dynamic> _$CompareRowToJson(_CompareRow instance) =>
    <String, dynamic>{
      'variableId': instance.variableId,
      'sign': _$ConditionSignEnumMap[instance.sign]!,
      'value': instance.value,
    };

const _$ConditionSignEnumMap = {
  ConditionSign.equal: 'equal',
  ConditionSign.notEqual: 'notEqual',
  ConditionSign.less: 'less',
  ConditionSign.lessOrEqual: 'lessOrEqual',
  ConditionSign.greater: 'greater',
  ConditionSign.greaterOrEqual: 'greaterOrEqual',
  ConditionSign.contains: 'contains',
};
