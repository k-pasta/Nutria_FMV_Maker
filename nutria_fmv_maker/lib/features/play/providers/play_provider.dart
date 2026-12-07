// Play mode: the open project played inside the Maker, from its start or
// from a node, by the same playback package as the Player.
import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nutria_fmv_maker/core/document/node.dart';
import 'package:nutria_fmv_maker/core/protocol/fmv_exporter.dart';
import 'package:nutria_fmv_maker/features/preferences/providers/preferences_provider.dart';
import 'package:nutria_fmv_maker/features/project/providers/document_provider.dart';
import 'package:nutria_fmv_maker/features/selection/providers/selection_provider.dart';
import 'package:nutria_fmv_maker/services/play_media.dart';
import 'package:nutria_fmv_maker/services/window_service.dart';
import 'package:nutria_fmv_playback/nutria_fmv_playback.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'play_provider.g.dart';

/// More overrides for each play session's providers: tests give fake video
/// and audio engines.
@Riverpod(keepAlive: true)
List<Override> playOverrides(Ref ref) => const [];

/// A story playing in Play mode.
@immutable
class PlaySession {
  const PlaySession({
    required this.container,
    required this.from,
    required this.nodeIds,
    this.fullScreen = false,
    this.infoShown = true,
  });

  /// The playback package's providers, for this run only: disposing it
  /// stops the video and the music.
  final ProviderContainer container;

  /// The node it was played from, or `null` from the start.
  final String? from;

  /// The editor's id of each exported node, by exported id.
  final Map<String, String> nodeIds;

  /// The story fills the screen (otherwise the window below the menu bar).
  final bool fullScreen;

  /// The playing node and the variables are shown in a corner.
  final bool infoShown;

  PlaySession copyWith({bool? fullScreen, bool? infoShown}) => PlaySession(
    container: container,
    from: from,
    nodeIds: nodeIds,
    fullScreen: fullScreen ?? this.fullScreen,
    infoShown: infoShown ?? this.infoShown,
  );
}

/// The play session, or `null` while editing.
@Riverpod(keepAlive: true)
class PlayMode extends _$PlayMode {
  /// Whether the corner info shows, kept from one session to the next.
  bool _infoShown = true;

  @override
  PlaySession? build() {
    // Another project was opened: what played was the old one.
    ref.listen(documentProvider.select((d) => d.generation), (_, _) => stop());
    return null;
  }

  /// Plays the open project as it is now (saved or not): from its start,
  /// with its main menu, or from node [from] (a video or logic node),
  /// straight into it with the variables at their starting values. Returns
  /// `false` when nothing would play.
  Future<bool> start({String? from}) async {
    final document = ref.read(documentProvider);
    final start = switch (document.document.nodes[from]) {
      null || OriginNode() || CommentNode() => null,
      _ => from,
    };
    final export = exportFmv(
      document.document,
      allowSingleChoice: ref.read(preferencesProvider).allowNoBrainers,
      from: start,
    );
    if (export.project.nodes.isEmpty) return false;
    final fullScreen = state?.fullScreen ?? false;
    _end(leaveFullScreen: false);
    final container = ProviderContainer(
      overrides: [
        // The viewer's volume and subtitles, and saved games, are kept in
        // the Maker's own preferences.
        storyFilesProvider.overrideWithValue(
          LocalStoryFiles(ref.read(sharedPreferencesProvider)),
        ),
        playerWindowProvider.overrideWithValue(_MakerWindow(this)),
        canOpenStoriesProvider.overrideWithValue(false),
        // The Player is for playing with an audience.
        audienceAvailableProvider.overrideWithValue(false),
        ...ref.read(playOverridesProvider),
      ],
    );
    state = PlaySession(
      container: container,
      from: start,
      nodeIds: {
        for (final MapEntry(:key, :value) in export.ids.entries) value: key,
      },
      fullScreen: fullScreen,
      infoShown: _infoShown,
    );
    final playthrough = container.read(playthroughProvider.notifier);
    // Saved games are per project and per starting point: exported ids
    // differ between them.
    await playthrough.openProject(
      export.project,
      const ImportedMedia(),
      storyPath: '${document.savePath ?? ''}#${start ?? ''}',
    );
    if (start != null && identical(state?.container, container)) {
      await playthrough.start();
    }
    return true;
  }

  /// Stops playing, selects the node that was playing and returns its id
  /// (`null` if none was, as on the main menu).
  String? stop() {
    final session = state;
    if (session == null) return null;
    final playing = session.container.read(playthroughProvider).nodeId;
    _end(leaveFullScreen: true);
    final id = session.nodeIds[playing];
    if (id != null) ref.read(selectionProvider.notifier).selectOnly(id);
    return id;
  }

  void _end({required bool leaveFullScreen}) {
    final session = state;
    if (session == null) return;
    if (leaveFullScreen && session.fullScreen) {
      unawaited(ref.read(windowControlsProvider).setFullScreen(false));
    }
    state = null;
    // After the frame that takes the story off screen, so nothing shown
    // still reads it.
    unawaited(
      WidgetsBinding.instance.endOfFrame.then(
        (_) => session.container.dispose(),
      ),
    );
  }

  /// Whether the story fills the screen.
  bool get _fullScreen => state?.fullScreen ?? false;

  /// Shows or hides the playing node and the variables.
  void toggleInfo() {
    final session = state;
    if (session == null) return;
    _infoShown = !session.infoShown;
    state = session.copyWith(infoShown: _infoShown);
  }

  Future<void> _setFullScreen(bool on) async {
    final session = state;
    if (session == null || session.fullScreen == on) return;
    state = session.copyWith(fullScreen: on);
    await ref.read(windowControlsProvider).setFullScreen(on);
  }
}

/// The Maker's window, as the story sees it: full screen is the Maker's,
/// and quitting (the story's Quit button) ends Play mode.
class _MakerWindow implements PlayerWindow {
  _MakerWindow(this._mode);

  final PlayMode _mode;

  @override
  Future<void> setTitle(String title) async {}

  @override
  Future<bool> isFullScreen() async => _mode._fullScreen;

  @override
  Future<void> setFullScreen(bool fullScreen) =>
      _mode._setFullScreen(fullScreen);

  @override
  Future<void> quit() async => _mode.stop();
}
