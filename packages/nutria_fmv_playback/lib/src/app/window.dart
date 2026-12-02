// What the Player asks of the window it plays in: full screen, and
// leaving. The Player app gives its desktop window; the Maker's Play mode
// and Android give their own.
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The window the story plays in.
abstract interface class PlayerWindow {
  /// Shows [title] (the story's) as the window's title.
  Future<void> setTitle(String title);

  Future<bool> isFullScreen();

  Future<void> setFullScreen(bool fullScreen);

  /// The viewer leaves (Quit): the app closes, or the Maker's Play mode
  /// does.
  Future<void> quit();
}

/// The app that plays overrides it; without, nothing changes the window
/// and Quit does nothing.
final playerWindowProvider = Provider<PlayerWindow>((ref) => const _NoWindow());

/// Whether the viewer can open other stories (the "Open a Story" button):
/// not in a game exported from the Maker, which plays only its own.
final canOpenStoriesProvider = Provider<bool>((ref) => true);

class _NoWindow implements PlayerWindow {
  const _NoWindow();

  @override
  Future<void> setTitle(String title) async {}

  @override
  Future<bool> isFullScreen() async => false;

  @override
  Future<void> setFullScreen(bool fullScreen) async {}

  @override
  Future<void> quit() async {}
}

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
