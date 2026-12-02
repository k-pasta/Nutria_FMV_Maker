// The export's dialogs: how to export (a folder, relative paths, one
// bundle file or a game), and its progress while media are copied.
import 'package:material_ui/material_ui.dart';
import 'package:nutria_fmv_maker/core/protocol/export_plan.dart';
import 'package:nutria_fmv_maker/l10n/generated/app_localizations.dart';
import 'package:nutria_fmv_maker/ui/theme/app_theme.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_modal.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_text.dart';

/// How to export, as picked in [showExportModeDialog]: [zip] is for a game.
typedef ExportChoice = ({ExportMode mode, bool zip});

/// Asks how to export; `null` if cancelled. A game is offered with
/// [game]: `true` when it can be made, `false` (shown, with why not) when
/// this copy of the Maker has no runtime, `null` (not shown) off Windows.
Future<ExportChoice?> showExportModeDialog(BuildContext context, {bool? game}) {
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
      game == true ? t.exportGameDetail : t.exportGameNoRuntime,
  };
  var zip = false;
  return showDialog<ExportChoice>(
    context: context,
    barrierColor: context.appTheme.cDimmer,
    builder: (context) {
      final theme = context.appTheme;
      return Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: NutriaModal(
          onClose: () => Navigator.of(context).pop(),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: StatefulBuilder(
              builder: (context, setState) => Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  NutriaText(
                    text: t.exportHow,
                    state: NutriaTextState.accented,
                  ),
                  for (final mode in ExportMode.values)
                    if (mode != ExportMode.game || game != null) ...[
                      SizedBox(height: theme.dPanelPadding),
                      _ModeOption(
                        title: title(mode),
                        detail: detail(mode),
                        isDefault: mode == ExportMode.folder,
                        onTap: mode == ExportMode.game && game != true
                            ? null
                            : () => Navigator.of(
                                context,
                              ).pop((mode: mode, zip: zip)),
                      ),
                    ],
                  if (game == true)
                    _Check(
                      label: t.exportGameZip,
                      value: zip,
                      onChanged: (v) => setState(() => zip = v),
                    ),
                ],
              ),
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
          padding: EdgeInsets.only(top: theme.dPanelPadding),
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

/// One way to export: its name and what it gives, as a card to click (the
/// usual choice accented; one that can't be used, with no [onTap], faded).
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
          padding: EdgeInsets.all(theme.dPanelPadding * 1.5),
          decoration: BoxDecoration(
            color: isDefault ? theme.cAccent : theme.cButton,
            borderRadius: BorderRadius.circular(theme.dButtonBorderRadius),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              NutriaText(
                text: title,
                textStyle: NutriaTextStyle.bold,
                state:
                    state ??
                    (enabled
                        ? NutriaTextState.normal
                        : NutriaTextState.inactive),
              ),
              NutriaText(
                text: detail,
                maxLines: 3,
                sizeMultiplier: 0.85,
                state: state ?? NutriaTextState.inactive,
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
    shown ??= showDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierColor: theme.cDimmer,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: NutriaModal(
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
