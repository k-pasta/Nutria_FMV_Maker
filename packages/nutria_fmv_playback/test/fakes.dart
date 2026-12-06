// Fakes of the Player's engines, files and voting server, for its tests.
import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:nutria_fmv_playback/src/services/audio_engine.dart';
import 'package:nutria_fmv_playback/src/services/story_files.dart';
import 'package:nutria_fmv_playback/src/services/story_media.dart';
import 'package:nutria_fmv_playback/src/services/video_engine.dart';
import 'package:nutria_fmv_playback/src/services/voting_connection.dart';
import 'package:nutria_fmv_protocol/nutria_fmv_protocol.dart';

class FakeVideo implements VideoEngine {
  VideoListener? _listener;
  final played = <String>[];
  Set<String> preloaded = {};
  bool paused = false;

  @override
  set listener(VideoListener? listener) => _listener = listener;

  /// Pretends the video is at [position] of [length].
  void at(Duration position, Duration length) =>
      _listener!.onPosition(position, length);

  void finish() => _listener!.onCompleted();

  @override
  Future<void> play(String path) async => played.add(path);

  @override
  Future<void> preload(Set<String> paths) async => preloaded = paths;

  @override
  void pause() => paused = true;

  @override
  void resume() => paused = false;

  @override
  Future<void> stop() async {}

  @override
  void setVolume(double volume) {}

  @override
  Widget view(BoxFit fit) => const SizedBox();
}

class FakeAudio implements AudioEngine {
  final log = <String>[];

  @override
  Future<void> play(
    MusicChannel channel,
    String path, {
    required bool loop,
    double volume = 1,
    int fadeInMs = 0,
    int replaceFadeOutMs = 0,
    void Function()? onFinished,
  }) async => log.add('${channel.name} play $path');

  @override
  void pauseChannel(MusicChannel channel) => log.add('${channel.name} pause');

  @override
  void resumeChannel(MusicChannel channel) => log.add('${channel.name} resume');

  @override
  Future<void> stop(MusicChannel channel, {int fadeOutMs = 0}) async =>
      log.add('${channel.name} stop');

  @override
  void pauseAll() {}

  @override
  void resumeAll() {}

  @override
  void setVolume(double volume) {}
}

class FakeFiles implements StoryFiles {
  final files = <String, String>{};
  final saves = <String, String>{};
  final settings = <String, String>{};

  @override
  Future<String?> pickStory() async => null;

  @override
  Future<String?> readText(String path) async => files[path];

  @override
  Future<({String text, StoryMedia media})?> openStory(String path) async {
    final text = files[path];
    return text == null ? null : (text: text, media: const PlainMedia());
  }

  @override
  String? readSave(String storyPath) => saves[storyPath];

  @override
  Future<void> writeSave(String storyPath, String save) async =>
      saves[storyPath] = save;

  @override
  String? readSetting(String key) => settings[key];

  @override
  Future<void> writeSetting(String key, String value) async =>
      settings[key] = value;
}

/// The voting server as the Player sees it: what it was sent, and
/// messages to send back.
class FakeServer {
  final sent = <VoteMessage>[];
  var connections = 0;
  StreamController<VoteMessage>? _current;

  Future<VotingConnection> connect(Uri server) async {
    connections++;
    final messages = StreamController<VoteMessage>();
    _current = messages;
    return _FakeConnection(this, messages);
  }

  void reply(VoteMessage message) => _current!.add(message);

  /// The connection drops.
  Future<void> drop() => _current!.close();

  T last<T extends VoteMessage>() => sent.whereType<T>().last;
}

class _FakeConnection implements VotingConnection {
  _FakeConnection(this.server, this._messages);

  final FakeServer server;
  final StreamController<VoteMessage> _messages;

  @override
  Stream<VoteMessage> get messages => _messages.stream;

  @override
  void send(VoteMessage message) => server.sent.add(message);

  @override
  Future<void> close() async {
    if (!_messages.isClosed) await _messages.close();
  }
}
