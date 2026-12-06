// Audience voting: how a story lets phones vote on its answers (the
// "Voting" part of a .fmv file), how votes become an answer, and the
// messages the Player, the voting server and the phones send each other.
import 'dart:convert';
import 'dart:math' as math;

import 'package:nutria_fmv_protocol/src/choosing.dart';
import 'package:nutria_fmv_protocol/src/enums.dart';

/// When the audience's vote decides an answer.
enum FmvVoteDecision {
  /// When everyone connected has voted (or the time runs out). The person
  /// at the computer can still pick an answer themselves.
  everyoneVoted,

  /// The person at the computer picks; the votes only advise them. (Should
  /// the time run out, the votes decide.)
  host,

  /// The person at the computer ends the vote, and the votes decide.
  hostEndsVoting;

  static FmvVoteDecision? parse(Object? value) =>
      value is String ? fmvParseEnum(values, value) : null;
}

/// Who settles a tie (and a vote nobody took part in).
enum FmvVoteTies {
  /// The node's default answer setting, among the tied answers.
  automatic,

  /// The person at the computer, among the tied answers.
  host;

  static FmvVoteTies? parse(Object? value) =>
      value is String ? fmvParseEnum(values, value) : null;
}

/// A story's audience voting ("Voting" in a .fmv file; added after the
/// first screens). A story without it can't be played with an audience.
class FmvVoting {
  const FmvVoting({
    this.waitForVotes = true,
    this.decision = FmvVoteDecision.everyoneVoted,
    this.ties = FmvVoteTies.automatic,
  });

  /// While an audience votes, answers have no timer and every video with
  /// answers waits at its end until the answer is decided.
  final bool waitForVotes;
  final FmvVoteDecision decision;
  final FmvVoteTies ties;

  Map<String, Object?> toJson() => {
        'waitForVotes': waitForVotes,
        'decision': decision.name,
        'ties': ties.name,
      };

  /// Reads a "Voting" object; `null` if [json] isn't one.
  static FmvVoting? fromJson(Object? json) {
    if (json is! Map) return null;
    final wait = json['waitForVotes'];
    return FmvVoting(
      waitForVotes: wait is bool ? wait : true,
      decision: FmvVoteDecision.parse(json['decision']) ??
          FmvVoteDecision.everyoneVoted,
      ties: FmvVoteTies.parse(json['ties']) ?? FmvVoteTies.automatic,
    );
  }
}

/// The answers with the most votes ([counts], one per answer), in order;
/// every answer when nobody voted.
List<int> fmvVoteLeaders(List<int> counts) {
  final most = counts.fold(0, math.max);
  return [
    for (final (i, n) in counts.indexed)
      if (n == most) i,
  ];
}

/// Which of the tied answers [leaders] (at least one) the node's default
/// answer [selection] takes.
int fmvBreakTie(
  List<int> leaders,
  FmvDefaultSelection selection, {
  int lastPicked = 0,
  math.Random? random,
}) {
  if (selection == FmvDefaultSelection.lastSelected &&
      leaders.contains(lastPicked)) {
    return lastPicked;
  }
  return leaders[fmvDefaultChoice(
    selection == FmvDefaultSelection.lastSelected
        ? FmvDefaultSelection.first
        : selection,
    leaders.length,
    random: random,
  )];
}

/// The phone address of the room [code] on the voting server at [server]
/// (`https://…`).
Uri fmvRoomLink(Uri server, String code) =>
    server.replace(path: '/$code', query: null, fragment: null);

/// The server's address for its WebSocket (`wss://…/ws`).
Uri fmvVotingSocket(Uri server) => server.replace(
      scheme: server.scheme == 'http' ? 'ws' : 'wss',
      path: '/ws',
      query: null,
      fragment: null,
    );

/// Room codes: four of these letters (no I or O, which look like digits).
const kFmvRoomLetters = 'ABCDEFGHJKLMNPQRSTUVWXYZ';

