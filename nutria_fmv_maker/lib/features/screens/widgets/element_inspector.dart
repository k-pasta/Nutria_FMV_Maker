// The inspector's element settings: the selected element's text, picture,
// layout, size, timer or credits link, then its style.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutria_fmv_maker/core/document/media.dart';
import 'package:nutria_fmv_maker/core/document/project_document.dart';
import 'package:nutria_fmv_maker/core/document/screen.dart';
import 'package:nutria_fmv_maker/core/graph/screen_ops.dart';
import 'package:nutria_fmv_maker/core/protocol/fmv_exporter.dart';
import 'package:nutria_fmv_maker/features/nodes/widgets/logic_fields.dart';
import 'package:nutria_fmv_maker/features/project/providers/document_selectors.dart';
import 'package:nutria_fmv_maker/features/project_settings/widgets/setting_rows.dart';
import 'package:nutria_fmv_maker/features/screens/providers/screen_editor.dart';
import 'package:nutria_fmv_maker/features/screens/widgets/designer_content.dart';
import 'package:nutria_fmv_maker/features/screens/widgets/screen_rows.dart';
import 'package:nutria_fmv_maker/features/screens/widgets/style_inspector.dart';
import 'package:nutria_fmv_maker/l10n/generated/app_localizations.dart';
import 'package:nutria_fmv_maker/ui/theme/app_theme.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_button.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_text.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_text_field.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_tooltip.dart';
import 'package:nutria_fmv_protocol/nutria_fmv_protocol.dart';

/// The settings of [element], then those of its style.
class ElementInspector extends ConsumerStatefulWidget {
  const ElementInspector({super.key, required this.element});

  final ScreenElement element;

  @override
  ConsumerState<ElementInspector> createState() => _ElementInspectorState();
}

class _ElementInspectorState extends ConsumerState<ElementInspector> {
  /// The typing session of the focused field: one undo step.
  Object _typing = Object();

  void _onFocus(bool focused) {
    if (focused) _typing = Object();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final t = AppLocalizations.of(context);
    final screenEditor = ref.read(screenEditorProvider);
    final doc = ref.watch(projectDocumentProvider);
    final element = widget.element;
    final style = doc.styleOf(element);
    final styleIds = [for (final s in doc.styles) s.id];
    final removable = doc.canRemoveScreenElement(element.id);
    final isChoices = element.kind == ScreenElementKind.choices;
    final isTimer = element.kind == ScreenElementKind.timer;
    final isImage = element.kind == ScreenElementKind.image;
    return SpacedRows(
      rows: [
        Row(
          children: [
            Expanded(
              child: NutriaText(
                text: screenElementLabel(element.kind, t),
                textStyle: NutriaTextStyle.bold,
              ),
            ),
            NutriaTooltip(
              message: removable ? null : t.screenRequiredElement,
              child: NutriaButton.icon(
                icon: Icons.delete,
                isActive: removable,
                tooltip: t.screenRemoveElement,
                onTap: () => screenEditor.removeElement(element.id),
              ),
            ),
          ],
        ),
        if (element.kind == ScreenElementKind.credits)
          _CreditsLink(doc: doc, element: element),
        if (isImage) _ImagePick(doc: doc, element: element),
        if (!isChoices &&
            !isTimer &&
            !isImage &&
            element.kind != ScreenElementKind.saves)
          NutriaTextField(
            key: ValueKey('text-${element.id}'),
            text: element.text ?? '',
            markdown: true,
            completer: dollarCompleter(doc.variables, t),
            hint: element.kind == ScreenElementKind.question
                ? t.screenPreviewTextHint
                : t.screenTextHint,
            onFocusChanged: _onFocus,
            onChanged: (text) => screenEditor.setElementText(
              element.id,
              text,
              mergeKey: _typing,
            ),
          ),
        if (isChoices) ...[
          NutriaText(text: t.screenLayout, state: NutriaTextState.inactive),
          // The layouts as a row of icons: quicker to compare than a list.
          Row(
            children: [
              for (final (i, layout) in FmvChoiceLayout.values.indexed) ...[
                if (i > 0) SizedBox(width: theme.dPanelPadding / 2),
                Expanded(
                  child: NutriaButton.icon(
                    icon: choiceLayoutIcon(layout),
                    tooltip: choiceLayoutLabel(layout, t),
                    isAccented: element.layout == layout,
                    onTap: () =>
                        screenEditor.setElementLayout(element.id, layout),
                  ),
                ),
              ],
            ],
          ),
          NutriaText(
            text: choiceLayoutLabel(element.layout, t),
            state: NutriaTextState.inactive,
            sizeMultiplier: 0.85,
          ),
        ],
        if (isChoices && element.layout == FmvChoiceLayout.radial)
          NumberRow(
            label: t.screenRotation,
            text: '${element.rotation.round()}',
            onStep: (d) => screenEditor.setElementRotation(
              element.id,
              element.rotation + d * 5,
            ),
            onTyped: (degrees, {mergeKey}) => screenEditor.setElementRotation(
              element.id,
              degrees,
              mergeKey: mergeKey,
            ),
          ),
        if (!(isChoices && element.layout == FmvChoiceLayout.columns))
          FractionRow(
            label: t.screenWidth,
            value: element.width,
            step: 0.05,
            min: 0.05,
            max: 1,
            onChanged: (v, {mergeKey}) =>
                screenEditor.setElementWidth(element.id, v, mergeKey: mergeKey),
          ),
        if ((isChoices && !element.layout.fillsScreen) ||
            element.kind == ScreenElementKind.saves)
          FractionRow(
            label: t.screenGap,
            value: element.gap,
            step: 0.005,
            min: 0,
            max: 0.2,
            onChanged: (v, {mergeKey}) =>
                screenEditor.setElementGap(element.id, v, mergeKey: mergeKey),
          ),
        if (isTimer) ...[
          ChoiceRow(
            label: t.screenTimerMode,
            values: FmvTimerMode.values,
            current: element.timerMode,
            name: (mode) => timerModeLabel(mode, t),
            onPicked: (mode) =>
                screenEditor.setElementTimerMode(element.id, mode),
          ),
          FractionRow(
            label: t.screenThickness,
            value: element.thickness,
            step: 0.002,
            min: 0.002,
            max: 0.1,
            onChanged: (v, {mergeKey}) => screenEditor.setElementThickness(
              element.id,
              v,
              mergeKey: mergeKey,
            ),
          ),
        ],
        // A picture has no style: nothing of one shows on it.
        if (!isImage) ...[
          ChoiceRow(
            label: t.screenStyle,
            values: styleIds,
            current: style.id,
            name: (id) =>
                doc.styles.where((s) => s.id == id).firstOrNull?.name ?? id,
            onPicked: (id) => screenEditor.setElementStyle(element.id, id),
          ),
          StyleRows(style: style, forTimer: isTimer),
        ],
      ],
    );
  }
}

