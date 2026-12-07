// The projects opened or saved last, newest first, for File > Open Recent.
// Kept on this computer, with the preferences.
import 'dart:async';

import 'package:nutria_fmv_maker/features/preferences/providers/preferences_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'recent_projects_provider.g.dart';

/// How many recent projects are kept.
const kMaxRecentProjects = 10;

/// The recent projects' paths, newest first.
@Riverpod(keepAlive: true)
class RecentProjects extends _$RecentProjects {
  static const _storageKey = 'recentProjects';

  @override
  List<String> build() =>
      ref.watch(sharedPreferencesProvider).getStringList(_storageKey) ??
      const [];

  /// [path] was opened or saved: it goes first.
  void add(String path) => _update([
    path,
    for (final other in state)
      if (!_samePath(other, path)) other,
  ]);

  /// Takes [path] off the list (it couldn't be opened).
  void remove(String path) => _update([
    for (final other in state)
      if (!_samePath(other, path)) other,
  ]);

  void clear() => _update(const []);

  void _update(List<String> paths) {
    state = paths.take(kMaxRecentProjects).toList();
    unawaited(
      ref.read(sharedPreferencesProvider).setStringList(_storageKey, state),
    );
  }

  /// Windows paths don't tell case apart (nor `/` from `\`).
  static bool _samePath(String a, String b) => _key(a) == _key(b);

  static String _key(String path) => path.replaceAll('\\', '/').toLowerCase();
}
