// Runs the story: which story is loaded, where the viewer is in it, and
// everything that happens while it plays (choices, music, pausing, saving,
// credits).
// The state itself is in playthrough_state.dart.
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nutria_fmv_playback/src/app/audience.dart';
import 'package:nutria_fmv_playback/src/app/music_runner.dart';
import 'package:nutria_fmv_playback/src/app/playthrough_state.dart';
import 'package:nutria_fmv_playback/src/app/settings.dart';
import 'package:nutria_fmv_playback/src/app/window.dart';
import 'package:nutria_fmv_playback/src/core/music_director.dart';
import 'package:nutria_fmv_playback/src/core/save_game.dart';
import 'package:nutria_fmv_playback/src/core/story.dart';
import 'package:nutria_fmv_playback/src/services/audio_engine.dart';
import 'package:nutria_fmv_playback/src/services/story_files.dart';
import 'package:nutria_fmv_playback/src/services/story_media.dart';
import 'package:nutria_fmv_playback/src/services/video_engine.dart';
import 'package:nutria_fmv_protocol/nutria_fmv_protocol.dart';

export 'package:nutria_fmv_playback/src/app/playthrough_state.dart';

/// Runs the story: one method per thing the viewer does, and the video
/// engine's events.
class PlaythroughNotifier extends Notifier<Playthrough>
    implements VideoListener {
  Story? _story;
  FmvVariableState? _variables;

  /// The variables as they were when the current video started (what a
  /// save stores, so loading plays that video again from the same state),
  /// and the nodes gone through by then.
  Map<String, Object> _variablesAtNode = const {};
  List<String> _visitedAtNode = const [];
  Map<String, int> _visitsAtNode = const {};

  /// The answers of the video playing that are offered (indices into its
  /// choices; those whose condition held when it started). Picks, votes
  /// and the default answer count among these.
  List<int> _offered = const [];
  MusicDirector _music = MusicDirector();
  int _lastPicked = 0;
  final _random = math.Random();
  int _votes = 0;

  VideoEngine get _video => ref.read(videoEngineProvider);
  AudioEngine get _audio => ref.read(audioEngineProvider);
  AudienceNotifier get _audience => ref.read(audienceProvider.notifier);
  StoryFiles get _files => ref.read(storyFilesProvider);

  /// The loaded story.
  Story? get story => _story;

  /// Where the loaded story's media are.
  StoryMedia get media => _media;
  StoryMedia _media = const PlainMedia();

  /// The variables' values now (their starting values outside a story), by
  /// name: what `$name` shows in texts.
  Map<String, Object> get variableValues =>
      _variables?.values ??
      {
        for (final MapEntry(:key, :value)
            in (_story?.project.variables ?? const {}).entries)
          key: value.initial,
      };

  /// The video node playing.
  FmvNode? get currentNode => _story?.node(state.nodeId);

  /// The answers offered for the video playing, in order.
  List<FmvChoice> get offeredChoices => [
    for (final i in _offered) currentNode!.choices![i],
  ];

  /// Whether [node] asks its question: it has answers, and at least one
  /// is offered. With none offered it plays like a video without answers
  /// and goes where its default answer leads.
  bool _asks(FmvNode node) => node.isBranched && _offered.isNotEmpty;

  @override
  Playthrough build() {
    ref.read(videoEngineProvider).listener = this;
    // Keep both engines at the viewer's volume.
    ref.listen(
      settingsProvider,
      (_, settings) => applyVolume(settings),
      fireImmediately: true,
    );
    ref.listen(audienceProvider, (_, audience) => _votesIn(audience));
    return const Playthrough();
  }

  // ---------------------------------------------------------------- story

  /// Asks for a story file and opens it.
  Future<void> openStory() async {
    final path = await _files.pickStory();
    if (path != null) await loadStory(path);
  }

  /// Opens the story at [path] (a .fmv or a .fmvpack) and shows its main
  /// menu.
  Future<void> loadStory(String path) async {
    final opened = await _files.openStory(path);
    final text = opened?.text;
    FmvProject? project;
    if (text != null) {
      try {
        project = FmvProject.decode(text);
      } on FmvFormatException {
        project = null;
      } on FormatException {
        project = null;
      }
    }
    if (project == null) {
      await opened?.media.close();
      state = state.copyWith(problem: () => path);
      return;
    }
    await openProject(project, opened!.media, storyPath: path);
  }

  /// Opens [project], a story already read, with its media in [media], and
  /// shows its main menu. [storyPath] names it: its saved game is kept
  /// under it. The Maker's Play mode plays its project this way.
  Future<void> openProject(
    FmvProject project,
    StoryMedia media, {
    required String storyPath,
  }) async {
    final path = storyPath;
    await _stopPlaying();
    await _media.close();
    _media = media;
    _story = Story(project);
    if (project.info.title case final title? when title.trim().isNotEmpty) {
      await ref.read(playerWindowProvider).setTitle(plainTextOf(title));
    }
    state = Playthrough(
      phase: Phase.menu,
      storyPath: path,
      savedAt: SaveGame.decode(_files.readSave(path))?.savedAt,
    );
    await _playMenuMusic();
  }

  FmvMusicTrack? get _menuMusic => _story?.project.menuMusic;

  FmvMusicTrack? get _pauseMenuMusic => _story?.project.pauseMenuMusic;

  Future<void> _playMenuMusic() async {
    if (_menuMusic case final music?) {
      await _run(MusicChannel.story, PlayMusic.of(music));
    }
  }

  /// Starts the story from the beginning, or from [save].
  Future<void> start({SaveGame? save}) async {
    final story = _story;
    if (story == null) return;
    final variables = FmvVariableState(story.project.variables);
    if (save != null) {
      variables.restore(save.values);
      variables.visited.addAll(save.visited);
      variables.visits.addAll(save.visits);
    }
    _variables = variables;
    _lastPicked = save?.lastPicked ?? 0;
    _music = MusicDirector(story.project.musicTracks);
    await _audio.stop(
      MusicChannel.story,
      fadeOutMs: _menuMusic?.fadeOutMs ?? 0,
    );
    final first = save != null && story.node(save.nodeId) != null
        ? save.nodeId
        : story.resolve(story.startId, variables);
    await _enter(first);
  }

  /// Loads the story's saved game.
  Future<void> loadSave() async {
    final path = state.storyPath;
    if (path == null) return;
    final save = SaveGame.decode(_files.readSave(path));
    if (save != null) await start(save: save);
  }

  /// Saves the current place (the video playing restarts when loaded).
  Future<void> save() async {
    final path = state.storyPath;
    final nodeId = state.nodeId;
    if (path == null || nodeId == null) return;
    final now = DateTime.now();
    await _files.writeSave(
      path,
      SaveGame(
        nodeId: nodeId,
        values: _variablesAtNode,
        visited: _visitedAtNode,
        visits: _visitsAtNode,
        lastPicked: _lastPicked,
        savedAt: now,
      ).encode(),
    );
    state = state.copyWith(savedAt: () => now);
  }

  /// Back to the main menu.
  Future<void> toMenu() async {
    await _stopPlaying();
    state = Playthrough(
      phase: _story == null ? Phase.noStory : Phase.menu,
      storyPath: state.storyPath,
      savedAt: state.savedAt,
    );
    await _playMenuMusic();
  }

  Future<void> _stopPlaying() async {
    await _video.stop();
    final stops = _music.stopAll();
    await _run(MusicChannel.story, stops.story);
    await _run(MusicChannel.pause, stops.pause);
    // The menus' music, if it was playing.
    await _audio.stop(MusicChannel.story);
    await _audio.stop(MusicChannel.pauseMenu);
  }

  // -------------------------------------------------------------- playing

  Future<void> _enter(String? nodeId) async {
    final story = _story!;
    final node = story.node(nodeId);
    if (node == null) {
      await toMenu();
      return;
    }
    final variables = _variables!;
    _variablesAtNode = Map.of(variables.values);
    _visitedAtNode = [...variables.visited];
    _visitsAtNode = Map.of(variables.visits);
    variables.visit(nodeId!);
    _offered = story.offered(node, variables);
    state = state.copyWith(
      phase: Phase.playing,
      nodeId: () => nodeId,
      position: Duration.zero,
      duration: Duration.zero,
      choicesShown: false,
      picked: () => null,
      pickedByDefault: false,
      waitingAtEnd: false,
      paused: false,
      settingsOpen: false,
      savesOpen: false,
      leaving: false,
      voteId: () => null,
      tie: () => null,
    );
    await _run(MusicChannel.story, _music.enterVideo(node));
    final video = node.video;
    if (video == null) {
      // Nothing to show: go on as if it had played.
      onCompleted();
      return;
    }
    await _video.play(_media.playable(video));
    await _video.preload({
      for (final id in story.upcoming(node, variables))
        if (story.node(id)?.video case final next?) _media.playable(next),
    });
  }

  @override
  void onPosition(Duration position, Duration duration) {
    final node = currentNode;
    if (node == null || state.phase != Phase.playing) return;
    state = state.copyWith(position: position, duration: duration);
    final remaining = duration - position;
    if (_asks(node) &&
        !state.choicesShown &&
        duration > Duration.zero &&
        remaining.inMilliseconds <= _showAnswersBefore(node)) {
      _showChoices(node);
    }
  }

  /// The story's voting, when an audience is in the room to vote.
  FmvVoting? get _voting =>
      ref.read(audienceProvider).isOn ? _story?.project.voting : null;

  /// [node]'s settings as it plays: while an audience votes and the story
  /// gives them time, its answers have no timer and wait at the end.
  FmvSettings settingsOf(FmvNode node) {
    final settings = _story!.settingsOf(node);
    if (!_asks(node) || !(_voting?.waitForVotes ?? false)) return settings;
    return settings.withOverrides(
      const FmvOverrides(pauseOnEnd: true, showTimer: false),
    );
  }

  /// How long before the end of [node]'s video its answers appear.
  int _showAnswersBefore(FmvNode node) {
    final settings = settingsOf(node);
    return fmvAnswersLeadMs(
      selectionTimeMs: settings.selectionTimeMs,
      pauseOnEnd: settings.pauseOnEnd,
      fadeInMs: _story!.project.choiceScreenOf(node).fadeInMs,
    );
  }

  void _showChoices(FmvNode node) {
    // The audience votes on them, if it's in the room.
    if (_voting != null) {
      final id = ++_votes;
      String show(String text) => fmvInterpolate(text, variableValues);
      _audience.ask(
        id,
        switch (node.question) {
          final q? => show(q),
          null => null,
        },
        [for (final c in offeredChoices) show(c.text)],
      );
      state = state.copyWith(choicesShown: true, voteId: () => id);
    } else {
      state = state.copyWith(choicesShown: true);
    }
    final commands = _music.choicesAppear(
      node,
      _story!.project.choiceScreenOf(node),
    );
    _run(MusicChannel.story, commands.story);
    _run(MusicChannel.pause, commands.pause);
  }

  /// Whether the person at the computer can pick answer [index] now: not
  /// while the audience's vote decides (unless they settle a tie).
  bool canPick(int index) {
    if (state.tie case final tie?) return tie.contains(index);
    return !state.voting || _voting?.decision != FmvVoteDecision.hostEndsVoting;
  }

  /// The viewer (the person at the computer) picks answer [index].
  void pick(int index) {
    if (canPick(index)) _take(index);
  }

  /// Ends the audience's vote now: the votes decide (see [_closeVote]).
  void endVoting() {
    if (state.voting && state.choicesShown && state.picked == null) {
      if (state.tie == null) _closeVote();
    }
  }

  /// New votes: with "everyone has voted", the vote closes once all the
  /// phones in the room have voted.
  void _votesIn(Audience audience) {
    if (!state.voting ||
        audience.voteId != state.voteId ||
        state.picked != null ||
        state.tie != null ||
        _voting?.decision != FmvVoteDecision.everyoneVoted) {
      return;
    }
    if (audience.count > 0 && audience.voted >= audience.count) _closeVote();
  }

  /// The audience's vote decides: the answer with the most votes. A tie
  /// (or a vote nobody took part in) goes to the node's default answer
  /// among the tied ones, or to the person at the computer.
  void _closeVote() {
    final node = currentNode;
    final id = state.voteId;
    if (node == null || id == null) return;
    final audience = ref.read(audienceProvider);
    final counts = audience.voteId == id && audience.counts != null
        ? audience.counts!
        : List.filled(_offered.length, 0);
    final leaders = fmvVoteLeaders(counts);
    if (leaders.length == 1) {
      _take(leaders.single);
      return;
    }
    if (_voting?.ties == FmvVoteTies.host) {
      _audience.lock(id);
      state = state.copyWith(tie: () => leaders);
      return;
    }
    final choice = fmvBreakTie(
      leaders,
      settingsOf(node).defaultSelection,
      lastPicked: _lastPicked,
      random: _random,
    );
    _take(choice, byDefault: audience.voted == 0);
  }

  /// Answer [index] is taken.
  void _take(int index, {bool byDefault = false}) {
    final node = currentNode;
    final count = _offered.length;
    if (node == null ||
        !state.choicesShown ||
        state.picked != null ||
        index < 0 ||
        index >= count) {
      return;
    }
    if (state.voteId case final id?) _audience.end(id, index);
    _lastPicked = index;
    // The answers fade out at once; the video plays on to its end (or, if
    // it waits there, the next one starts once they have gone).
    state = state.copyWith(
      picked: () => index,
      pickedByDefault: byDefault,
      leaving: true,
      tie: () => null,
    );
    _choiceMade();
    if (state.waitingAtEnd) {
      // The answer screen fades out first.
      final fade = _story!.project.choiceScreenOf(node).fadeOutMs;
      if (fade <= 0) {
        _advance();
        return;
      }
      Future<void>.delayed(Duration(milliseconds: fade), () {
        if (currentNode == node && state.leaving) _advance();
      });
    }
  }

  /// Goes on after a video that waits at its end (no answers); with
  /// answers the audience votes on and the person at the computer ends the
  /// vote, ends it.
  void continueAtEnd() {
    final node = currentNode;
    if (node == null) return;
    if (_asks(node)) {
      if (_voting?.decision == FmvVoteDecision.hostEndsVoting) endVoting();
      return;
    }
    if (state.waitingAtEnd) _advance();
  }

  // -------------------------------------------------------------- credits

  /// The menu's Credits button: its credits screen, or its video (full
  /// window, the menu's music paused). `false` when it links neither (an
  /// older story): the Player shows its own.
  bool openCredits() {
    final project = _story?.project;
    if (project == null || state.phase != Phase.menu) return false;
    final button = project.menuScreen.elements
        .where((e) => e.kind == 'credits')
        .firstOrNull;
    if (button?.screen case final id? when project.screens.containsKey(id)) {
      state = state.copyWith(creditsScreen: () => id);
      return true;
    }
    if (button?.video case final path?) {
      state = state.copyWith(creditsVideo: true);
      _audio.pauseChannel(MusicChannel.story);
      _video.play(_media.playable(path));
      return true;
    }
    return false;
  }

  /// Back to the menu from the credits (the video skipped or ended).
  void closeCredits() {
    if (!state.creditsOpen) return;
    if (state.creditsVideo) {
      _video.stop();
      _audio.resumeChannel(MusicChannel.story);
    }
    state = state.copyWith(creditsScreen: () => null, creditsVideo: false);
  }

  @override
  void onCompleted() {
    if (state.creditsVideo) {
      closeCredits();
      return;
    }
    final node = currentNode;
    if (node == null || state.phase != Phase.playing) return;
    _run(MusicChannel.story, _music.videoEnded());
    final waits = settingsOf(node).pauseOnEnd;
    if (_asks(node)) {
      // A video shorter than the choosing time shows its answers now.
      if (!state.choicesShown) _showChoices(node);
      if (state.picked == null && state.voting) {
        // The time is up: the votes decide, unless the video waits for
        // them (or for the person at the computer to settle a tie).
        if (!waits && state.tie == null) _closeVote();
        if (state.picked == null) {
          state = state.copyWith(waitingAtEnd: true);
          return;
        }
      } else if (state.picked == null) {
        if (waits) {
          state = state.copyWith(waitingAtEnd: true);
          return;
        }
        final choice = _story!.defaultChoice(
          node,
          count: _offered.length,
          lastPicked: _lastPicked,
          random: _random,
        );
        _lastPicked = choice;
        state = state.copyWith(picked: () => choice, pickedByDefault: true);
        _choiceMade();
      }
    } else if (waits) {
      state = state.copyWith(waitingAtEnd: true);
      return;
    }
    _advance();
  }

  void _advance() {
    final node = currentNode!;
    final story = _story!;
    // The answer taken, among all of the node's; with none offered, the
    // one its default selection takes among all.
    final choice = switch (state.picked) {
      final picked? when picked < _offered.length => _offered[picked],
      _ when _offered.isEmpty && node.isBranched => story.defaultChoice(
        node,
        count: node.choices!.length,
        lastPicked: _lastPicked,
        random: _random,
      ),
      _ => 0,
    };
    _enter(story.resolve(story.nextOf(node, choice), _variables!));
  }

  /// Opens the pause menu: the video and its music pause, and the pause
  /// menu's own music (if the story has one) plays.
  void pause() {
    if (state.phase != Phase.playing || state.paused) return;
    _video.pause();
    _audio.pauseAll();
    if (_pauseMenuMusic case final music?) {
      _run(MusicChannel.pauseMenu, PlayMusic.of(music));
    }
    state = state.copyWith(paused: true);
  }

  /// Closes the pause menu and plays on.
  void resume() {
    if (!state.paused) return;
    state = state.copyWith(
      paused: false,
      settingsOpen: false,
      savesOpen: false,
    );
    _audio.stop(
      MusicChannel.pauseMenu,
      fadeOutMs: _pauseMenuMusic?.fadeOutMs ?? 0,
    );
    _video.resume();
    _audio.resumeAll();
  }

  void togglePause() => state.paused ? resume() : pause();

  void openSettings() => state = state.copyWith(settingsOpen: true);

  void closeSettings() => state = state.copyWith(settingsOpen: false);

  /// Opens the saved games (to load one).
  void openSaves() => state = state.copyWith(savesOpen: true);

  void closeSaves() => state = state.copyWith(savesOpen: false);

  /// Applies the viewer's volume to both engines.
  void applyVolume(PlayerSettings settings) {
    _video.setVolume(settings.volume);
    _audio.setVolume(settings.volume);
  }

  /// An answer is taken: the music while choosing fades, the story's goes
  /// on.
  void _choiceMade() {
    final commands = _music.choiceMade();
    _run(MusicChannel.pause, commands.pause);
    _run(MusicChannel.story, commands.story);
  }

  Future<void> _run(MusicChannel channel, MusicCommand? command) =>
      runMusicCommand(
        _audio,
        _media,
        channel,
        command,
        onFinished: _music.trackFinished,
      );
}

final playthroughProvider = NotifierProvider<PlaythroughNotifier, Playthrough>(
  PlaythroughNotifier.new,
);
