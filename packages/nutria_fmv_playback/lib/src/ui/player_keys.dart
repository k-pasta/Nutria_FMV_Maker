// The Player's keys and gamepad buttons: back, pause, answers, going on,
// full screen and volume.
import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutria_fmv_playback/src/app/audience.dart';
import 'package:nutria_fmv_playback/src/app/playthrough.dart';
import 'package:nutria_fmv_playback/src/app/settings.dart';
import 'package:nutria_fmv_playback/src/app/window.dart';
import 'package:nutria_fmv_screens/nutria_fmv_screens.dart';

/// The Player's keys:
/// - Escape: back (closes the credits, the settings or the saved games) or
///   the pause menu; Space: the pause menu;
/// - 1 to 9: pick that answer; Enter: go on after a video that waits, or
///   end the audience's vote (when the person at the computer ends it);
/// - F or F11: full screen;
/// - Up and Down: volume.
///
/// And a gamepad's: B is Escape, Start the pause menu (A and the d-pad or
/// stick pick answers, see `ChoiceInput`), A goes on after a video that
/// waits.
class PlayerKeys extends ConsumerStatefulWidget {
  const PlayerKeys({super.key, required this.child, this.onBack});

  final Widget child;

  /// What Escape (or a gamepad's B) does when nothing is open to close:
  /// without it, the pause menu; the Maker's Play mode stops.
  final VoidCallback? onBack;

  @override
  ConsumerState<PlayerKeys> createState() => _PlayerKeysState();
}

class _PlayerKeysState extends ConsumerState<PlayerKeys> {
  StreamSubscription<ScreenInputAction>? _gamepad;

  @override
  void initState() {
    super.initState();
    _gamepad = gamepadActions().listen((action) {
      final playthrough = ref.read(playthroughProvider.notifier);
      switch (action) {
        case ScreenInputAction.back:
          _back();
        case ScreenInputAction.menu:
          playthrough.togglePause();
        case ScreenInputAction.confirm:
          playthrough.continueAtEnd();
        default:
          break;
      }
    });
  }

  @override
  void dispose() {
    unawaited(_gamepad?.cancel());
    super.dispose();
  }

  /// Escape: closes what's open, else pauses (or resumes).
  void _back() {
    final playthrough = ref.read(playthroughProvider.notifier);
    final p = ref.read(playthroughProvider);
    if (ref.read(audienceProvider).roomShown) {
      ref.read(audienceProvider.notifier).showRoom(false);
    } else if (p.creditsOpen) {
      playthrough.closeCredits();
    } else if (p.settingsOpen) {
      playthrough.closeSettings();
    } else if (p.savesOpen) {
      playthrough.closeSaves();
    } else if (widget.onBack case final onBack?) {
      onBack();
    } else {
      playthrough.togglePause();
    }
  }

  @override
  Widget build(BuildContext context) {
    final playthrough = ref.read(playthroughProvider.notifier);
    final settings = ref.read(settingsProvider.notifier);
    void volume(double by) =>
        settings.setVolume(ref.read(settingsProvider).volume + by);
    final fullScreen = ref.read(fullScreenProvider.notifier).toggle;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): _back,
        const SingleActivator(LogicalKeyboardKey.space):
            playthrough.togglePause,
        const SingleActivator(LogicalKeyboardKey.enter):
            playthrough.continueAtEnd,
        const SingleActivator(LogicalKeyboardKey.keyF): fullScreen,
        const SingleActivator(LogicalKeyboardKey.f11): fullScreen,
        const SingleActivator(LogicalKeyboardKey.arrowUp): () => volume(10),
        const SingleActivator(LogicalKeyboardKey.arrowDown): () => volume(-10),
        for (var i = 1; i <= 9; i++)
          SingleActivator(LogicalKeyboardKey(0x30 + i)): () =>
              playthrough.pick(i - 1),
      },
      child: Focus(autofocus: true, child: widget.child),
    );
  }
}
