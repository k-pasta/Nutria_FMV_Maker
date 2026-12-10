// Expressions while typing: colored tokens, the mistake underlined, `*`
// shown as `×`; and what can complete the word being typed.
import 'package:material_ui/material_ui.dart';
import 'package:nutria_fmv_maker/ui/theme/app_theme.dart';
import 'package:nutria_fmv_protocol/nutria_fmv_protocol.dart';

/// What a completion is.
enum CompletionKind { variable, function, word, node }

/// One thing the completion list offers: [label] as listed, [insert] put in
/// place of the word being typed (with the cursor at its end), and a
/// [detail] (a variable's type, a function's form).
class Completion {
  const Completion(this.label, this.kind, {String? insert, this.detail})
    : insert = insert ?? label;

  final String label;
  final String insert;
  final CompletionKind kind;
  final String? detail;

  @override
  bool operator ==(Object other) =>
      other is Completion && other.label == label && other.kind == kind;

  @override
  int get hashCode => Object.hash(label, kind);

  @override
  String toString() => 'Completion($label)';
}

/// Where completions go in a text, and what they are: the word from
/// [start] to [end] (the cursor may be inside it) is replaced by the one
/// picked.
typedef CompletionSpot = ({int start, int end, List<Completion> items});

/// Words the completion list offers (the ones people write most).
const _completionWords = [
  'and',
  'or',
  'not',
  'true',
  'false',
  'is',
  'contains',
];

bool _isNameChar(String c) =>
    RegExp(r'[\p{L}\p{N}_-]', unicode: true).hasMatch(c);

/// What the word at [cursor] in [text] could become, best first: variables
/// ([types], with their kind), functions and words starting with it, and
/// inside `visited("…")` or `visits("…")`, the names of [nodes]. `null`
/// when there's nothing to offer (or the word is already whole).
CompletionSpot? completionsAt(
  String text,
  int cursor, {
  Map<String, FmvValueType> types = const {},
  Set<String>? nodes,
}) {
  if (cursor < 0 || cursor > text.length) return null;
  final node = _nodeNameAt(text, cursor);
  if (node != null) {
    if (nodes == null) return null;
    final (start, end) = node;
    final typed = text.substring(start, cursor).toLowerCase();
    final closed = end < text.length;
    final items = [
      for (final name in nodes.toList()..sort())
        if (name.toLowerCase().startsWith(typed) &&
            name != text.substring(start, end))
          Completion(
            name,
            CompletionKind.node,
            insert: closed ? name : '$name")',
          ),
    ];
    return items.isEmpty ? null : (start: start, end: end, items: items);
  }
  var start = cursor;
  while (start > 0 && _isNameChar(text[start - 1])) {
    start--;
  }
  var end = cursor;
  while (end < text.length && _isNameChar(text[end])) {
    end++;
  }
  final typed = text.substring(start, cursor);
  if (typed.isEmpty || !RegExp(r'^\p{L}', unicode: true).hasMatch(typed)) {
    return null;
  }
  final word = text.substring(start, end);
  final lower = typed.toLowerCase();
  bool fits(String name) =>
      name.toLowerCase().startsWith(lower) && name != word;
  final names = types.keys.where(fits).toList()
    ..sort((a, b) => a.length.compareTo(b.length));
  final calls = end < text.length && text[end] == '(';
  final items = [
    for (final name in names)
      Completion(name, CompletionKind.variable, detail: types[name]!.name),
    for (final f in fmvFunctions)
      if (fits(f.name))
        Completion(
          f.name,
          CompletionKind.function,
          // Brackets (and quotes for a node) unless they're already there.
          insert: calls ? f.name : (f.takesNode ? '${f.name}("' : '${f.name}('),
          detail: f.sample,
        ),
    for (final w in _completionWords)
      if (fits(w)) Completion(w, CompletionKind.word),
  ];
  return items.isEmpty ? null : (start: start, end: end, items: items);
}

