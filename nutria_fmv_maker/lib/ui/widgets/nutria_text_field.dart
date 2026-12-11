// Theme text field that stays in sync with external changes (e.g. undo).
import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutria_fmv_maker/ui/text/expression_text.dart';
import 'package:nutria_fmv_maker/ui/text/markdown_edit.dart';
import 'package:nutria_fmv_maker/ui/text/markdown_text.dart';
import 'package:nutria_fmv_maker/ui/theme/app_theme.dart';
import 'package:nutria_fmv_maker/ui/theme/ui_constants.dart';
import 'package:nutria_fmv_maker/ui/widgets/completion_list.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_context_menu.dart';
import 'package:nutria_fmv_maker/ui/widgets/raised_edge.dart';
import 'package:nutria_fmv_protocol/nutria_fmv_protocol.dart';

/// A single- or multi-line text field.
///
/// [text] is the source of truth: when it changes from outside (undo, loading
/// a project) the field updates, except while the user is typing in it.
/// [onFocusChanged] lets callers start a new undo step per editing session.
class NutriaTextField extends StatefulWidget {
  const NutriaTextField({
    super.key,
    required this.text,
    this.hint,
    this.onChanged,
    this.onFocusChanged,
    this.maxLines = 1,
    this.textAlign = TextAlign.left,
    this.isError = false,
    this.isAccented = false,
    this.inputFormatters,
    this.horizontalPadding,
    this.bareStyle,
    this.autofocus = false,
    this.onSubmitted,
    this.onEscape,
    this.markdown = false,
    this.expressionTypes,
    this.expressionNodes,
    this.textValue = false,
    this.bareWordText = false,
    this.completer,
    this.doneOnComplete = false,
    this.typeName,
    this.menu = const [],
    this.focusNode,
    this.selectAllOnFocus = false,
  });

  final String text;

  /// The field's focus, when its owner focuses it (e.g. a number field
  /// whose clicks land on a drag area above it); else its own.
  final FocusNode? focusNode;

  /// Selects all the text when the field gets the focus, ready to type
  /// over.
  final bool selectAllOnFocus;
  final String? hint;
  final ValueChanged<String>? onChanged;
  final ValueChanged<bool>? onFocusChanged;

  /// `null`: grows with the text, and Enter starts a new line.
  final int? maxLines;
  final TextAlign textAlign;

  /// Shows the text in the accent color, e.g. for a name that's taken.
  final bool isError;

  /// Shows the text in the accent color, e.g. for an overridden setting.
  final bool isAccented;

  /// Limits what can be typed, e.g. to digits.
  final List<TextInputFormatter>? inputFormatters;

  /// Space left and right of the text (default: the theme's), e.g. to make
  /// room for buttons drawn over the field's ends.
  final double? horizontalPadding;

  /// Draws only the text, in this style: no fill, no padding, no raised
  /// edge. For editing text in place, e.g. a node's name in its strip.
  final TextStyle? bareStyle;

  /// Focuses the field (and selects its text) as soon as it appears.
  final bool autofocus;

  /// Enter was pressed.
  final ValueChanged<String>? onSubmitted;

  /// Escape was pressed (e.g. to cancel an edit).
  final VoidCallback? onEscape;

  /// Story text: shows `**bold**` and `*italic*` as they look, and Ctrl+B /
  /// Ctrl+I make the selection bold or italic.
  final bool markdown;

  /// A logic expression over these variables (by name): colored as it's
  /// typed, with a list of what completes the word at the cursor (arrows
  /// pick, Tab or Enter put it in, Escape closes it).
  final Map<String, FmvValueType>? expressionTypes;

  /// The node names `visited("…")` may use in the expression (any, if
  /// `null`).
  final Set<String>? expressionNodes;

  /// The expression is a text's value: unless it is a text expression, it
  /// is drawn as the plain text the Player will take it for.
  final bool textValue;

  /// A single word that isn't a variable is a text (a Simple row's value
  /// for a text or list variable), and is colored as one.
  final bool bareWordText;

