// The export's dialogs: how to export (the .fmv only, with its media, one
// bundle file or a game), and its progress while media are copied.
import 'package:material_ui/material_ui.dart';
import 'package:nutria_fmv_maker/core/protocol/export_plan.dart';
import 'package:nutria_fmv_maker/l10n/generated/app_localizations.dart';
import 'package:nutria_fmv_maker/ui/theme/app_theme.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_button.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_modal.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_text.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_tooltip.dart';

/// How to export, as picked in [showExportModeDialog]: [zip] is for a game.
typedef ExportChoice = ({ExportMode mode, bool zip});

/// The order the ways to export are listed in: from the least to the most
/// that goes with the story.
const _modes = [
  ExportMode.relative,
  ExportMode.folder,
  ExportMode.bundle,
  ExportMode.game,
];

/// Asks how to export; `null` if cancelled (the x, Escape or a click
/// outside). Each way is one line: what it makes and, beside it, in short,
/// what is in it; [onHelp] opens the page that explains them in full. A
/// game is offered with [game]: `true` when it can be made, `false` (shown,
/// faded, with why not) when this copy of the Maker has no runtime, `null`
/// (not shown) off Windows.
Future<ExportChoice?> showExportModeDialog(
  BuildContext context, {
  bool? game,
  required VoidCallback onHelp,
}) {
  final t = AppLocalizations.of(context);
  String title(ExportMode mode) => switch (mode) {
    ExportMode.folder => t.exportFolder,
    ExportMode.relative => t.exportRelative,
    ExportMode.bundle => t.exportBundle,
    ExportMode.game => t.exportGame,
  };
  String detail(ExportMode mode) => switch (mode) {
    ExportMode.folder => t.exportFolderDetail,
    ExportMode.relative => t.exportRelativeDetail,
    ExportMode.bundle => t.exportBundleDetail,
    ExportMode.game =>
      game == true ? t.exportGameDetail : t.exportGameUnavailable,
  };
  var zip = false;
  return showNutriaModal<ExportChoice>(
    context,
    builder: (context) {
      final theme = context.appTheme;
      return NutriaModal(
        onClose: () => Navigator.of(context).pop(),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: StatefulBuilder(
            builder: (context, setState) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: NutriaText(
                        text: t.exportHow,
                        state: NutriaTextState.accented,
                      ),
                    ),
                    SizedBox(width: theme.dPanelPadding),
                    NutriaButton.icon(
                      icon: Icons.info_outline,
                      tooltip: t.exportHelp,
                      onTap: onHelp,
                    ),
                    // Room for the modal's close button.
                    SizedBox(width: theme.dButtonHeight),
                  ],
                ),
                for (final mode in _modes)
                  if (mode != ExportMode.game || game != null) ...[
                    SizedBox(height: theme.dPanelPadding),
                    NutriaTooltip(
                      message: mode == ExportMode.game && game != true
                          ? t.exportGameNoRuntime
                          : null,
                      child: _ModeOption(
                        title: title(mode),
                        detail: detail(mode),
                        isDefault: mode == ExportMode.folder,
                        onTap: mode == ExportMode.game && game != true
                            ? null
                            : () => Navigator.of(
                                context,
                              ).pop((mode: mode, zip: zip)),
                      ),
                    ),
                    if (mode == ExportMode.game && game == true)
                      _Check(
                        label: t.exportGameZip,
                        value: zip,
                        onChanged: (v) => setState(() => zip = v),
                      ),
                  ],
              ],
            ),
          ),
        ),
      );
    },
  );
}

/// A checkbox and its label, a click on either toggling it.
class _Check extends StatelessWidget {
  const _Check({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () => onChanged(!value),
        child: Padding(
          padding: EdgeInsets.only(
            top: theme.dPanelPadding,
            left: theme.dPanelPadding * 1.5,
          ),
          child: Row(
            children: [
              Icon(
                value ? Icons.check_box : Icons.check_box_outline_blank,
                color: value ? theme.cAccent : theme.cTextInactive,
                size: theme.dButtonHeight * 0.6,
              ),
              SizedBox(width: theme.dPanelPadding),
              Expanded(child: NutriaText(text: label)),
            ],
          ),
        ),
      ),
    );
  }
}

/// One way to export, as a line to click: what it makes, and what is in
/// it (the usual choice accented; one that can't be used, with no [onTap],
/// faded).
class _ModeOption extends StatelessWidget {
  const _ModeOption({
    required this.title,
    required this.detail,
    required this.isDefault,
    required this.onTap,
  });

  final String title;
  final String detail;
  final bool isDefault;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final state = isDefault ? NutriaTextState.onAccent : null;
    final enabled = onTap != null;
    return MouseRegion(
      cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: theme.dButtonHeight * 1.4,
          padding: EdgeInsets.symmetric(horizontal: theme.dPanelPadding * 1.5),
          decoration: BoxDecoration(
            color: isDefault ? theme.cAccent : theme.cButton,
            borderRadius: BorderRadius.circular(theme.dButtonBorderRadius),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 120,
                child: NutriaText(
                  text: title,
                  textStyle: NutriaTextStyle.bold,
                  state:
                      state ??
                      (enabled
                          ? NutriaTextState.normal
                          : NutriaTextState.inactive),
                ),
              ),
              Expanded(
                child: NutriaText(
                  text: detail,
                  sizeMultiplier: 0.85,
                  state: state ?? NutriaTextState.inactive,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Runs [work], showing its progress (0 to 1) once it reports some (not
/// while the save dialog is open), until it's done; returns its result.
/// The progress can't be dismissed.
Future<T> runWithExportProgress<T>(
  BuildContext context,
  Future<T> Function(void Function(double done) onProgress) work,
) async {
  final progress = ValueNotifier<double>(0);
  final navigator = Navigator.of(context, rootNavigator: true);
  final t = AppLocalizations.of(context);
  final theme = context.appTheme;
  Future<void>? shown;
  void onProgress(double done) {
    progress.value = done;
    shown ??= showNutriaModal<void>(
      context,
      dismissible: false,
      builder: (context) => NutriaModal(
        onClose: () {},
        child: SizedBox(
          width: 320,
          child: ValueListenableBuilder(
            valueListenable: progress,
            builder: (context, done, _) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                NutriaText(text: t.exportProgress((done * 100).round())),
                SizedBox(height: theme.dPanelPadding),
                LinearProgressIndicator(
                  value: done,
                  color: theme.cAccent,
                  backgroundColor: theme.cDivider,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  try {
    return await work(onProgress);
  } finally {
    if (shown != null) {
      navigator.pop();
      await shown;
    }
    progress.dispose();
  }
}