/// The span of the node name being typed at [cursor] inside
/// `visited("…")` or `visits("…")`, from after the opening quote to before
/// the closing one (or the text's end); `null` if the cursor isn't in one.
(int, int)? _nodeNameAt(String text, int cursor) {
  final before = text.substring(0, cursor);
  final match = RegExp(
    r'visit(?:ed|s)\s*\(\s*["“]([^"“”]*)$',
  ).firstMatch(before);
  if (match == null) return null;
  final start = match.start + match.group(0)!.length - match.group(1)!.length;
  var end = cursor;
  while (end < text.length && !'"“”'.contains(text[end])) {
    end++;
  }
  return (start, end);
}

/// [source] as colored spans: variables, signs, numbers, texts and
/// functions each in their color, names that aren't known in the accent
/// color, and the mistake (if [underline]) wavy-underlined. `*` shows as
/// `×` (same length, so positions in the text stay the same).
List<InlineSpan> expressionSpans(
  AppTheme theme,
  String source, {
  Map<String, FmvValueType> types = const {},
  Set<String>? nodes,
  bool underline = true,
}) {
  final parsed = FmvExpression.parse(source, types, nodes: nodes);
  final error = !underline || source.trim().isEmpty ? null : parsed.error;
  final colors = List<Color?>.filled(source.length, null);
  final bold = List<bool>.filled(source.length, false);
  for (final token in parsed.tokens) {
    for (var i = token.start; i < token.end && i < source.length; i++) {
      colors[i] = switch (token.kind) {
        FmvTokenKind.variable => theme.cCodeVariable,
        FmvTokenKind.operator => theme.cCodeOperator,
        FmvTokenKind.number || FmvTokenKind.boolean => theme.cCodeNumber,
        FmvTokenKind.text => theme.cCodeText,
        FmvTokenKind.function => theme.cCodeFunction,
        FmvTokenKind.unknown => theme.cAccent,
        FmvTokenKind.paren => null,
      };
      bold[i] = token.kind == FmvTokenKind.variable;
    }
  }
  bool underlined(int i) =>
      error != null &&
      (error.start == error.end
          ? i == source.length - 1
          : i >= error.start && i < error.end);

  final children = <InlineSpan>[];
  var start = 0;
  for (var i = 1; i <= source.length; i++) {
    final split =
        i == source.length ||
        colors[i] != colors[start] ||
        bold[i] != bold[start] ||
        underlined(i) != underlined(start);
    if (!split) continue;
    children.add(
      TextSpan(
        text: source.substring(start, i).replaceAll('*', '×'),
        style: TextStyle(
          color: colors[start],
          fontWeight: bold[start] ? FontWeight.bold : null,
          decoration: underlined(start) ? TextDecoration.underline : null,
          decorationStyle: TextDecorationStyle.wavy,
          decorationColor: theme.cAccent,
        ),
      ),
    );
    start = i;
  }
  return children;
}

/// A controller for expression fields. [types] are the variables, by name;
/// [nodes], the names `visited("…")` may use (any, if `null`).
class ExpressionTextEditingController extends TextEditingController {
  ExpressionTextEditingController({
    super.text,
    this.types = const {},
    this.nodes,
  });

  Map<String, FmvValueType> types;
  Set<String>? nodes;

  /// What the picked completion would add, shown faintly after the cursor
  /// (only at the end, so every cursor position maps to the typed text).
  String? ghost;

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    final composing = value.composing;
    if (withComposing && composing.isValid && !composing.isCollapsed) {
      return super.buildTextSpan(
        context: context,
        style: style,
        withComposing: withComposing,
      );
    }
    final theme = context.appTheme;
    final source = text;
    final children = expressionSpans(theme, source, types: types, nodes: nodes);
    final ghost = this.ghost;
    final cursor = selection.isCollapsed ? selection.baseOffset : -1;
    if (ghost != null && ghost.isNotEmpty && cursor == source.length) {
      children.add(
        TextSpan(
          text: ghost,
          style: TextStyle(color: theme.cTextInactive.withValues(alpha: 0.5)),
        ),
      );
    }
    return TextSpan(style: style, children: children);
  }
}
