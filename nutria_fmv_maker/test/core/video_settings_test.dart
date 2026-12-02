// Every video setting's definition: reading, overriding, applying and
// resetting it touches that setting and no other.
import 'package:flutter_test/flutter_test.dart';
import 'package:nutria_fmv_maker/core/document/video_settings.dart';

void main() {
  const base = VideoSettings();
  const changed = VideoSettings(
    selectionTimeMs: 1234,
    pauseOnEnd: true,
    showTimer: false,
    showQuestion: true,
    videoFit: VideoFit.stretch,
    defaultSelection: DefaultSelectionMethod.random,
    musicTrackId: 'track',
    choiceScreenId: 'other',
  );

  for (final type in VideoSettingType.values) {
    test('${type.name} is overridden on its own', () {
      final setting = VideoSetting.of(type);
      expect(setting.type, type);
      final override = const VideoSettingsOverride().enable(type, changed);
      expect(override.activeTypes, [type]);
      final applied = override.applyTo(base);
      for (final other in VideoSettingType.values) {
        expect(
          applied.valueOf(other),
          (other == type ? changed : base).valueOf(other),
          reason: other.name,
        );
      }
      expect(setting.write(base, setting.read(changed)), applied);
      expect(override.disable(type).isEmpty, isTrue);
    });
  }

  test('the editor lists every setting once', () {
    expect(kVideoSettingOrder.toSet(), VideoSettingType.values.toSet());
    expect(kVideoSettingOrder, hasLength(VideoSettingType.values.length));
  });
}
