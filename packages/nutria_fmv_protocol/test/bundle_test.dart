// Bundles: written, read back, and readable by other zip tools.
import 'dart:io';

import 'package:nutria_fmv_protocol/bundle.dart';
import 'package:test/test.dart';

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('fmvpack'));
  tearDown(() => dir.deleteSync(recursive: true));

  test('the story and files round-trip; each file sits whole', () async {
    final media = File('${dir.path}/clip.bin')
      ..writeAsBytesSync(List.generate(300000, (i) => i % 251));
    final path = '${dir.path}/story.fmvpack';
    final writer = await FmvBundleWriter.create(path);
    await writer.addText(kFmvBundleStory, '{"Nodes": {}}');
    var copied = 0;
    await writer.addFile(
      'media/clip.bin',
      media.path,
      onProgress: (n) => copied = n,
    );
    await writer.close();
    expect(copied, 300000);

    final bundle = await FmvBundle.open(path);
    expect(bundle.entries.keys, [kFmvBundleStory, 'media/clip.bin']);
    expect(await bundle.readText(kFmvBundleStory), '{"Nodes": {}}');
    final part = await bundle.read('media/clip.bin', start: 1000, length: 5);
    expect(part, [for (var i = 1000; i < 1005; i++) i % 251]);
    expect(await bundle.read('nope'), isNull);
  });

  test('CRC-32 matches the standard check value', () {
    expect((Crc32()..add('123456789'.codeUnits)).value, 0xCBF43926);
  });

  test('other zip tools read it', () async {
    final path = '${dir.path}/check.fmvpack';
    final writer = await FmvBundleWriter.create(path);
    await writer.addText(kFmvBundleStory, 'hello');
    await writer.close();
    // tar on Windows 10+ and most systems reads zip archives.
    final result = await Process.run('tar', ['-tf', path]);
    if (result.exitCode != 0 && '${result.stderr}'.contains('not found')) {
      markTestSkipped('no tar here');
      return;
    }
    expect(result.exitCode, 0, reason: '${result.stderr}');
    expect('${result.stdout}'.trim(), kFmvBundleStory);
  });

  test('a zip with compressed files: other tools unpack it', () async {
    final source = File('${dir.path}/text.txt')
      ..writeAsStringSync('Nutria ' * 5000);
    final path = '${dir.path}/game.zip';
    final writer = await FmvBundleWriter.create(path);
    await writer.addFile('Game/text.txt', source.path, deflate: true);
    await writer.addFile('Game/same.txt', source.path);
    await writer.close();
    expect(
      File(path).lengthSync(),
      lessThan(source.lengthSync() * 2),
      reason: 'one copy compressed',
    );
    final out = Directory('${dir.path}/out')..createSync();
    final result = await Process.run('tar', ['-xf', path, '-C', out.path]);
    if (result.exitCode != 0 && '${result.stderr}'.contains('not found')) {
      markTestSkipped('no tar here');
      return;
    }
    expect(result.exitCode, 0, reason: '${result.stderr}');
    for (final name in ['text.txt', 'same.txt']) {
      expect(
        File('${out.path}/Game/$name').readAsStringSync(),
        source.readAsStringSync(),
      );
    }
  });
}
