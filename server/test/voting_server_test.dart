// The voting server with a real Player and phones over local WebSockets.
import 'dart:async';
import 'dart:io';

import 'package:nutria_fmv_protocol/nutria_fmv_protocol.dart';
import 'package:nutria_fmv_server/voting_server.dart';
import 'package:test/test.dart';

/// One end of a connection, reading the messages it gets in order.
class Client {
  Client._(this.socket) {
    socket.listen(
      (data) => _queue.add(VoteMessage.decode(data as String)!),
      onDone: () => _queue.close(),
    );
  }

  static Future<Client> connect(int port) async =>
      Client._(await WebSocket.connect('ws://localhost:$port/ws'));

  final WebSocket socket;
  final _queue = StreamController<VoteMessage>();
  late final _messages = StreamIterator(_queue.stream);

  void send(VoteMessage message) => socket.add(message.encode());

  /// The next message of type [T] (others before it are skipped).
  Future<T> next<T extends VoteMessage>() async {
    while (await _messages.moveNext().timeout(const Duration(seconds: 5))) {
      if (_messages.current case final T message) return message;
    }
    throw StateError('closed before a $T');
  }

  Future<void> close() => socket.close();
}

void main() {
  late VotingServer voting;
  late HttpServer http;

  setUp(() async {
    voting = VotingServer(
      webDir: 'web',
      hostGrace: const Duration(milliseconds: 300),
    );
    http = await voting.serve(port: 0, address: InternetAddress.loopbackIPv4);
  });

  tearDown(() => http.close(force: true));

  Future<(Client, String, String)> openRoom() async {
    final host = await Client.connect(http.port);
    host.send(const HostHello(title: 'Night'));
    final room = await host.next<RoomOpened>();
    expect((await host.next<AudienceCount>()).count, 0);
    return (host, room.room, room.key);
  }

  Future<Client> phone(String room, String voter) async {
    final client = await Client.connect(http.port);
    client.send(JoinRoom(room: room, voter: voter));
    return client;
  }

  test('a room counts its phones and their votes', () async {
    final (host, room, _) = await openRoom();
    expect(fmvIsRoomCode(room), isTrue);

    final a = await phone(room, 'a');
    expect((await a.next<Welcome>()).title, 'Night');
    expect((await host.next<AudienceCount>()).count, 1);
    final b = await phone(room, 'b');
    await b.next<Welcome>();
    expect((await host.next<AudienceCount>()).count, 2);

    host.send(const AskVote(id: 1, question: 'Go?', answers: ['Yes', 'No']));
    expect((await a.next<AskVote>()).answers, ['Yes', 'No']);
    expect((await host.next<VoteCounts>()).counts, [0, 0]);

    a.send(const CastVote(id: 1, answer: 1));
    expect((await host.next<VoteCounts>()).counts, [0, 1]);
    b.send(const CastVote(id: 1, answer: 1));
    final both = await host.next<VoteCounts>();
    expect(both.counts, [0, 2]);
    expect(both.voted, 2);
    // Changing a vote moves it.
    a.send(const CastVote(id: 1, answer: 0));
    expect((await host.next<VoteCounts>()).counts, [1, 1]);

    host.send(const EndVote(id: 1, picked: 0));
    expect((await b.next<EndVote>()).picked, 0);
    await Future.wait([host.close(), a.close(), b.close()]);
  });

  test(
      'votes for another vote, an unknown answer or a locked vote are '
      'ignored', () async {
    final (host, room, _) = await openRoom();
    final a = await phone(room, 'a');
    await a.next<Welcome>();
    host.send(const AskVote(id: 2, answers: ['Yes', 'No']));
    await a.next<AskVote>();
    a.send(const CastVote(id: 1, answer: 0));
    a.send(const CastVote(id: 2, answer: 5));
    host.send(const LockVote(id: 2));
    await a.next<LockVote>();
    a.send(const CastVote(id: 2, answer: 0));
    // The only counts are the ones sent when the vote opened.
    final counts = await host.next<VoteCounts>();
    expect(counts.counts, [0, 0]);
    host.send(const EndVote(id: 2));
    await a.next<EndVote>();
    await Future.wait([host.close(), a.close()]);
  });

  test(
      'a phone that reconnects keeps its vote, and a late one sees the '
      'open vote', () async {
    final (host, room, _) = await openRoom();
    host.send(const AskVote(id: 1, answers: ['Yes', 'No']));
    final a = await phone(room, 'a');
    final welcome = await a.next<Welcome>();
    expect(welcome.ask!.id, 1);
    a.send(const CastVote(id: 1, answer: 1));
    await host.next<VoteCounts>();
    await a.close();

    final again = await phone(room, 'a');
    expect((await again.next<Welcome>()).vote, 1);
    await Future.wait([host.close(), again.close()]);
  });

  test('a phone with a wrong code is told there is no room', () async {
    final a = await phone('ZZZZ', 'a');
    await a.next<NoRoom>();
  });

  test('the Player takes its room back with its key; else the room ends',
      () async {
    final (host, room, key) = await openRoom();
    final a = await phone(room, 'a');
    await a.next<Welcome>();
    await host.close();
    expect((await a.next<HostAway>()).away, isTrue);

    final back = await Client.connect(http.port);
    back.send(HostHello(title: 'Night', room: room, key: key));
    expect((await back.next<RoomOpened>()).room, room);
    expect((await back.next<AudienceCount>()).count, 1);
    expect((await a.next<HostAway>()).away, isFalse);

    // A wrong key opens a new room instead.
    final other = await Client.connect(http.port);
    other.send(HostHello(title: 'Day', room: room, key: 'wrong'));
    expect((await other.next<RoomOpened>()).room, isNot(room));

    await back.close();
    await a.next<HostAway>();
    await a.next<NoRoom>();
    expect(voting.rooms, isNot(contains(room)));
    await other.close();
  });

  test('serves the phone page for a room link and its files', () async {
    final client = HttpClient();
    Future<(int, String)> get(String path) async {
      final request = await client.get('localhost', http.port, path);
      final response = await request.close();
      final body =
          await response.transform(const SystemEncoding().decoder).join();
      return (response.statusCode, body);
    }

    expect((await get('/KXAP')).$2, contains('<title>Nutria FMV</title>'));
    expect((await get('/')).$1, 200);
    expect((await get('/app.js')).$2, contains("'use strict'"));
    expect((await get('/health')).$2, 'ok');
    expect((await get('/../pubspec.yaml')).$1, 404);
    expect((await get('/secret')).$1, 404);
    client.close();
  });
}
