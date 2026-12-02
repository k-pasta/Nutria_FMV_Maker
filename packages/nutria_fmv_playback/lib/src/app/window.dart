// What the Player asks of the window it plays in: full screen, and
// leaving. The Player app gives its desktop window; the Maker's Play mode
// and Android give their own.
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The window the story plays in.
abstract interface class PlayerWindow {
  Future<bool> isFullScreen();

  Future<void> setFullScreen(bool fullScreen);

  /// The viewer leaves (Quit): the app closes, or the Maker's Play mode
  /// does.
  Future<void> quit();
}

/// Overridden by the app that plays (and in tests).
final playerWindowProvider = Provider<PlayerWindow>(
  (ref) => throw UnimplementedError('playerWindowProvider is set by the app'),
);

/// Whether the window fills the screen.
class FullScreenNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  Future<void> toggle() async {
    final window = ref.read(playerWindowProvider);
    final next = !await window.isFullScreen();
    await window.setFullScreen(next);
    state = next;
  }
}

final fullScreenProvider = NotifierProvider<FullScreenNotifier, bool>(
  FullScreenNotifier.new,
);