  /// What completes the text at the cursor, in place of the expression's
  /// own completions (e.g. only variables, or after a `$` in a text).
  final Completer? completer;

  /// Putting a completion in ends the editing (a field holding one name).
  final bool doneOnComplete;

  /// A variable's type in words, for the expression's completions.
  final TypeNamer? typeName;

  /// More right-click items, after the text editing ones.
  final List<NutriaContextMenuItem> menu;

  @override
  State<NutriaTextField> createState() => _NutriaTextFieldState();
}

class _NutriaTextFieldState extends State<NutriaTextField> {
  late final TextEditingController _controller = widget.expressionTypes != null
      ? ExpressionTextEditingController(
          text: widget.text,
          types: widget.expressionTypes!,
          nodes: widget.expressionNodes,
          textValue: widget.textValue,
          bareWordText: widget.bareWordText,
        )
      : widget.markdown
      ? MarkdownTextEditingController(text: widget.text)
      : TextEditingController(text: widget.text);
  late final FocusNode _focus = widget.focusNode ?? FocusNode();

  /// What can complete the word at the cursor (expressions only), and
  /// which is picked; the list shows while there is something and it
  /// wasn't closed with Escape since the last edit.
  CompletionSpot? _spot;
  int _picked = 0;
  bool _dismissed = false;
  String _lastText = '';
  OverlayEntry? _list;

  /// Single-key app shortcuts (panels, zoom, framing, play) must not fire
  /// while typing, so the field swallows every key that types a character
  /// before it reaches the app. Keys with Ctrl or Alt still get through.
  ///
  /// Clipboard keys act on the text, not on the app (which would copy or
  /// paste nodes), and Ctrl+D (duplicate nodes) does nothing.
  static final Map<ShortcutActivator, Intent> _blockedShortcuts = {
    for (final key in _typingKeys)
      SingleActivator(key): const DoNothingAndStopPropagationIntent(),
    const SingleActivator(LogicalKeyboardKey.keyC, control: true):
        CopySelectionTextIntent.copy,
    const SingleActivator(LogicalKeyboardKey.keyX, control: true):
        const CopySelectionTextIntent.cut(SelectionChangedCause.keyboard),
    const SingleActivator(LogicalKeyboardKey.keyV, control: true):
        const PasteTextIntent(SelectionChangedCause.keyboard),
    const SingleActivator(LogicalKeyboardKey.keyA, control: true):
        const SelectAllTextIntent(SelectionChangedCause.keyboard),
    const SingleActivator(LogicalKeyboardKey.keyD, control: true):
        const DoNothingAndStopPropagationIntent(),
  };

