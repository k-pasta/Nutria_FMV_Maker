// The connection to the voting server, behind an interface (tests use a
// fake), and where the server is.
import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nutria_fmv_protocol/nutria_fmv_protocol.dart';

/// The voting server everyone uses, unless the app or the
/// `NUTRIA_VOTING_SERVER` environment variable names another (anyone can
/// run their own: see server/README.md).
const kDefaultVotingServer = 'https://join.nutria.rigascg.com';

/// How long connecting may take: a free server that was asleep takes about
/// a minute to wake.
const kVotingConnectTimeout = Duration(seconds: 90);

/// An open connection to the voting server.
abstract interface class VotingConnection {
  /// The messages the server sends; done when the connection is lost.
  Stream<VoteMessage> get messages;

  void send(VoteMessage message);

  Future<void> close();
}

/// Opens connections to the voting server.
typedef VotingConnector = Future<VotingConnection> Function(Uri server);

/// A [VotingConnection] over a WebSocket.
class _SocketConnection implements VotingConnection {
  _SocketConnection(this._socket);

  final WebSocket _socket;

  @override
  late final Stream<VoteMessage> messages = _socket
      .where((data) => data is String)
      .map((data) => VoteMessage.decode(data as String))
      .where((m) => m != null)
      .cast<VoteMessage>();

  @override
  void send(VoteMessage message) => _socket.add(message.encode());

  @override
  Future<void> close() => _socket.close();
}

Future<VotingConnection> _connect(Uri server) async {
  final socket = await WebSocket.connect(
    '${fmvVotingSocket(server)}',
  ).timeout(kVotingConnectTimeout);
  socket.pingInterval = const Duration(seconds: 20);
  return _SocketConnection(socket);
}

/// Opens connections (overridden in tests).
final votingConnectorProvider = Provider<VotingConnector>((ref) => _connect);

/// Where the voting server is.
final votingServerProvider = Provider<Uri>(
  (ref) => Uri.parse(
    Platform.environment['NUTRIA_VOTING_SERVER'] ?? kDefaultVotingServer,
  ),
);

/// Whether this app offers playing with an audience (not on Android yet).
final audienceAvailableProvider = Provider<bool>((ref) => true);
