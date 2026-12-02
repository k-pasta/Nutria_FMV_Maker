// Where the Player's runtime is: the folder the Maker ships next to its
// program, which a game export copies (see tool/bundle_runtime.ps1).
import 'dart:io';

import 'package:nutria_fmv_maker/core/protocol/game_export.dart';
import 'package:path/path.dart' as p;
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'game_runtime.g.dart';

/// The Player's runtime for games.
abstract interface class GameRuntime {
  /// Its folder, or `null` when this copy of the Maker has none (or games
  /// can't be made here: they're for Windows).
  String? get folder;
}

/// The `runtime` folder next to the Maker's program, holding
/// [kRuntimeExe].
class LocalGameRuntime implements GameRuntime {
  const LocalGameRuntime();

  @override
  String? get folder {
    if (!Platform.isWindows) return null;
    final dir = p.join(p.dirname(Platform.resolvedExecutable), 'runtime');
    return File(p.join(dir, kRuntimeExe)).existsSync() ? dir : null;
  }
}

/// The Maker's runtime. Override in tests.
@Riverpod(keepAlive: true)
GameRuntime gameRuntime(Ref ref) => const LocalGameRuntime();
