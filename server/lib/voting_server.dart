// The voting server: rooms the Player opens, the phones in them, and their
// votes. Everything is kept in memory only: a room ends when its Player has
// been gone for a while, and nothing is written anywhere.
import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:nutria_fmv_protocol/nutria_fmv_protocol.dart';

/// Limits that keep one room or one visitor from using up the server.
const kMaxRooms = 2000;
const kMaxPhonesPerRoom = 2000;
const kMaxMessageLength = 64 * 1024;
const kMaxAnswers = 26;
const kMaxTextLength = 500;

/// Serves rooms over WebSockets (`/ws`), and the phone page from [webDir].
class VotingServer {
  VotingServer({
    required this.webDir,
    this.hostGrace = const Duration(minutes: 10),
    this.pingInterval = const Duration(seconds: 20),
    math.Random? random,
  }) : _random = random ?? math.Random.secure();

  /// The folder of the phone page (index.html, app.js, …).
  final String webDir;

  /// How long a room waits for its Player to come back.
  final Duration hostGrace;

  /// How often connections are checked (a lost phone is noticed then).
  final Duration pingInterval;

  final math.Random _random;
  final _rooms = <String, _Room>{};

  /// The open rooms' codes (for tests).
  Iterable<String> get rooms => _rooms.keys;

  /// Listens on [port] (0: any free one).
  Future<HttpServer> serve({int port = 8080, Object? address}) async {
    final server = await HttpServer.bind(
      address ?? InternetAddress.anyIPv4,
      port,
    );
    server.listen((request) => unawaited(_handle(request)));
    return server;
  }

  Future<void> _handle(HttpRequest request) async {
    final path = request.uri.path;
    try {
      if (path == '/ws' && WebSocketTransformer.isUpgradeRequest(request)) {
        final socket = await WebSocketTransformer.upgrade(request);
        socket.pingInterval = pingInterval;
        _connected(socket);
        return;
      }
      if (path == '/health') {
        request.response.write('ok');
        await request.response.close();
        return;
      }
      await _serveFile(request, path);
    } on Object {
      // A visitor that went away mid-request: nothing to do.
    }
  }

  static const _files = {
    '/app.js': ('app.js', 'text/javascript; charset=utf-8'),
    '/style.css': ('style.css', 'text/css; charset=utf-8'),
    '/icon.svg': ('icon.svg', 'image/svg+xml'),
  };

  Future<void> _serveFile(HttpRequest request, String path) async {
    final response = request.response;
    // The page itself for "/" and for a room's link ("/KXAP").
    final page = path == '/' || fmvIsRoomCode(path.substring(1).toUpperCase());
    final (name, type) = page
        ? ('index.html', 'text/html; charset=utf-8')
        : _files[path] ?? ('', '');
    final file = File('$webDir/$name');
    if (name.isEmpty || !file.existsSync()) {
      response.statusCode = HttpStatus.notFound;
      await response.close();
      return;
    }
    response.headers
      ..set(HttpHeaders.contentTypeHeader, type)
      ..set(HttpHeaders.cacheControlHeader, 'no-cache')
      ..set('X-Content-Type-Options', 'nosniff')
      ..set(
        'Content-Security-Policy',
        "default-src 'self'; connect-src 'self' wss: ws:; img-src 'self'",
      );
    await response.addStream(file.openRead());
    await response.close();
  }

  /// A new connection: its first message says whether it's a Player or a
  /// phone.
  void _connected(WebSocket socket) {
    _Room? room;
    var isHost = false;
    socket.listen(
      (data) {
        if (data is! String || data.length > kMaxMessageLength) return;
        final message = VoteMessage.decode(data);
        if (message == null) return;
        if (room == null) {
          if (message is HostHello) {
            room = _hostHello(socket, message);
            isHost = true;
          } else if (message is JoinRoom) {
            room = _join(socket, message);
          }
          return;
        }
        if (isHost) {
          room!.fromHost(message);
        } else {
          room!.fromPhone(socket, message);
        }
      },
      onDone: () {
        final left = room;
        if (left == null) return;
        if (isHost) {
          if (left.host == socket) _hostLeft(left);
        } else {
          left.phoneLeft(socket);
        }
      },
      cancelOnError: true,
    );
  }

  _Room? _hostHello(WebSocket socket, HostHello hello) {
    final title = _cut(hello.title);
    // Taken back after a lost connection.
    final old = _rooms[hello.room];
    if (old != null && old.key == hello.key) {
      old.hostBack(socket, title);
      return old;
    }
    if (_rooms.length >= kMaxRooms) {
      unawaited(socket.close(1013, 'Server full'));
      return null;
    }
    final room = _Room(
      code: _newCode(),
      key: [
        for (var i = 0; i < 16; i++) _random.nextInt(256),
      ].map((b) => b.toRadixString(16).padLeft(2, '0')).join(),
      title: title,
    );
    _rooms[room.code] = room;
    room.hostBack(socket, title);
    return room;
  }

