// Cuts the clips and stills the screenshots use from Big Buck Bunny (FFmpeg).
//
// Run from nutria_fmv_maker:  dart run tool/make_screenshot_media.dart [--force]
//
// Needs ../samples/media/big_buck_bunny_1080p_h264.mov (Blender Foundation,
// CC BY 3.0, from https://peach.blender.org); nothing is committed:
// ../samples/media is ignored by git. Writes ../samples/media/bbb/<scene>.mp4
// (six seconds, 720p) and <scene>.jpg (a still, which the screenshot test
// shows as the node's thumbnail). Existing files are kept unless --force.
import 'dart:io';

import 'package:path/path.dart' as p;

final _mediaDir = p.normalize(p.absolute('..', 'samples', 'media'));
final _movie = p.join(_mediaDir, 'big_buck_bunny_1080p_h264.mov');
final _outDir = p.join(_mediaDir, 'bbb');
final _ffmpeg = Platform.environment['FFMPEG'] ?? 'ffmpeg';

/// Each scene: where its clip starts in the film (seconds), and where its
/// still is taken, from the clip's start.
const scenes = <String, (int start, double still)>{
  'dawn': (8, 2),
  'waking_up': (48, 2),
  'the_butterfly': (106, 4),
  'an_apple': (186, 4),
  'back_to_bed': (28, 2),
  'the_rodents': (208, 2),
  'the_bow': (268, 2),
  'the_trap': (448, 2),
  'flying_squirrel': (428, 2),
  'a_quiet_day': (368, 2),
};

Future<void> main(List<String> args) async {
  final force = args.contains('--force');
  if (!File(_movie).existsSync()) {
    stderr.writeln('Not found: $_movie\nNothing to cut.');
    exitCode = 1;
    return;
  }
  Directory(_outDir).createSync(recursive: true);
  for (final MapEntry(key: name, value: (start, still)) in scenes.entries) {
    final clip = p.join(_outDir, '$name.mp4');
    final image = p.join(_outDir, '$name.jpg');
    if (force || !File(clip).existsSync()) {
      await _run([
        '-ss', '$start', '-i', _movie, '-t', '6', //
        '-vf', 'scale=1280:-2', '-c:v', 'libx264', '-preset', 'veryfast',
        '-crf', '26', '-c:a', 'aac', '-b:a', '96k', clip,
      ]);
    }
    if (force || !File(image).existsSync()) {
      await _run([
        '-ss', '${start + still}', '-i', _movie, '-frames:v', '1', //
        '-vf', 'scale=1280:-2', '-q:v', '3', image,
      ]);
    }
    stdout.writeln(name);
  }
}

Future<void> _run(List<String> args) async {
  final result = await Process.run(_ffmpeg, [
    '-loglevel', 'error', '-y', ...args, //
  ]);
  if (result.exitCode != 0) {
    throw ProcessException(_ffmpeg, args, '${result.stderr}', result.exitCode);
  }
}
