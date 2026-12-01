import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:nutria_fmv_maker/core/document/project_document.dart';
import 'package:nutria_fmv_maker/core/document/screen.dart';
import 'package:nutria_fmv_maker/core/graph/screen_ops.dart';
import 'package:nutria_fmv_maker/core/protocol/fmv_exporter.dart';
import 'package:nutria_fmv_maker/core/serialization/nfmv_codec.dart';
import 'package:nutria_fmv_protocol/nutria_fmv_protocol.dart';

void main() {
  test('effects: one of each, changed, switched off, removed; exported '
      'with their speed and beat', () {
    var doc = ProjectDocument.empty()
        .addScreenEffect('choice', 'a', FmvScreenEffect.darken)
        .addScreenEffect('choice', 'b', FmvScreenEffect.vignette)
        .addScreenEffect('choice', 'c', FmvScreenEffect.darken)
        .editScreenEffect(
          'choice',
          'b',
          (e) => e.copyWith(amount: 0.9, throb: 0.4, bpm: 80),
        );
    List<String> ids() => [
      for (final e in doc.screenOf(ScreenKind.choice).effects) e.id,
    ];
    expect(ids(), ['a', 'b'], reason: 'a second darken is not added');

    doc = doc.editScreenEffect(
      'choice',
      'a',
      (e) => e.copyWith(enabled: false),
    );
    final exported = exportFmv(doc).project.choiceScreen.effects;
    expect([for (final e in exported) e.type], [FmvScreenEffect.vignette]);
    expect(exported.single.amount, 0.9);
    expect(exported.single.throb, 0.4);
    expect(exported.single.beatsPerMinute, 80);

    doc = doc.removeScreenEffect('choice', 'b');
    expect(ids(), ['a']);
  });

  test('version 6: the single effect becomes a stack of one', () {
    final json =
        jsonDecode(NfmvCodec.encode(ProjectDocument.empty()))
            as Map<String, dynamic>;
    json['formatVersion'] = 6;
    for (final screen in json['screens'] as List) {
      (screen as Map<String, dynamic>)
        ..remove('effects')
        ..['effect'] = screen['kind'] == 'choice' ? 'vignette' : 'none';
    }
    final doc = NfmvCodec.decode(jsonEncode(json));
    final effects = doc.screenOf(ScreenKind.choice).effects;
    expect(effects.single.type, FmvScreenEffect.vignette);
    expect(effects.single.amount, 0.5, reason: 'as strong as before');
    expect(doc.screenOf(ScreenKind.menu).effects, isEmpty);
  });
}
