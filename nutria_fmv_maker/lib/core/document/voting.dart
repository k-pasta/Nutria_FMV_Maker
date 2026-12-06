// Whether a story can be played with an audience voting from their phones,
// and how their votes decide.
import 'package:freezed_annotation/freezed_annotation.dart';

part 'voting.freezed.dart';
part 'voting.g.dart';

/// When the audience's vote decides an answer.
enum VoteDecision {
  /// Once everyone connected has voted; the person at the computer can
  /// still pick.
  everyoneVoted,

  /// The person at the computer picks; the votes advise.
  host,

  /// The person at the computer ends the vote; the votes decide.
  hostEndsVoting,
}

/// Who settles a tie.
enum VoteTies {
  /// The node's default answer setting, among the tied answers.
  automatic,

  /// The person at the computer.
  host,
}

/// The story's audience voting.
@freezed
abstract class VotingSettings with _$VotingSettings {
  const factory VotingSettings({
    /// Whether the story can be played with an audience at all.
    @Default(false) bool enabled,

    /// While an audience votes, answers have no timer and wait at the end of
    /// their video until decided.
    @Default(true) bool waitForVotes,
    @Default(VoteDecision.everyoneVoted) VoteDecision decision,
    @Default(VoteTies.automatic) VoteTies ties,
  }) = _VotingSettings;

  factory VotingSettings.fromJson(Map<String, dynamic> json) =>
      _$VotingSettingsFromJson(json);
}