  static final List<LogicalKeyboardKey> _typingKeys = [
    for (final (first, count) in [
      (LogicalKeyboardKey.keyA, 26),
      (LogicalKeyboardKey.digit0, 10),
      (LogicalKeyboardKey.numpad0, 10),
    ])
      for (var i = 0; i < count; i++)
        ?LogicalKeyboardKey.findKeyByKeyId(first.keyId + i),
    LogicalKeyboardKey.space,
    LogicalKeyboardKey.minus,
    LogicalKeyboardKey.equal,
    LogicalKeyboardKey.add,
    LogicalKeyboardKey.comma,
    LogicalKeyboardKey.period,
    LogicalKeyboardKey.slash,
    LogicalKeyboardKey.backslash,
    LogicalKeyboardKey.semicolon,
    LogicalKeyboardKey.quote,
    LogicalKeyboardKey.bracketLeft,
    LogicalKeyboardKey.bracketRight,
    LogicalKeyboardKey.backquote,
    LogicalKeyboardKey.numpadAdd,
    LogicalKeyboardKey.numpadSubtract,
    LogicalKeyboardKey.numpadMultiply,
    LogicalKeyboardKey.numpadDivide,
    LogicalKeyboardKey.numpadDecimal,
  ];

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocus);
    _lastText = _controller.text;
    if (_completes) _controller.addListener(_onEdit);
    if (widget.autofocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _focus.requestFocus();
        _controller.selection = TextSelection(
          baseOffset: 0,
          extentOffset: _controller.text.length,
        );
      });
    }
  }

  @override
  void didUpdateWidget(NutriaTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    final controller = _controller;
    final types = widget.expressionTypes;
    if (controller is ExpressionTextEditingController && types != null) {
      controller
        ..types = types
        ..nodes = widget.expressionNodes
        ..textValue = widget.textValue
        ..bareWordText = widget.bareWordText;
    }
    if (!_focus.hasFocus && widget.text != _controller.text) {
      _controller.text = widget.text;
    }
  }

  void _onFocus() {
    setState(() {});
    if (_completes) _onEdit();
    widget.onFocusChanged?.call(_focus.hasFocus);
    if (_focus.hasFocus && widget.selectAllOnFocus) {
      _controller.selection = TextSelection(
        baseOffset: 0,
        extentOffset: _controller.text.length,
      );
    }
    // Typing may have been normalized by the model; show the stored value.
    if (!_focus.hasFocus && widget.text != _controller.text) {
      _controller.text = widget.text;
    }
  }

  @override
  void dispose() {
    _list?.remove();
    _list = null;
    _focus.removeListener(_onFocus);
    // A focus node given by the owner is the owner's to dispose.
    if (widget.focusNode == null) _focus.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final bare = widget.bareStyle;
    final field = _field(theme);
    // Our own right-click menu: the built-in one is drawn in the field's
    // coordinates, so on a zoomed-out canvas it shrinks with the node.
    final withMenu = NutriaContextMenuArea(
      fromPointerEvents: true,
      itemsAt: (_) => _menu(context),
      child: field,
    );
    // Raised a little in themes with elevation, like buttons.
    return bare != null
        ? withMenu
        : RaisedEdge(radius: theme.dButtonBorderRadius, child: withMenu);
  }

  Widget _field(AppTheme theme) {
    final focused = _focus.hasFocus;
    final radius = BorderRadius.circular(theme.dButtonBorderRadius);
    // Flat: the fill shows the field, a darker fill shows focus. A
    // wrapping field's border isn't outlined: outlined fields center their
    // text whatever the padding says.
    const hidden = BorderSide(color: Colors.transparent);
    final InputBorder border = _wraps
        ? UnderlineInputBorder(borderRadius: radius, borderSide: hidden)
        : OutlineInputBorder(borderRadius: radius, borderSide: hidden);
    final bare = widget.bareStyle;
    final onEscape = widget.onEscape;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): ?onEscape,
        if (_completes) ...{
          const SingleActivator(LogicalKeyboardKey.tab): _complete,
          // An expression is one line, wrapped: Enter ends the editing.
          if (_isExpression && !_listShown) ...{
            const SingleActivator(LogicalKeyboardKey.enter): _submit,
            const SingleActivator(LogicalKeyboardKey.numpadEnter): _submit,
          },
          if (_listShown) ...{
            const SingleActivator(LogicalKeyboardKey.enter): _complete,
            const SingleActivator(LogicalKeyboardKey.numpadEnter): _complete,
            const SingleActivator(LogicalKeyboardKey.arrowDown): () =>
                _pick(_picked + 1),
            const SingleActivator(LogicalKeyboardKey.arrowUp): () =>
                _pick(_picked - 1),
            const SingleActivator(LogicalKeyboardKey.escape): _dismiss,
          },
        },
        if (widget.markdown) ...{
          const SingleActivator(LogicalKeyboardKey.keyB, control: true): () =>
              _toggleStyle(bold: true),
          const SingleActivator(LogicalKeyboardKey.keyI, control: true): () =>
              _toggleStyle(bold: false),
        },
      },
      child: Shortcuts(
        shortcuts: _blockedShortcuts,
        child: TextField(
          controller: _controller,
          focusNode: _focus,
          onChanged: widget.onChanged,
          onSubmitted: widget.onSubmitted,
          inputFormatters: [
            ...?widget.inputFormatters,
            // Pasted lines join into one (an expression wraps instead).
            if (_isExpression) const _OneLineFormatter(),
          ],
          // Clicking elsewhere ends editing, so the app's keyboard shortcuts
          // work again (desktop fields keep focus by default).
          onTapOutside: (_) => _focus.unfocus(),
          textInputAction: widget.maxLines == null && !_isExpression
              ? TextInputAction.newline
              : TextInputAction.next,
          keyboardType: widget.maxLines == null && !_isExpression
              ? TextInputType.multiline
              : TextInputType.text,
          cursorColor: theme.cText,
          style:
              bare ??
              TextStyle(
                color: widget.isError || widget.isAccented
                    ? theme.cAccent
                    : (focused ? theme.cTextActive : theme.cText),
                fontSize: theme.dTextHeight,
              ),
          contextMenuBuilder: null,
          maxLines: widget.maxLines,
          maxLength: kTextFieldMaxLength,
          // The limit is a safety net, not something to show.
          buildCounter:
              (_, {required currentLength, required isFocused, maxLength}) =>
                  null,
          textAlign: widget.textAlign,
          // Where `_padding` puts it (outlined fields center by default).
          textAlignVertical: _wraps ? TextAlignVertical.top : null,
          decoration: bare != null
              ? InputDecoration.collapsed(
                  hintText: widget.hint,
                  hintStyle: bare.copyWith(color: theme.cTextInactive),
                )
              : InputDecoration(
                  // Allows heights below Material's 48px minimum.
                  isDense: true,
                  contentPadding: _padding(theme),
                  counterText: '',
                  hintText: widget.hint,
                  hintStyle: TextStyle(color: theme.cTextInactive),
                  border: border,
                  enabledBorder: border,
                  focusedBorder: border,
                  disabledBorder: border,
                  filled: true,
                  fillColor: focused
                      ? theme.cTextFieldActive
                      : theme.cTextField,
                ),
        ),
      ),
    );
  }

  /// Cut, Copy, Paste and Select all, as the platform labels them.
  List<NutriaContextMenuItem> _menu(BuildContext context) {
    final labels = MaterialLocalizations.of(context);
    final selection = _controller.selection;
    final hasSelection = selection.isValid && !selection.isCollapsed;
    if (!_focus.hasFocus) _focus.requestFocus();
    return [
      if (hasSelection) ...[
        NutriaContextMenuItem(
          icon: Icons.content_cut,
          label: labels.cutButtonLabel,
          onSelected: () {
            Clipboard.setData(
              ClipboardData(text: selection.textInside(_controller.text)),
            );
            _replaceSelection('');
          },
        ),
        NutriaContextMenuItem(
          icon: Icons.content_copy,
          label: labels.copyButtonLabel,
          onSelected: () => Clipboard.setData(
            ClipboardData(text: selection.textInside(_controller.text)),
          ),
        ),
      ],
      NutriaContextMenuItem(
        icon: Icons.content_paste,
        label: labels.pasteButtonLabel,
        onSelected: () async {
          final text = (await Clipboard.getData(Clipboard.kTextPlain))?.text;
          if (text != null && mounted) _replaceSelection(text);
        },
      ),
      NutriaContextMenuItem(
        icon: Icons.select_all,
        label: labels.selectAllButtonLabel,
        onSelected: () => _controller.selection = TextSelection(
          baseOffset: 0,
          extentOffset: _controller.text.length,
        ),
      ),
      if (widget.menu.isNotEmpty) ...[
        const NutriaContextMenuItem.divider(),
        ...widget.menu,
      ],
    ];
  }

  bool get _listShown => _spot != null && !_dismissed;

  bool get _isExpression => _controller is ExpressionTextEditingController;

  /// A wrapping expression, given the height `NodeMetrics.expressionHeight`
  /// measures: a row, and a line more for each line it wraps onto.
  bool get _wraps => _isExpression && widget.maxLines == null;

  /// Space around the text: one line centered in a button-high field.
  EdgeInsets _padding(AppTheme theme) {
    final horizontal = widget.horizontalPadding ?? theme.dTextfieldPadding;
    // +0.5 by eye.
    final top = (theme.dButtonHeight - theme.dTextHeight) / 2 + 0.5;
    if (!_wraps) {
      return EdgeInsets.symmetric(vertical: top, horizontal: horizontal);
    }
    // A wrapping expression's first line sits where a one-line field's
    // does (its line box is taller than the letters, so it starts a little
    // higher), and lines fill the field exactly: a row, and a line more
    // for each line it wraps onto, as `NodeMetrics.expressionHeight`
    // measures.
    final line = _lineHeight(theme);
    final first = math.max(0.0, top - 0.5);
    return EdgeInsets.fromLTRB(
      horizontal,
      first,
      horizontal,
      math.max(0.0, theme.dButtonHeight - first - line),
    );
  }

  /// Height of one line of text in this field, as the theme sets it.
  double _lineHeight(AppTheme theme) {
    final style = (Theme.of(context).textTheme.bodyLarge ?? const TextStyle())
        .merge(TextStyle(fontSize: theme.dTextHeight));
    final painter = TextPainter(
      text: TextSpan(text: ' ', style: style),
      textDirection: TextDirection.ltr,
      textScaler: TextScaler.noScaling,
    );
    final line = painter.preferredLineHeight;
    painter.dispose();
    return line;
  }

  /// Whether the field offers completions as it is typed in.
  bool get _completes => _isExpression || widget.completer != null;

  /// Enter in an expression: done editing.
  void _submit() {
    widget.onSubmitted?.call(_controller.text);
    _focus.unfocus();
  }

  /// After every edit or cursor move in an expression: what can complete
  /// the word at the cursor, shown in a list under the field.
  void _onEdit() {
    final controller = _controller;
    final text = controller.text;
    if (text != _lastText) {
      _lastText = text;
      _dismissed = false;
    }
    final selection = controller.selection;
    final completer = widget.completer;
    final spot =
        !_focus.hasFocus || !selection.isValid || !selection.isCollapsed
        ? null
        : completer != null
        ? completer(text, selection.baseOffset)
        : controller is ExpressionTextEditingController
        ? completionsAt(
            text,
            selection.baseOffset,
            types: controller.types,
            nodes: controller.nodes,
            typeName: widget.typeName ?? _typeName,
          )
        : null;
    final same =
        spot != null &&
        _spot != null &&
        spot.start == _spot!.start &&
        _sameItems(spot.items, _spot!.items);
    _spot = spot;
    if (!same) _picked = 0;
    _showList();
  }

  static bool _sameItems(List<Completion> a, List<Completion> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  /// Shows, moves or hides the list (and the faint completion) to match.
  void _showList() {
    final controller = _controller;
    final spot = _spot;
    String? ghost;
    if (_listShown) {
      final cursor = controller.selection.baseOffset;
      final typed = controller.text.substring(spot!.start, cursor);
      final insert = spot.items[_picked].insert;
      if (cursor == spot.end &&
          insert.toLowerCase().startsWith(typed.toLowerCase())) {
        ghost = insert.substring(typed.length);
      }
    }
    if (controller is ExpressionTextEditingController) controller.ghost = ghost;
    // Rebuilt for the keys the list takes (and the faint completion); the
    // overlay can't change while the tree is being built.
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _updateList();
      });
    } else {
      _updateList();
    }
  }

  void _updateList() {
    setState(() {});
    if (!_listShown) {
      _list?.remove();
      _list = null;
    } else if (_list == null) {
      _list = OverlayEntry(builder: _buildList);
      Overlay.of(context).insert(_list!);
    } else {
      _list!.markNeedsBuild();
    }
  }

  /// The list under the field, at the window's scale (whatever the zoom).
  Widget _buildList(BuildContext overlayContext) {
    final spot = _spot;
    final box = context.findRenderObject() as RenderBox?;
    if (spot == null || box == null || !box.attached) {
      return const SizedBox.shrink();
    }
    final theme = context.appTheme;
    final rect = box.localToGlobal(Offset.zero) & box.size;
    final screen = MediaQuery.sizeOf(overlayContext);
    final items = spot.items.take(kCompletionListLength).toList();
    final height = items.length * theme.dButtonHeight + 2 * 4.0;
    final below = rect.bottom + 2 + height <= screen.height;
    return Positioned(
      left: rect.left.clamp(0.0, math.max(0.0, screen.width - 220)),
      top: below ? rect.bottom + 2 : null,
      bottom: below ? null : screen.height - rect.top + 2,
      width: rect.width < 220 ? 220 : rect.width,
      // Clicks on it don't count as clicks outside the field. The overlay
      // has no Material of its own, whose text style the list needs.
      child: TextFieldTapRegion(
        child: Material(
          type: MaterialType.transparency,
          child: CompletionList(
            items: items,
            picked: _picked,
            onPicked: (i) {
              _picked = i;
              _complete();
            },
          ),
        ),
      ),
    );
  }

  /// Picks completion [index] (wrapping around).
  void _pick(int index) {
    final count = (_spot?.items.length ?? 0).clamp(0, kCompletionListLength);
    if (count == 0) return;
    _picked = index % count;
    _showList();
  }

  void _dismiss() {
    _dismissed = true;
    _showList();
  }

  /// Tab (or Enter while the list shows) in an expression: puts the picked
  /// completion in place of the word at the cursor, or, with nothing to
  /// complete, moves to the next field like Tab elsewhere.
  void _complete() {
    final spot = _spot;
    if (!_listShown || spot == null) {
      _focus.nextFocus();
      return;
    }
    final item = spot.items[_picked.clamp(0, spot.items.length - 1)];
    final value = _controller.value;
    final text = value.text.replaceRange(spot.start, spot.end, item.insert);
    if (text.length > kTextFieldMaxLength) return;
    _controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(
        offset: spot.start + item.insert.length,
      ),
    );
    if (text != value.text) widget.onChanged?.call(text);
    if (widget.doneOnComplete) _focus.unfocus();
  }

  /// Makes the selection bold or italic, or plain again (see
  /// [toggleMarkdown]), and reports the change like typing would.
  void _toggleStyle({required bool bold}) {
    final value = _controller.value;
    final selection = value.selection.isValid
        ? value.selection
        : TextSelection.collapsed(offset: value.text.length);
    final edit = toggleMarkdown(
      value.text,
      selection.start,
      selection.end,
      bold: bold,
    );
    if (edit.text.length > kTextFieldMaxLength) return;
    _controller.value = TextEditingValue(
      text: edit.text,
      selection: TextSelection(baseOffset: edit.start, extentOffset: edit.end),
    );
    if (edit.text != value.text) widget.onChanged?.call(edit.text);
  }

  /// Puts [text] in place of the selection (or at the cursor), through the
  /// field's input filters, and reports the change like typing would.
  void _replaceSelection(String text) {
    final value = _controller.value;
    final selection = value.selection.isValid
        ? value.selection
        : TextSelection.collapsed(offset: value.text.length);
    var next = value.replaced(selection, text);
    for (final formatter in widget.inputFormatters ?? const []) {
      next = formatter.formatEditUpdate(value, next);
    }
    if (next.text.length > kTextFieldMaxLength) return;
    _controller.value = next;
    if (next.text != value.text) widget.onChanged?.call(next.text);
  }
}

String _typeName(FmvValueType type) => type.name;

/// Turns line breaks into spaces.
class _OneLineFormatter extends TextInputFormatter {
  const _OneLineFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) => newValue.text.contains('\n')
      ? newValue.copyWith(text: newValue.text.replaceAll(RegExp(r'\r?\n'), ' '))
      : newValue;
}
