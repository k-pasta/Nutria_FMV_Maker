// The designer's playback of an answer screen: from the moment the answers
// appear, with the preview's settings (choosing time, timer, waiting at the
// end, default answer, fades) and the preview node's video behind, picked
// with the mouse, the keys (shared with the Player) or left to the timer.
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:nutria_fmv_maker/core/document/screen.dart';
import 'package:nutria_fmv_maker/core/protocol/fmv_exporter.dart';
import 'package:nutria_fmv_maker/features/project/providers/document_selectors.dart';
import 'package:nutria_fmv_maker/features/screens/providers/screens_provider.dart';
import 'package:nutria_fmv_maker/features/screens/widgets/designer_content.dart';
import 'package:nutria_fmv_maker/features/screens/widgets/screen_stage.dart';
import 'package:nutria_fmv_maker/features/video_preview/providers/video_preview_provider.dart';
import 'package:nutria_fmv_maker/l10n/generated/app_localizations.dart';
import 'package:nutria_fmv_protocol/nutria_fmv_protocol.dart';
import 'package:nutria_fmv_screens/nutria_fmv_screens.dart';

/// How long an answer picked by the timer stays (blinking) before the
/// screen goes, so the designer sees which it was.
const kDefaultPickShownMs = 700;

/// The pause after the screen has gone, before the playback starts again.
const kPlaybackRestartMs = 1200;

/// Where a playback is at [t] (milliseconds since the answers appeared):
/// pure, so the timeline is tested without a clock.
typedef PlaybackFrame = ({
  /// How far the screen is in (0 to 1).
  double visibility,

  /// The timer's share left, or `null` when it isn't shown.
  double? timeLeft,

  /// The video has ended and waits for an answer.
  bool waiting,

  /// The playback is over and starts again.
  bool done,
});

/// The timeline of one playback, as the Player runs it: the answers appear
/// [selectionMs] before the video ends (or, for a video that waits with no
/// choosing time, the fade-in before), fade in over [fadeInMs], and fade
/// out over [fadeOutMs] as soon as the viewer picks (a pick by the timer
/// stays [kDefaultPickShownMs] first). The run is over once the video has
/// ended and the screen has gone.
PlaybackFrame playbackFrame({
  required int t,
  required int selectionMs,
  required bool pauseOnEnd,
  required bool showTimer,
  required int fadeInMs,
  required int fadeOutMs,
  int? pickedAt,
  bool byDefault = false,
}) {
  final videoEnd = videoEndOf(
    selectionMs: selectionMs,
    pauseOnEnd: pauseOnEnd,
    fadeInMs: fadeInMs,
  );
  final leaveAt = pickedAt == null
      ? null
      : pickedAt + (byDefault ? kDefaultPickShownMs : 0);
  final double visibility;
  if (leaveAt != null && t >= leaveAt) {
    visibility = fadeOutMs > 0 ? 1 - (t - leaveAt) / fadeOutMs : 0;
  } else {
    visibility = fadeInMs > 0 ? t / fadeInMs : 1;
  }
  return (
    visibility: visibility.clamp(0.0, 1.0),
    timeLeft: fmvTimeLeft(
      showTimer: showTimer,
      selectionTimeMs: selectionMs,
      remainingMs: videoEnd - t,
      picked: pickedAt != null,
      waiting: t >= videoEnd,
    ),
    waiting: pickedAt == null && pauseOnEnd && t >= videoEnd,
    done:
        leaveAt != null &&
        t >=
            math.max(videoEnd, leaveAt + math.max(0, fadeOutMs)) +
                kPlaybackRestartMs,
  );
}

/// When the video ends, in milliseconds after the answers appear (the
/// protocol's rule, as the Player plays it).
int videoEndOf({
  required int selectionMs,
  required bool pauseOnEnd,
  required int fadeInMs,
}) => fmvAnswersLeadMs(
  selectionTimeMs: selectionMs,
  pauseOnEnd: pauseOnEnd,
  fadeInMs: fadeInMs,
);

/// Plays the answer screen being designed over [backdrop] (and the preview
/// node's video, while the backdrop shows the node), again and again until
/// stopped.
class ChoicePlayback extends ConsumerStatefulWidget {
  const ChoicePlayback({super.key, required this.backdrop});

  final Widget backdrop;

  @override
  ConsumerState<ChoicePlayback> createState() => _ChoicePlaybackState();
}

