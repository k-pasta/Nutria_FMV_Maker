// The rows of a video's settings (playback, answer screen, music), for the
// Defaults section and for a node's overrides.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutria_fmv_maker/core/document/screen.dart';
import 'package:nutria_fmv_maker/core/document/video_setting_steps.dart';
import 'package:nutria_fmv_maker/core/document/video_settings.dart';
import 'package:nutria_fmv_maker/core/graph/screen_ops.dart';
import 'package:nutria_fmv_maker/features/nodes/widgets/music_rows.dart';
import 'package:nutria_fmv_maker/features/project/providers/document_selectors.dart';
import 'package:nutria_fmv_maker/features/project_settings/widgets/setting_rows.dart';
import 'package:nutria_fmv_maker/features/screens/widgets/designer_content.dart';
import 'package:nutria_fmv_maker/l10n/generated/app_localizations.dart';

String _videoFitName(VideoFit fit, AppLocalizations t) => switch (fit) {
  VideoFit.fit => t.overrideVideoFit_Fit,
  VideoFit.fill => t.overrideVideoFit_Fill,
  VideoFit.fillWidth => t.overrideVideoFit_FillWidth,
  VideoFit.fillHeight => t.overrideVideoFit_FillHeight,
  VideoFit.stretch => t.overrideVideoFit_Stretch,
};

String _defaultSelectionName(DefaultSelectionMethod m, AppLocalizations t) =>
    switch (m) {
      DefaultSelectionMethod.first => t.overrideDefaultSelection_First,
      DefaultSelectionMethod.last => t.overrideDefaultSelection_Last,
      DefaultSelectionMethod.lastSelected =>
        t.overrideDefaultSelection_LastSelected,
      DefaultSelectionMethod.random => t.overrideDefaultSelection_Random,
      DefaultSelectionMethod.specified => t.overrideDefaultSelection_Specified,
    };

/// One row per setting of [types], in the editor's order. On a node,
/// [onReset] drops an override, and the [overridden] ones are accented.
class VideoSettingRows extends ConsumerWidget {
  const VideoSettingRows({
    super.key,
    required this.types,
    required this.settings,
    required this.onChanged,
    this.overridden = const [],
    this.onReset,
  });

  final List<VideoSettingType> types;

  /// The values shown (for a node: its defaults with its overrides).
  final VideoSettings settings;

  /// The user changed the setting of the given type: the function gives the
  /// settings with the change.
  final void Function(
    VideoSettingType type,
    VideoSettings Function(VideoSettings s) edit, {
    Object? mergeKey,
  })
  onChanged;
  final List<VideoSettingType> overridden;
  final ValueChanged<VideoSettingType>? onReset;

  @override
  Widget build(BuildContext context, WidgetRef ref) => SpacedRows(
    rows: [
      for (final type in kVideoSettingOrder)
        if (types.contains(type)) _row(context, ref, type),
    ],
  );

  VoidCallback? _reset(VideoSettingType type) {
    final onReset = this.onReset;
    return onReset != null && overridden.contains(type)
        ? () => onReset(type)
        : null;
  }

  void _set<T extends Object>(
    VideoSetting<T> setting,
    T value, {
    Object? mergeKey,
  }) => onChanged(
    setting.type,
    (s) => setting.write(s, value),
    mergeKey: mergeKey,
  );

  Widget _switch(String label, VideoSetting<bool> setting) => SwitchRow(
    label: label,
    value: setting.read(settings),
    onChanged: (v) => _set(setting, v),
    onReset: _reset(setting.type),
  );

  Widget _choice<T extends Object>(
    String label,
    VideoSetting<T> setting,
    List<T> values,
    String Function(T value) name,
  ) => ChoiceRow<T>(
    label: label,
    values: values,
    current: setting.read(settings),
    name: name,
    onPicked: (v) => _set(setting, v),
    onReset: _reset(setting.type),
  );

  Widget _row(BuildContext context, WidgetRef ref, VideoSettingType type) {
    final t = AppLocalizations.of(context);
    switch (type) {
      case VideoSettingType.selectionTime:
        final setting = VideoSetting.selectionTime;
        return NumberRow(
          label: t.overrideSelectionTime,
          text: (setting.read(settings) / 1000).toStringAsFixed(2),
          decimals: true,
          onStep: (direction) => onChanged(
            type,
            (s) => setting.write(
              s,
              (setting.read(s) + direction * kSelectionTimeStepMs).clamp(
                0,
                1 << 31,
              ),
            ),
          ),
          onTyped: (seconds, {mergeKey}) {
            if (seconds < 0) return;
            _set(setting, (seconds * 1000).round(), mergeKey: mergeKey);
          },
          onReset: _reset(type),
        );
      case VideoSettingType.pauseOnEnd:
        return _switch(t.overridePauseOnEnd, VideoSetting.pauseOnEnd);
      case VideoSettingType.showTimer:
        return _switch(t.overrideShowTimer, VideoSetting.showTimer);
      case VideoSettingType.showQuestion:
        return _switch(t.overrideShowQuestion, VideoSetting.showQuestion);
      case VideoSettingType.videoFit:
        return _choice(
          t.overrideVideoFit,
          VideoSetting.videoFit,
          VideoFit.values,
          (fit) => _videoFitName(fit, t),
        );
      case VideoSettingType.defaultSelection:
        return _choice(
          t.overrideDefaultSelection,
          VideoSetting.defaultSelection,
          DefaultSelectionMethod.values,
          (method) => _defaultSelectionName(method, t),
        );
      case VideoSettingType.choiceScreen:
        final doc = ref.watch(projectDocumentProvider);
        final screens = doc.screensOf(ScreenKind.choice);
        // A screen that's gone falls back to the first one.
        final current = doc.resolveScreen(
          settings.choiceScreenId,
          ScreenKind.choice,
        );
        return ChoiceRow<String>(
          label: t.overrideChoiceScreen,
          values: [for (final s in screens) s.id],
          current: current.id,
          name: (id) => screenLabel(
            screens.firstWhere((s) => s.id == id, orElse: () => current),
            t,
          ),
          onPicked: (id) => _set(VideoSetting.choiceScreen, id),
          onReset: _reset(type),
        );
      case VideoSettingType.music:
        return MusicTrackRow(
          trackId: settings.musicTrackId,
          onPicked: (id) => _set(VideoSetting.music, id),
          onReset: _reset(type),
        );
    }
  }
}