/// Whether [code] could be a room code.
bool fmvIsRoomCode(String code) =>
    code.length == 4 && code.split('').every(kFmvRoomLetters.contains);

/// A message between the Player (the host), the voting server and the
/// phones, as JSON text: `{"t": type, …}`. The phone page
/// (server/web/app.js) writes and reads the same.
sealed class VoteMessage {
  const VoteMessage();

  /// Its type, the "t" of its JSON.
  String get type;

  Map<String, Object?> get fields;

  String encode() => jsonEncode({'t': type, ...fields});

  /// Reads a message; `null` for anything else.
  static VoteMessage? decode(String text) {
    final Object? json;
    try {
      json = jsonDecode(text);
    } on FormatException {
      return null;
    }
    if (json is! Map) return null;
    return _fromMap(json);
  }

  static VoteMessage? _fromMap(Map<Object?, Object?> json) {
    String? s(String key) => json[key] is String ? json[key] as String : null;
    int? n(String key) => json[key] is int ? json[key] as int : null;
    List<T>? list<T>(String key) {
      final value = json[key];
      if (value is! List || value.any((e) => e is! T)) return null;
      return List<T>.from(value);
    }

    switch (json['t']) {
      case HostHello.kType:
        return HostHello(
            title: s('title') ?? '', room: s('room'), key: s('key'));
      case RoomOpened.kType:
        final room = s('room');
        final key = s('key');
        return room == null || key == null
            ? null
            : RoomOpened(room: room, key: key);
      case AskVote.kType:
        final id = n('id');
        final answers = list<String>('answers');
        return id == null || answers == null
            ? null
            : AskVote(id: id, question: s('question'), answers: answers);
      case LockVote.kType:
        final id = n('id');
        return id == null ? null : LockVote(id: id);
      case EndVote.kType:
        final id = n('id');
        return id == null ? null : EndVote(id: id, picked: n('picked'));
      case AudienceCount.kType:
        final count = n('count');
        return count == null ? null : AudienceCount(count);
      case VoteCounts.kType:
        final id = n('id');
        final counts = list<int>('counts');
        return id == null || counts == null
            ? null
            : VoteCounts(id: id, counts: counts, voted: n('voted') ?? 0);
      case JoinRoom.kType:
        final room = s('room');
        final voter = s('voter');
        return room == null || voter == null
            ? null
            : JoinRoom(room: room, voter: voter);
      case CastVote.kType:
        final id = n('id');
        final answer = n('answer');
        return id == null || answer == null
            ? null
            : CastVote(id: id, answer: answer);
      case Welcome.kType:
        return Welcome(
          title: s('title') ?? '',
          ask: switch (json['ask']) {
            final Map<Object?, Object?> ask =>
              _fromMap({...ask, 't': AskVote.kType}) as AskVote?,
            _ => null,
          },
          locked: json['locked'] == true,
          vote: n('vote'),
          hostAway: json['hostAway'] == true,
        );
      case NoRoom.kType:
        return const NoRoom();
      case HostAway.kType:
        return HostAway(away: json['away'] == true);
    }
    return null;
  }
}

/// Host → server: open a room for the story [title], or take back the room
/// [room] with its [key] after losing the connection.
class HostHello extends VoteMessage {
  const HostHello({required this.title, this.room, this.key});
  static const kType = 'host';
  final String title;
  final String? room;
  final String? key;
  @override
  String get type => kType;
  @override
  Map<String, Object?> get fields => {
        'title': title,
        if (room != null) 'room': room,
        if (key != null) 'key': key,
      };
}

/// Server → host: the room is open; [key] takes it back later.
class RoomOpened extends VoteMessage {
  const RoomOpened({required this.room, required this.key});
  static const kType = 'room';
  final String room;
  final String key;
  @override
  String get type => kType;
  @override
  Map<String, Object?> get fields => {'room': room, 'key': key};
}