class _ChoicePlaybackState extends ConsumerState<ChoicePlayback>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  final _random = math.Random();

  /// Milliseconds since the answers appeared.
  int _t = 0;
  Duration _runStart = Duration.zero;
  int? _picked;
  int? _pickedAt;
  bool _byDefault = false;
  int _lastPicked = 0;

  /// Counts the runs: each starts with no answer highlighted.
  int _run = 0;

  /// Gamepad actions, shared by the runs.
  late final Stream<ScreenInputAction> _gamepad = ref.read(
    gamepadInputProvider,
  )();

  PreviewPlayer? _player;
  String? _videoPath;
  bool _videoStarted = false;

  @override
  void initState() {
    super.initState();
    unawaited(_ticker.start());
  }

  @override
  void dispose() {
    _ticker.dispose();
    _player?.status.removeListener(_onVideoStatus);
    _player?.dispose();
    super.dispose();
  }

  PreviewSetup get _setup => ref.read(previewSetupProvider);

  void _tick(Duration elapsed) {
    final settings = _setup.settings;
    final screen = ref.read(designedScreenProvider);
    final t = (elapsed - _runStart).inMilliseconds;
    final videoEnd = videoEndOf(
      selectionMs: settings.selectionTimeMs,
      pauseOnEnd: settings.pauseOnEnd,
      fadeInMs: screen.fadeInMs,
    );
    if (_picked == null && !settings.pauseOnEnd && t >= videoEnd) {
      _picked = fmvDefaultChoice(
        FmvDefaultSelection.values.byName(settings.defaultSelection.name),
        _answerCount,
        lastPicked: _lastPicked,
        random: _random,
      );
      _byDefault = true;
      _pickedAt = t;
    }
    final frame = _frame(t);
    if (frame.done) {
      _runStart = elapsed;
      _picked = null;
      _pickedAt = null;
      _byDefault = false;
      _t = 0;
      _run++;
      _restartVideo();
    } else {
      _t = t;
    }
    setState(() {});
  }

  PlaybackFrame _frame(int t) {
    final settings = _setup.settings;
    final screen = ref.read(designedScreenProvider);
    return playbackFrame(
      t: t,
      selectionMs: settings.selectionTimeMs,
      pauseOnEnd: settings.pauseOnEnd,
      showTimer: settings.showTimer,
      fadeInMs: screen.fadeInMs,
      fadeOutMs: screen.fadeOutMs,
      pickedAt: _pickedAt,
      byDefault: _byDefault,
    );
  }

  int _answerCount = 0;

  void _pick(int index) {
    if (_picked != null) return;
    setState(() {
      _picked = index;
      _pickedAt = _t;
      _byDefault = false;
      _lastPicked = index;
    });
  }

  // ---------------------------------------------------------------- video

  /// Plays [path] from the moment the answers appear, in a player of its
  /// own (the preview panel's keeps its file).
  void _useVideo(String? path) {
    if (path == _videoPath) return;
    _videoPath = path;
    _videoStarted = false;
    if (path == null) {
      unawaited(_player?.stop());
      return;
    }
    final player = _player ??= ref.read(playbackPlayerFactoryProvider)();
    if (player == null) return;
    player.status.removeListener(_onVideoStatus);
    player.status.addListener(_onVideoStatus);
    unawaited(player.open(path));
  }

  /// Once the video's length is known: jumps to where the answers appear
  /// and plays.
  void _onVideoStatus() {
    final player = _player;
    if (player == null || _videoStarted) return;
    if (player.status.value.duration == Duration.zero) return;
    _videoStarted = true;
    _restartVideo();
  }

  void _restartVideo() {
    final player = _player;
    if (player == null || !_videoStarted) return;
    final settings = _setup.settings;
    final lead = videoEndOf(
      selectionMs: settings.selectionTimeMs,
      pauseOnEnd: settings.pauseOnEnd,
      fadeInMs: ref.read(designedScreenProvider).fadeInMs,
    );
    final status = player.status.value;
    unawaited(
      player.seek(status.duration - Duration(milliseconds: lead + _t)).then((
        _,
      ) async {
        if (!player.status.value.playing) await player.playOrPause();
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final doc = ref.watch(projectDocumentProvider);
    final screen = ref.watch(designedScreenProvider);
    final setup = ref.watch(previewSetupProvider);
    final backdrop = ref.watch(designerBackdropProvider).kind;
    final videoPath = backdrop == DesignerBackdrop.node
        ? doc.mediaById(setup.node?.videoId)?.path
        : null;
    _useVideo(videoPath);
    final base = designerContent(
      doc,
      screen,
      ref.watch(choiceScenarioProvider),
      t,
      setup: setup,
    );
    _answerCount = base.answers.length;
    final frame = _frame(_t);
    final fmv = fmvScreenOf(doc, screen);
    final choices = fmv.elements
        .where((e) => e.kind == ScreenElementKind.choices.name)
        .firstOrNull;
    final fonts = loadedFonts(ref, doc);
    final player = _player;
    return LayoutBuilder(
      builder: (context, constraints) => Stack(
        children: [
          Positioned.fill(child: widget.backdrop),
          if (videoPath != null && player is MediaKitPreviewPlayer)
            Positioned.fill(
              child: Video(
                controller: player.controller,
                controls: NoVideoControls,
                fit: BoxFit.cover,
                fill: const Color(0x00000000),
              ),
            ),
          Positioned.fill(
            child: ChoiceInput(
              key: ValueKey(_run),
              count: _answerCount,
              layout: choices?.layout ?? FmvChoiceLayout.vertical,
              rotation: choices?.rotation ?? 0,
              aspect: constraints.maxWidth / math.max(1, constraints.maxHeight),
              enabled: _picked == null,
              onPick: _pick,
              actions: _gamepad,
              builder: (context, highlight) => ScreenView(
                screen: fmv,
                background: ScreenBackground.of(doc, screen),
                fontFamilyOf: (path) => fonts[path],
                imageOf: screenImage,
                visibility: frame.visibility,
                content: ScreenContent(
                  question: base.question,
                  answers: base.answers,
                  texts: base.texts,
                  resolve: base.resolve,
                  timeLeft: frame.timeLeft,
                  picked: _picked,
                  pickedByDefault: _byDefault,
                  focused: highlight.focused,
                  pressed: highlight.pressed,
                  onFocus: highlight.focus,
                  onAnswer: _pick,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
