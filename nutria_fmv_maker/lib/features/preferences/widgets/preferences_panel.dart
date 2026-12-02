// The user's editor preferences (kept between sessions, not in projects).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutria_fmv_maker/features/preferences/providers/preferences_provider.dart';
import 'package:nutria_fmv_maker/features/project_settings/widgets/setting_rows.dart';
import 'package:nutria_fmv_maker/l10n/generated/app_localizations.dart';
import 'package:nutria_fmv_maker/ui/theme/app_theme.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_scroll_area.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_text.dart';

/// The Preferences section of the left panel.
class PreferencesPanel extends ConsumerWidget {
  const PreferencesPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.appTheme;
    final t = AppLocalizations.of(context);
    final prefs = ref.watch(preferencesProvider);
    final notifier = ref.read(preferencesProvider.notifier);

    String themeName(ThemeChoice choice) => switch (choice) {
      ThemeChoice.dark => t.viewDarkTheme,
      ThemeChoice.light => t.viewLightTheme,
      ThemeChoice.custom => t.viewCustomTheme,
    };
    String nodeTypeName(DefaultNodeType type) => switch (type) {
      DefaultNodeType.simpleVideo => t.contextSimpleVideoNode,
      DefaultNodeType.branchedVideo => t.contextBranchingVideoNode,
    };
    String noodleStyleName(NoodleStyle style) => switch (style) {
      NoodleStyle.straight => t.prefNoodleStraight,
      NoodleStyle.curved => t.prefNoodleCurved,
    };

    final rows = <Widget>[
      _Header(text: t.prefGroupAppearance),
      ChoiceRow(
        label: t.viewTheme,
        values: ThemeChoice.values,
        current: prefs.theme,
        name: themeName,
        onPicked: notifier.setTheme,
      ),
      ChoiceRow(
        label: t.viewLanguage,
        values: kSupportedLanguages,
        current: prefs.languageCode,
        name: (code) => kLanguageNames[code] ?? code,
        onPicked: notifier.setLanguage,
      ),
      ChoiceRow(
        label: t.prefNoodleStyle,
        values: NoodleStyle.values,
        current: prefs.noodleStyle,
        name: noodleStyleName,
        onPicked: notifier.setNoodleStyle,
        oneButton: true,
      ),
      _Header(text: t.prefGroupCanvas),
      SwitchRow(
        label: t.prefGridSnapping,
        value: prefs.gridSnapping,
        onChanged: (_) => notifier.toggleGridSnapping(),
      ),
      ChoiceRow(
        label: t.prefGridSize,
        values: kGridSizes,
        current: prefs.gridSize,
        name: (size) => size.round().toString(),
        onPicked: notifier.setGridSize,
        // Stops at the smallest and largest.
        onStep: notifier.stepGridSize,
      ),
      ChoiceRow(
        label: t.prefDefaultNodeType,
        values: DefaultNodeType.values,
        current: prefs.defaultNodeType,
        name: nodeTypeName,
        onPicked: notifier.setDefaultNodeType,
        oneButton: true,
      ),
      _Header(text: t.prefGroupStory),
      SwitchRow(
        label: t.prefSimpleMath,
        value: prefs.simpleMath,
        onChanged: notifier.setSimpleMath,
      ),
      SwitchRow(
        label: t.prefAllowNoBrainers,
        value: prefs.allowNoBrainers,
        onChanged: notifier.setAllowNoBrainers,
      ),
      NutriaText(
        text: t.prefAllowNoBrainersNote,
        state: NutriaTextState.inactive,
        maxLines: 3,
        sizeMultiplier: 0.85,
      ),
      _Header(text: t.prefGroupMedia),
      SwitchRow(
        label: t.prefAutoLinkSubtitles,
        value: prefs.autoLinkSubtitles,
        onChanged: notifier.setAutoLinkSubtitles,
      ),
    ];
    return NutriaScrollArea(
      padding: EdgeInsets.symmetric(horizontal: theme.dSectionPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0)
              SizedBox(
                // More room above each group's header.
                height: rows[i] is _Header
                    ? theme.dSectionPadding * 2
                    : theme.dPanelPadding,
              ),
            rows[i],
          ],
        ],
      ),
    );
  }
}

/// The title of a group of preferences.
class _Header extends StatelessWidget {
  const _Header({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) =>
      NutriaText(text: text, textStyle: NutriaTextStyle.bold);
}