/// Host → server → phones: a vote opens on [answers] (as shown: variables
/// filled in, bold and italic marks kept). [id] tells votes apart.
class AskVote extends VoteMessage {
  const AskVote({required this.id, this.question, required this.answers});
  static const kType = 'ask';
  final int id;
  final String? question;
  final List<String> answers;
  @override
  String get type => kType;
  @override
  Map<String, Object?> get fields => {
        'id': id,
        if (question != null) 'question': question,
        'answers': answers,
      };
}

/// Host → server → phones: voting on [id] is over; the answer is being
/// decided (a tie the host settles).
class LockVote extends VoteMessage {
  const LockVote({required this.id});
  static const kType = 'lock';
  final int id;
  @override
  String get type => kType;
  @override
  Map<String, Object?> get fields => {'id': id};
}

/// Host → server → phones: the vote [id] is decided ([picked], the answer
/// taken).
class EndVote extends VoteMessage {
  const EndVote({required this.id, this.picked});
  static const kType = 'end';
  final int id;
  final int? picked;
  @override
  String get type => kType;
  @override
  Map<String, Object?> get fields => {
        'id': id,
        if (picked != null) 'picked': picked,
      };
}

/// Server → host: how many phones are in the room.
class AudienceCount extends VoteMessage {
  const AudienceCount(this.count);
  static const kType = 'audience';
  final int count;
  @override
  String get type => kType;
  @override
  Map<String, Object?> get fields => {'count': count};
}

/// Server → host: the votes on [id] so far, one count per answer, and how
/// many phones have voted.
class VoteCounts extends VoteMessage {
  const VoteCounts({
    required this.id,
    required this.counts,
    required this.voted,
  });
  static const kType = 'votes';
  final int id;
  final List<int> counts;
  final int voted;
  @override
  String get type => kType;
  @override
  Map<String, Object?> get fields => {
        'id': id,
        'counts': counts,
        'voted': voted,
      };
}

/// Phone → server: join [room]. [voter] is the phone's own random id (kept
/// by its browser), so it keeps its vote when it reconnects.
class JoinRoom extends VoteMessage {
  const JoinRoom({required this.room, required this.voter});
  static const kType = 'join';
  final String room;
  final String voter;
  @override
  String get type => kType;
  @override
  Map<String, Object?> get fields => {'room': room, 'voter': voter};
}

/// Phone → server: vote for [answer] in vote [id] (again to change it).
class CastVote extends VoteMessage {
  const CastVote({required this.id, required this.answer});
  static const kType = 'vote';
  final int id;
  final int answer;
  @override
  String get type => kType;
  @override
  Map<String, Object?> get fields => {'id': id, 'answer': answer};
}

/// Server → phone: joined; the story's [title], the vote open now (if
/// any), whether it's [locked], and the phone's own [vote] in it.
class Welcome extends VoteMessage {
  const Welcome({
    required this.title,
    this.ask,
    this.locked = false,
    this.vote,
    this.hostAway = false,
  });
  static const kType = 'welcome';
  final String title;
  final AskVote? ask;
  final bool locked;
  final int? vote;
  final bool hostAway;
  @override
  String get type => kType;
  @override
  Map<String, Object?> get fields => {
        'title': title,
        if (ask != null) 'ask': ask!.fields,
        if (locked) 'locked': true,
        if (vote != null) 'vote': vote,
        if (hostAway) 'hostAway': true,
      };
}

/// Server → phone: there's no room with that code (or it closed).
class NoRoom extends VoteMessage {
  const NoRoom();
  static const kType = 'noroom';
  @override
  String get type => kType;
  @override
  Map<String, Object?> get fields => const {};
}

/// Server → phones: the host lost its connection ([away]), or is back.
class HostAway extends VoteMessage {
  const HostAway({required this.away});
  static const kType = 'away';
  final bool away;
  @override
  String get type => kType;
  @override
  Map<String, Object?> get fields => {'away': away};
}
