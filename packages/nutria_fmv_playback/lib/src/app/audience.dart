// Playing with an audience: the room on the voting server, the phones in
// it, and the votes coming in. What the votes decide is the playthrough's
// (playthrough.dart).
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nutria_fmv_playback/src/services/voting_connection.dart';
import 'package:nutria_fmv_protocol/nutria_fmv_protocol.dart';

/// Where the room is.
enum AudienceStatus {
  /// No room.
  off,

  /// Opening the room (the server may be waking up).
  connecting,

  /// The room is open.
  open,

  /// The connection was lost; trying again (the phones wait).
  reconnecting,

  /// The server couldn't be reached.
  failed,
}

/// The room and its votes.
class Audience {
  const Audience({
    this.status = AudienceStatus.off,
    this.room,
    this.count = 0,
    this.voteId,
    this.counts,
    this.voted = 0,
    this.roomShown = false,
  });

  final AudienceStatus status;

  /// The room's code.
  final String? room;

  /// How many phones are in the room.
  final int count;

  /// The vote [counts] are about, its votes per answer, and how many
  /// phones have voted.
  final int? voteId;
  final List<int>? counts;
  final int voted;

  /// The room's screen (its code and QR code) is open.
  final bool roomShown;

  /// Whether there's a room (even one reconnecting).
  bool get isOn => status != AudienceStatus.off;

  Audience copyWith({
    AudienceStatus? status,
    String? Function()? room,
    int? count,
    int? Function()? voteId,
    List<int>? Function()? counts,
    int? voted,
    bool? roomShown,
  }) => Audience(
    status: status ?? this.status,
    room: room == null ? this.room : room(),
    count: count ?? this.count,
    voteId: voteId == null ? this.voteId : voteId(),
    counts: counts == null ? this.counts : counts(),
    voted: voted ?? this.voted,
    roomShown: roomShown ?? this.roomShown,
  );
}

/// Opens and keeps the room, and passes votes on.
class AudienceNotifier extends Notifier<Audience> {
  VotingConnection? _connection;
  StreamSubscription<VoteMessage>? _messages;
  String _title = '';
  String? _key;
  int _retries = 0;
  Timer? _retry;

  /// The vote open now, sent again after reconnecting to a new room.
  AskVote? _ask;

  @override
  Audience build() {
    ref.onDispose(_disconnect);
    return const Audience();
  }

  /// Opens a room for the story [title] and shows its screen.
  Future<void> open(String title) async {
    _title = title;
    state = state.copyWith(roomShown: true);
    if (state.isOn && state.status != AudienceStatus.failed) return;
    state = state.copyWith(status: AudienceStatus.connecting);
    await _connect();
  }

  /// Shows or hides the room's screen.
  void showRoom(bool shown) => state = state.copyWith(roomShown: shown);

  /// Closes the room: the phones are told it has ended.
  Future<void> close() async {
    _key = null;
    _ask = null;
    await _disconnect();
    state = const Audience();
  }

  /// A vote opens on [answers].
  void ask(int id, String? question, List<String> answers) {
    _ask = AskVote(id: id, question: question, answers: answers);
    state = state.copyWith(
      voteId: () => id,
      counts: () => List.filled(answers.length, 0),
      voted: 0,
    );
    _connection?.send(_ask!);
  }

  /// Voting on [id] is over; the person at the computer settles a tie.
  void lock(int id) => _connection?.send(LockVote(id: id));

  /// The vote [id] is decided: answer [picked].
  void end(int id, int picked) {
    _ask = null;
    _connection?.send(EndVote(id: id, picked: picked));
  }

  Future<void> _connect() async {
    _retry?.cancel();
    final VotingConnection connection;
    try {
      connection = await ref.read(votingConnectorProvider)(
        ref.read(votingServerProvider),
      );
    } on Object {
      _lost();
      return;
    }
    if (!state.isOn) {
      // Closed while connecting.
      await connection.close();
      return;
    }
    _connection = connection;
    _messages = connection.messages.listen(
      _receive,
      onDone: () {
        if (_connection == connection) _lost();
      },
      onError: (Object _) {},
    );
    connection.send(HostHello(title: _title, room: state.room, key: _key));
  }

  void _receive(VoteMessage message) {
    switch (message) {
      case RoomOpened(:final room, :final key):
        final newRoom = room != state.room;
        _key = key;
        _retries = 0;
        state = state.copyWith(status: AudienceStatus.open, room: () => room);
        // A new room (the old one ended while away) gets the open vote.
        if (newRoom && _ask != null) _connection?.send(_ask!);
      case AudienceCount(:final count):
        state = state.copyWith(count: count);
      case VoteCounts(:final id, :final counts, :final voted)
          when id == state.voteId:
        state = state.copyWith(counts: () => counts, voted: voted);
      default:
        break;
    }
  }

  /// The connection was lost, or couldn't be made: tried again, waiting
  /// longer each time; a room that never opened gives up after a few.
  void _lost() {
    unawaited(_disconnect());
    if (!state.isOn) return;
    final hadRoom = state.room != null;
    if (!hadRoom && _retries >= 2) {
      state = state.copyWith(status: AudienceStatus.failed);
      return;
    }
    state = state.copyWith(
      status: hadRoom ? AudienceStatus.reconnecting : AudienceStatus.connecting,
    );
    final wait = Duration(seconds: math.min(10, 1 << _retries));
    _retries++;
    _retry = Timer(wait, () {
      if (state.isOn) unawaited(_connect());
    });
  }

  Future<void> _disconnect() async {
    _retry?.cancel();
    final messages = _messages;
    final connection = _connection;
    _messages = null;
    _connection = null;
    await messages?.cancel();
    await connection?.close();
  }
}

final audienceProvider = NotifierProvider<AudienceNotifier, Audience>(
  AudienceNotifier.new,
);
