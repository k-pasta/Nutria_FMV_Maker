// Expressions while typing: colored tokens, the mistake underlined, `*`
// shown as `×`; plain texts with their `$name`s; and what can complete the
// word being typed.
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

/// A value type in words, for completions (the default: its Dart name).
typedef TypeNamer = String Function(FmvValueType type);

String _plainTypeName(FmvValueType type) => type.name;

/// Completes something in a text: the spot and what goes there, or `null`.
typedef Completer = CompletionSpot? Function(String text, int cursor);

/// The variables ([types]) starting with [typed], shortest first, except
/// [word] (already whole), each with its type in words.
List<Completion> _variablesStartingWith(
  String typed,
  String word,
  Map<String, FmvValueType> types,
  TypeNamer typeName,
) {
  final lower = typed.toLowerCase();
  final names =
      types.keys
          .where((n) => n.toLowerCase().startsWith(lower) && n != word)
          .toList()
        ..sort((a, b) => a.length.compareTo(b.length));
  return [
    for (final name in names)
      Completion(name, CompletionKind.variable, detail: typeName(types[name]!)),
  ];
}

/// Completes a field holding one variable's name: the whole [text] (a `$`
/// before it is kept) is the word, and only variables are offered.
CompletionSpot? variableNameCompletionsAt(
  String text,
  int cursor, {
  required Map<String, FmvValueType> types,
  TypeNamer typeName = _plainTypeName,
}) {
  final start = text.startsWith(r'$') ? 1 : 0;
  if (cursor < start || cursor > text.length) return null;
  final word = text.substring(start);
  final items = _variablesStartingWith(
    text.substring(start, cursor),
    word,
    types,
    typeName,
  );
  return items.isEmpty ? null : (start: start, end: text.length, items: items);
}

/// Completes a variable's name after a `$` in a text (answers, questions,
/// screen texts): the name being typed right after the `$` before [cursor].
/// `$$` (a written `$`) offers nothing.
CompletionSpot? dollarCompletionsAt(
  String text,
  int cursor, {
  required Map<String, FmvValueType> types,
  TypeNamer typeName = _plainTypeName,
}) {
  if (cursor < 0 || cursor > text.length) return null;
  var start = cursor;
  while (start > 0 && _isNameChar(text[start - 1])) {
    start--;
  }
  if (start == 0 || text[start - 1] != r'$') return null;
  if (start >= 2 && text[start - 2] == r'$') return null;
  var end = cursor;
  while (end < text.length && _isNameChar(text[end])) {
    end++;
  }
  final items = _variablesStartingWith(
    text.substring(start, cursor),
    text.substring(start, end),
    types,
    typeName,
  );
  return items.isEmpty ? null : (start: start, end: end, items: items);
}

/// What the word at [cursor] in [text] could become, best first: variables
/// ([types], with their type from [typeName]), functions and words
/// starting with it, and inside `visited("…")` or `visits("…")`, the names
/// of [nodes]. `null` when there's nothing to offer (or the word is
/// already whole).
CompletionSpot? completionsAt(
  String text,
  int cursor, {
  Map<String, FmvValueType> types = const {},
  Set<String>? nodes,
  TypeNamer typeName = _plainTypeName,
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
  final calls = end < text.length && text[end] == '(';
  final items = [
    ..._variablesStartingWith(typed, word, types, typeName),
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
/// functions each in their color (never bold, so they wrap as measured),
/// names that aren't known in the accent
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
        underlined(i) != underlined(start);
    if (!split) continue;
    children.add(
      TextSpan(
        text: source.substring(start, i).replaceAll('*', '×'),
        style: TextStyle(
          color: colors[start],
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

/// [text] as a plain text (not an expression): in the field's own color,
/// with each `$name` of a variable ([types]) in the variables' color, as
/// the Player shows it (`fmvInterpolate`: the longest name that fits).
List<InlineSpan> plainTextSpans(
  AppTheme theme,
  String text, {
  Map<String, FmvValueType> types = const {},
}) {
  final names = types.keys.toList()
    ..sort((a, b) => b.length.compareTo(a.length));
  final children = <InlineSpan>[];
  var plainFrom = 0;
  var i = 0;
  while (i < text.length) {
    if (text[i] != r'$') {
      i++;
      continue;
    }
    if (i + 1 < text.length && text[i + 1] == r'$') {
      i += 2;
      continue;
    }
    final name = names.where((n) => text.startsWith(n, i + 1)).firstOrNull;
    if (name == null) {
      i++;
      continue;
    }
    if (i > plainFrom) {
      children.add(TextSpan(text: text.substring(plainFrom, i)));
    }
    final end = i + 1 + name.length;
    children.add(
      TextSpan(
        text: text.substring(i, end),
        style: TextStyle(color: theme.cCodeVariable),
      ),
    );
    i = plainFrom = end;
  }
  if (plainFrom < text.length) {
    children.add(TextSpan(text: text.substring(plainFrom)));
  }
  return children;
}

final _word = RegExp(r'^\p{L}[\p{L}\p{N}_-]*$', unicode: true);

/// A controller for expression fields. [types] are the variables, by name;
/// [nodes], the names `visited("…")` may use (any, if `null`).
class ExpressionTextEditingController extends TextEditingController {
  ExpressionTextEditingController({
    super.text,
    this.types = const {},
    this.nodes,
    this.textValue = false,
    this.bareWordText = false,
  });

  Map<String, FmvValueType> types;
  Set<String>? nodes;

  /// Whether the value is a text's (a text or list variable's): unless it
  /// is a text expression (`"…"`, `either(…)`), the Player takes it as
  /// plain text, so it is drawn as one ([plainTextSpans]).
  bool textValue;

  /// Whether a single word that isn't a variable's name (or true or false)
  /// is a text, as in a Simple row of a text or list variable.
  bool bareWordText;

  /// Whether the text is taken as plain text rather than an expression.
  bool get isPlainText =>
      textValue && text.trim().isNotEmpty && !fmvTextExpression(text, types);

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
    final word = source.trim();
    final children = isPlainText
        ? plainTextSpans(theme, source, types: types)
        : bareWordText &&
              _word.hasMatch(word) &&
              !types.containsKey(word) &&
              !const {'true', 'false'}.contains(word.toLowerCase())
        ? [
            TextSpan(
              text: source,
              style: TextStyle(color: theme.cCodeText),
            ),
          ]
        : expressionSpans(theme, source, types: types, nodes: nodes);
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
