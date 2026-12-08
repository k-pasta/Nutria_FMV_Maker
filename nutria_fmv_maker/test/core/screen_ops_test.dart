// The designed screens' elements.
import 'package:flutter_test/flutter_test.dart';
import 'package:nutria_fmv_maker/core/document/media.dart';
import 'package:nutria_fmv_maker/core/document/project_document.dart';
import 'package:nutria_fmv_maker/core/document/screen.dart';
import 'package:nutria_fmv_maker/core/document/video_settings.dart';
import 'package:nutria_fmv_maker/core/graph/screen_ops.dart';
import 'package:nutria_fmv_maker/core/graph/story_stats.dart';
import 'package:nutria_fmv_maker/core/protocol/fmv_exporter.dart';

void main() {
  test('a screen has one of each element, but any number of texts', () {
    var doc = ProjectDocument.empty();
    expect(doc.canAddScreenElement('menu', ScreenElementKind.quit), isFalse);
    expect(
      doc.addScreenElement('menu', 'q2', ScreenElementKind.quit),
      same(doc),
    );
    doc = doc
        .addScreenElement('menu', 't1', ScreenElementKind.text)
        .addScreenElement('menu', 't2', ScreenElementKind.text)
        .setScreenElementText('t1', 'Chapter one');
    expect(
      doc
          .screenOf(ScreenKind.menu)
          .elements
          .where((e) => e.kind == ScreenElementKind.text),
      hasLength(2),
    );
    final text = exportFmv(
      doc,
    ).project.menuScreen.elements.firstWhere((e) => e.kind == 'text');
    expect(text.text, 'Chapter one');
  });

  test('a turned pie is kept and exported', () {
    final doc = ProjectDocument.empty();
    final choices = doc
        .screenOf(ScreenKind.choice)
        .elements
        .firstWhere((e) => e.kind == ScreenElementKind.choices);
    final turned = doc.setScreenElementRotation(choices.id, 270);
    expect(turned.screenElement(choices.id)!.rotation, 180, reason: 'at most');
    expect(const VideoSettings().showQuestion, isFalse);
  });

  test('images: any number, each showing an imported picture, exported by '
      'path and counted as used media', () {
    var doc = ProjectDocument.empty().copyWith(
      media: const [MediaAsset(id: 'logo', path: 'C:/art/logo.png')],
    );
    doc = doc
        .addScreenElement('menu', 'i1', ScreenElementKind.image)
        .addScreenElement('menu', 'i2', ScreenElementKind.image)
        .setScreenElementImage('i1', 'logo');
    expect(
      doc
          .screenOf(ScreenKind.menu)
          .elements
          .where((e) => e.kind == ScreenElementKind.image),
      hasLength(2),
    );
    final images = exportFmv(doc).project.menuScreen.elements
        .where((e) => e.kind == 'image')
        .map((e) => e.image);
    expect(images, ['C:/art/logo.png', null]);
    expect(usedMediaIds(doc), contains('logo'));
  });

  test('the timer has a style of its own, which older projects get', () {
    final doc = ProjectDocument.empty();
    final timer = doc
        .screenOf(ScreenKind.choice)
        .elements
        .firstWhere((e) => e.kind == ScreenElementKind.timer);
    expect(doc.styleOf(timer).id, 'timer');
    final older = doc.copyWith(
      styles: [
        for (final s in doc.styles)
          if (s.id != 'timer') s,
      ],
    );
    expect(
      older.withRequiredScreens().styles.map((s) => s.id),
      contains('timer'),
    );
  });
}
