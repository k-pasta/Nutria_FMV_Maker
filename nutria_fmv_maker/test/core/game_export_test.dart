// A game's names, its icon file, and what new credits screens say.
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:nutria_fmv_maker/core/document/project_document.dart';
import 'package:nutria_fmv_maker/core/document/screen.dart';
import 'package:nutria_fmv_maker/core/graph/screen_ops.dart';
import 'package:nutria_fmv_maker/core/protocol/game_export.dart';

void main() {
  test('a title becomes a file name Windows takes', () {
    expect(gameFileName('The **Long** Night'), 'The Long Night');
    expect(gameFileName('What? Now: "here" <>|*'), 'What Now here');
    expect(gameFileName('  dots...  '), 'dots');
    expect(gameFileName('con'), 'con_');
    expect(gameFileName(''), 'Game');
    expect(gameFileName(null, fallback: 'my story'), 'my story');
    expect(gameFileName('my_game'), 'my_game');
  });

  test('the zip compresses everything but the bundle', () {
    expect(compressInGameZip('Game/Game.exe'), isTrue);
    expect(compressInGameZip('Game/story.fmvpack'), isFalse);
  });

  test('an .ico round-trips, and the exe resource lists its images', () {
    final images = [
      IcoImage(16, Uint8List.fromList([1, 2, 3])),
      IcoImage(256, Uint8List.fromList([4, 5])),
    ];
    final ico = buildIco(images);
    final back = parseIco(ico);
    expect([for (final i in back) i.size], [16, 256]);
    expect(
      [for (final i in back) i.data],
      [
        [1, 2, 3],
        [4, 5],
      ],
    );
    expect(parseIco(Uint8List.fromList([1, 2, 3])), isEmpty);
    final group = iconGroupResource(images, firstId: 7);
    expect(group.length, 6 + 14 * 2);
    expect(iconIdsOfGroup(group), [7, 8]);
  });

  test('a new credits screen says it was made with Nutria FMV', () {
    var n = 0;
    final doc = ProjectDocument.empty().addScreen(
      ScreenKind.credits,
      'cred',
      'Credits',
      () => 'e${n++}',
    );
    final screen = doc.screens.firstWhere((s) => s.id == 'cred');
    final line = screen.elements.where((e) => e.kind == ScreenElementKind.text);
    expect(line.single.text, kMadeWithNutriaFmv);
    expect(doc.canRemoveScreenElement(line.single.id), isTrue);
  });
}