/// What Credits button [element] opens: a video or a credits screen (or a
/// new one); red while it opens nothing, which is an export problem.
class _CreditsLink extends ConsumerWidget {
  const _CreditsLink({required this.doc, required this.element});

  final ProjectDocument doc;
  final ScreenElement element;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final screenEditor = ref.read(screenEditorProvider);
    final screens = doc.screensOf(ScreenKind.credits);
    final options = <(String, VoidCallback)>[
      (
        '+ ${t.screenNewCreditsScreen}',
        () => screenEditor.newCreditsScreenFor(
          element.id,
          t.screenNewScreenName(
            screenKindLabel(ScreenKind.credits, t),
            screens.length + 1,
          ),
        ),
      ),
      for (final s in screens)
        (
          screenLabel(s, t),
          () => screenEditor.setElementLink(element.id, s.id),
        ),
      for (final m in doc.media)
        if (m.isVideo)
          (m.fileName, () => screenEditor.setElementLink(element.id, m.id)),
    ];
    final target = creditsTarget(doc, element);
    final label = switch (target) {
      final ScreenDesign s => screenLabel(s, t),
      final MediaAsset m => m.fileName,
      _ => t.screenCreditsNothing,
    };
    return SearchRow(
      label: t.screenCreditsOpens,
      text: label,
      isError: target == null,
      options: [for (final (name, _) in options) name],
      onSelected: (i) => options[i].$2(),
    );
  }
}

/// The picture image element [element] shows: one of the imported images,
/// or none.
class _ImagePick extends ConsumerWidget {
  const _ImagePick({required this.doc, required this.element});

  final ProjectDocument doc;
  final ScreenElement element;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final screenEditor = ref.read(screenEditorProvider);
    final images = [
      for (final m in doc.media)
        if (m.kind == MediaKind.image) m,
    ];
    return SearchRow(
      label: t.screenPicture,
      text: doc.mediaById(element.imageId)?.fileName ?? t.screenNoPicture,
      isPlaceholder: element.imageId == null,
      options: [t.screenNoPicture, for (final m in images) m.fileName],
      onSelected: (i) => screenEditor.setElementImage(
        element.id,
        i == 0 ? null : images[i - 1].id,
      ),
    );
  }
}