  String _newCode() {
    while (true) {
      final code = String.fromCharCodes([
        for (var i = 0; i < 4; i++)
          kFmvRoomLetters.codeUnitAt(_random.nextInt(kFmvRoomLetters.length)),
      ]);
      if (!_rooms.containsKey(code)) return code;
    }
  }

  _Room? _join(WebSocket socket, JoinRoom join) {
    final room = _rooms[join.room.toUpperCase()];
    if (room == null || room.phoneCount >= kMaxPhonesPerRoom) {
      socket.add(const NoRoom().encode());
      unawaited(socket.close());
      return null;
    }
    room.join(socket, _cut(join.voter, 64));
    return room;
  }

  void _hostLeft(_Room room) {
    room.hostAway();
    room.expiry = Timer(hostGrace, () {
      if (room.host != null) return;
      _rooms.remove(room.code);
      room.close();
    });
  }
}

String _cut(String text, [int length = kMaxTextLength]) =>
    text.length > length ? text.substring(0, length) : text;

/// A room: its Player, its phones, and the vote open now.
class _Room {
  _Room({required this.code, required this.key, required this.title});

  final String code;
  final String key;
  String title;
  WebSocket? host;
  Timer? expiry;

  /// Each phone's connection and its voter id (a phone can reconnect, or
  /// be open twice, with the same id).
  final _phones = <WebSocket, String>{};

  AskVote? _ask;
  bool _locked = false;

  /// The votes in [_ask], by voter id.
  final _votes = <String, int>{};

  int get phoneCount => _phones.length;

  int get _audience => _phones.values.toSet().length;

  void _toPhones(VoteMessage message) {
    final text = message.encode();
    for (final phone in _phones.keys) {
      phone.add(text);
    }
  }

  void _toHost(VoteMessage message) => host?.add(message.encode());

  void _sendCounts() {
    final ask = _ask;
    if (ask == null) return;
    final counts = List.filled(ask.answers.length, 0);
    for (final answer in _votes.values) {
      counts[answer]++;
    }
    _toHost(VoteCounts(id: ask.id, counts: counts, voted: _votes.length));
  }

  void hostBack(WebSocket socket, String newTitle) {
    expiry?.cancel();
    final wasAway = host == null && _phones.isNotEmpty;
    host = socket;
    title = newTitle;
    socket
      ..add(RoomOpened(room: code, key: key).encode())
      ..add(AudienceCount(_audience).encode());
    _sendCounts();
    if (wasAway) _toPhones(const HostAway(away: false));
  }

  void hostAway() {
    host = null;
    _toPhones(const HostAway(away: true));
  }

  void fromHost(VoteMessage message) {
    switch (message) {
      case AskVote(:final id, :final question, :final answers):
        if (answers.isEmpty) return;
        final ask = AskVote(
          id: id,
          question: question == null ? null : _cut(question),
          answers: [for (final a in answers.take(kMaxAnswers)) _cut(a)],
        );
        _ask = ask;
        _locked = false;
        _votes.clear();
        _toPhones(ask);
        _sendCounts();
      case LockVote(:final id) when id == _ask?.id:
        _locked = true;
        _toPhones(message);
      case EndVote(:final id) when id == _ask?.id:
        _ask = null;
        _locked = false;
        _votes.clear();
        _toPhones(message);
      default:
        break;
    }
  }

  void join(WebSocket socket, String voter) {
    _phones[socket] = voter;
    final ask = _ask;
    socket.add(
      Welcome(
        title: title,
        ask: ask,
        locked: _locked,
        vote: ask == null ? null : _votes[voter],
        hostAway: host == null,
      ).encode(),
    );
    _toHost(AudienceCount(_audience));
  }

  void fromPhone(WebSocket socket, VoteMessage message) {
    final voter = _phones[socket];
    final ask = _ask;
    if (voter == null || ask == null || _locked) return;
    if (message case CastVote(:final id, :final answer)
        when id == ask.id && answer >= 0 && answer < ask.answers.length) {
      if (_votes[voter] == answer) return;
      _votes[voter] = answer;
      _sendCounts();
    }
  }

  void phoneLeft(WebSocket socket) {
    if (_phones.remove(socket) == null) return;
    // Its vote stays: the phone may be back in a moment.
    _toHost(AudienceCount(_audience));
  }

  /// The room ends: its phones are told.
  void close() {
    for (final phone in _phones.keys) {
      phone.add(const NoRoom().encode());
      unawaited(phone.close());
    }
    _phones.clear();
  }
}
