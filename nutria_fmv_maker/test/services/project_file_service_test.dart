import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:nutria_fmv_maker/core/protocol/export_plan.dart';
import 'package:nutria_fmv_maker/core/serialization/nfmv_codec.dart';
import 'package:nutria_fmv_maker/services/file_dialogs.dart';
import 'package:nutria_fmv_maker/services/project_file_service.dart';
import 'package:nutria_fmv_maker/services/windows_open_dialog.dart';
import 'package:nutria_fmv_protocol/bundle.dart';
import 'package:path/path.dart' as p;

import '../core/fixtures.dart';

/// Answers save dialogs with [savePath] and writes the bytes like the real one.
class FakeDialogs implements FileDialogs {
  FakeDialogs(this.savePath);

  final String? savePath;

  @override
  Future<String?> pickFile({required List<String> extensions}) async => null;

  @override
  Future<List<String>> pickFiles({
    required List<String> extensions,
    List<FileFilter>? filters,
    int selected = 0,
  }) async => const [];
  @override
  Future<String?> pickFolder() async => null;

  @override
  Future<String?> saveFile({
    required String fileName,
    required Uint8List bytes,
  }) async {
    if (savePath == null) return null;
    await File(savePath!).writeAsBytes(bytes);
    return savePath;
  }
}

void main() {
  late Directory dir;

  setUp(() => dir = Directory.systemTemp.createTempSync('nfmv_test'));
  tearDown(() => dir.deleteSync(recursive: true));

  test('save as, then read back the same document', () async {
    final path = p.join(dir.path, 'story.nfmv');
    final service = ProjectFileService(FakeDialogs(path));
    final doc = storyFixture();

    expect(await service.saveProjectAs(doc), path);
    expect(await service.readProject(path), doc);
  });

  test('save as stores video paths relative to the chosen folder', () async {
    final path = p.join(dir.path, 'story.nfmv');
    await ProjectFileService(FakeDialogs(path)).saveProjectAs(storyFixture());
    final videos = jsonDecode(File(path).readAsStringSync())['media'] as List;
    expect(videos.first['relativePath'], isNotNull);
  });

  test('adds the extension when the user leaves it out', () async {
    final service = ProjectFileService(FakeDialogs(p.join(dir.path, 'story')));
    final saved = await service.pickExportPath(mode: ExportMode.folder);
    expect(saved, p.join(dir.path, 'story.fmv'));
    expect(File(saved!).existsSync(), isTrue);
    expect(File(p.join(dir.path, 'story')).existsSync(), isFalse);
    final bundle = await ProjectFileService(
      FakeDialogs(p.join(dir.path, 'pack')),
    ).pickExportPath(mode: ExportMode.bundle);
    expect(bundle, p.join(dir.path, 'pack.fmvpack'));
  });

  test('exports: a folder with copied media (not copied again when up to '
      'date), or one bundle', () async {
    final video = File(p.join(dir.path, 'src', 'a.mp4'))
      ..createSync(recursive: true)
      ..writeAsBytesSync(List.filled(1000, 7));
    final service = ProjectFileService(FakeDialogs(null));
    final out = p.join(dir.path, 'out', 'story.fmv');
    Directory(p.dirname(out)).createSync();
    final copies = [(from: video.path, to: 'media/a.mp4')];
    final progress = <double>[];
    final missing = await service.writeExport(out, ExportMode.folder, '{}', [
      ...copies,
      (from: p.join(dir.path, 'gone.mp4'), to: 'media/g.mp4'),
    ], onProgress: progress.add);
    expect(missing, [p.join(dir.path, 'gone.mp4')]);
    final copied = File(p.join(dir.path, 'out', 'media', 'a.mp4'));
    expect(copied.lengthSync(), 1000);
    expect(File(out).readAsStringSync(), '{}');
    expect(progress.last, 1);
    final stamp = copied.lastModifiedSync();
    await service.writeExport(out, ExportMode.folder, '{}', copies);
    expect(copied.lastModifiedSync(), stamp, reason: 'up to date');

    final pack = p.join(dir.path, 'story.fmvpack');
    await service.writeExport(pack, ExportMode.bundle, '{"a": 1}', copies);
    final bundle = await FmvBundle.open(pack);
    expect(await bundle.readText(kFmvBundleStory), '{"a": 1}');
    expect(bundle.entries['media/a.mp4']!.length, 1000);
  });

  test('a cancelled dialog returns null', () async {
    final service = ProjectFileService(FakeDialogs(null));
    expect(await service.saveProjectAs(storyFixture()), isNull);
  });

  test('errors are typed', () async {
    final service = ProjectFileService(FakeDialogs(null));
    await expectLater(
      service.readProject(p.join(dir.path, 'missing.nfmv')),
      throwsA(isA<ProjectIoException>()),
    );

    final bad = File(p.join(dir.path, 'bad.nfmv'))..writeAsStringSync('nope');
    await expectLater(
      service.readProject(bad.path),
      throwsA(isA<NfmvFormatException>()),
    );
  });
}
