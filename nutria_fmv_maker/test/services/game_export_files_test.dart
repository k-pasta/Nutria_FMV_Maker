// Making a game on disk: its folder, the runtime copied and renamed, the
// zip, the icon written into a real program, and the whole export.
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:nutria_fmv_maker/core/protocol/export_plan.dart';
import 'package:nutria_fmv_maker/core/protocol/game_export.dart';
import 'package:nutria_fmv_maker/features/project/providers/document_provider.dart';
import 'package:nutria_fmv_maker/features/project/providers/graph_editor.dart';
import 'package:nutria_fmv_maker/services/exe_resources.dart';
import 'package:nutria_fmv_maker/services/game_runtime.dart';
import 'package:nutria_fmv_maker/services/icon_renderer.dart';
import 'package:nutria_fmv_maker/services/project_file_service.dart';
import 'package:path/path.dart' as p;

import '../features/harness.dart';

class _Runtime implements GameRuntime {
  _Runtime(this.folder);

  @override
  final String? folder;
}

class _Icons implements IconRenderer {
  @override
  Future<List<IcoImage>> render(String path, List<int> sizes) async => [
    for (final size in sizes) IcoImage(size, Uint8List.fromList([size])),
  ];
}

class _IconWriter implements ExeResourceWriter {
  final written = <String, List<IcoImage>>{};

  @override
  Future<bool> brand(
    String exe, {
    required String title,
    List<IcoImage> images = const [],
  }) async {
    written[exe] = images;
    return true;
  }
}

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('game'));
  tearDown(() => dir.deleteSync(recursive: true));

  /// A runtime: the program and a data file.
  String runtime() {
    final folder = p.join(dir.path, 'runtime');
    File(p.join(folder, kRuntimeExe))
      ..createSync(recursive: true)
      ..writeAsStringSync('exe');
    File(p.join(folder, 'data', 'app.so'))
      ..createSync(recursive: true)
      ..writeAsStringSync('code' * 1000);
    return folder;
  }

  test('a game folder never takes the place of something else', () {
    const files = ProjectFileService(NoFileDialogs());
    final out = dir.path;
    expect(files.gameFolder(out, 'Night'), p.join(out, 'Night'));
    File(p.join(out, 'Night', 'mine.txt')).createSync(recursive: true);
    expect(files.gameFolder(out, 'Night'), p.join(out, 'Night (2)'));
    File(p.join(out, 'Night (2)', kGameStoryFile)).createSync(recursive: true);
    expect(
      files.gameFolder(out, 'Night'),
      p.join(out, 'Night (2)'),
      reason: 'an earlier export of the game is replaced',
    );
  });

  test('the runtime is copied with its program renamed, and zipped', () async {
    const files = ProjectFileService(NoFileDialogs());
    final game = p.join(dir.path, 'out', 'Night');
    final exe = await files.copyRuntime(runtime(), game, 'Night');
    expect(exe, p.join(game, 'Night.exe'));
    expect(File(exe).readAsStringSync(), 'exe');
    expect(File(p.join(game, 'data', 'app.so')).existsSync(), isTrue);
    expect(File(p.join(game, kRuntimeExe)).existsSync(), isFalse);

    final zip = '$game.zip';
    await files.zipFolder(game, zip);
    final listed = await Process.run('tar', ['-tf', zip]);
    if (listed.exitCode != 0 && '${listed.stderr}'.contains('not found')) {
      markTestSkipped('no tar here');
      return;
    }
    expect('${listed.stdout}'.trim().split(RegExp(r'\r?\n')).toSet(), {
      'Night/Night.exe',
      'Night/data/app.so',
    });
  });

  test('exporting a game: runtime, icon, bundle and zip', () async {
    final icons = _IconWriter();
    final h = await Harness.create(
      overrides: [
        gameRuntimeProvider.overrideWithValue(_Runtime(runtime())),
        iconRendererProvider.overrideWithValue(_Icons()),
        exeResourceWriterProvider.overrideWithValue(icons),
      ],
    );
    final c = h.container;
    final image = h.document.media.first;
    c.read(graphEditorProvider)
      ..setProjectTitle('The *Night*')
      ..setProjectIcon(image.id);
    h.files.nextFolder = dir.path;
    final progress = <double>[];
    final result = await c
        .read(documentProvider.notifier)
        .export(mode: ExportMode.game, zip: true, onProgress: progress.add);
    final game = p.join(dir.path, 'The Night');
    expect(result.path, game);
    expect(result.brandFailed, isFalse);
    expect(h.files.lastExportMode, ExportMode.bundle);
    expect(icons.written.keys, [p.join(game, 'The Night.exe')]);
    expect([
      for (final i in icons.written.values.single) i.size,
    ], kGameIconSizes);
    expect(File('$game.zip').existsSync(), isTrue);
    expect(progress.last, 1);
    for (final (a, b) in [
      for (var i = 1; i < progress.length; i++) (progress[i - 1], progress[i]),
    ]) {
      expect(b, greaterThanOrEqualTo(a), reason: 'progress only goes up');
    }
  });

  test('no runtime: nothing is exported', () async {
    final h = await Harness.create(
      overrides: [gameRuntimeProvider.overrideWithValue(_Runtime(null))],
    );
    h.files.nextFolder = dir.path;
    final result = await h.container
        .read(documentProvider.notifier)
        .export(mode: ExportMode.game);
    expect(result.path, isNull);
    expect(dir.listSync(), isEmpty);
  });

  test(
    'the icon is written into a real program',
    () async {
      final source = File(p.join('windows', 'runtime', kRuntimeExe));
      final exe = p.join(dir.path, 'Night.exe');
      source.copySync(exe);
      final png = File(
        p.join('windows', 'runner', 'resources', 'app_icon.ico'),
      ).readAsBytesSync();
      final images = parseIco(png).take(3).toList();
      expect(images, isNotEmpty);
      const writer = WindowsExeResourceWriter();
      expect(await writer.brand(exe, title: 'Νύχτα', images: images), isTrue);
      expect(writer.iconIds(exe), [for (var i = 1; i <= images.length; i++) i]);
      // Written again (an export over an earlier one): still the same.
      expect(await writer.brand(exe, title: 'Νύχτα', images: images), isTrue);
      expect(writer.iconIds(exe), [for (var i = 1; i <= images.length; i++) i]);
    },
    skip:
        !Platform.isWindows ||
            !File(p.join('windows', 'runtime', kRuntimeExe)).existsSync()
        ? 'needs Windows and the runtime (tool/bundle_runtime.ps1)'
        : false,
  );
}
