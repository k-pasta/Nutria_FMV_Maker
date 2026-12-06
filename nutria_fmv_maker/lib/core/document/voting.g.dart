// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'voting.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_VotingSettings _$VotingSettingsFromJson(Map<String, dynamic> json) =>
    _VotingSettings(
      enabled: json['enabled'] as bool? ?? false,
      waitForVotes: json['waitForVotes'] as bool? ?? true,
      decision:
          $enumDecodeNullable(_$VoteDecisionEnumMap, json['decision']) ??
          VoteDecision.everyoneVoted,
      ties:
          $enumDecodeNullable(_$VoteTiesEnumMap, json['ties']) ??
          VoteTies.automatic,
    );

Map<String, dynamic> _$VotingSettingsToJson(_VotingSettings instance) =>
    <String, dynamic>{
      'enabled': instance.enabled,
      'waitForVotes': instance.waitForVotes,
      'decision': _$VoteDecisionEnumMap[instance.decision]!,
      'ties': _$VoteTiesEnumMap[instance.ties]!,
    };

const _$VoteDecisionEnumMap = {
  VoteDecision.everyoneVoted: 'everyoneVoted',
  VoteDecision.host: 'host',
  VoteDecision.hostEndsVoting: 'hostEndsVoting',
};

const _$VoteTiesEnumMap = {
  VoteTies.automatic: 'automatic',
  VoteTies.host: 'host',
};
