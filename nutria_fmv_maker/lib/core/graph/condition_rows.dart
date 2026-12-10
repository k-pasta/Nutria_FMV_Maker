// Conditions as rows (variable · sign · value, all or any) and back: the
// row view of an expression that is a flat `and` or `or` of comparisons.
import 'package:nutria_fmv_maker/core/document/node.dart';
import 'package:nutria_fmv_maker/core/document/variable.dart';

/// The sign of a condition row, written the way people read it.
enum ConditionSign {
  equal('='),
  notEqual('≠'),
  less('<'),
  lessOrEqual('≤'),
  greater('>'),
  greaterOrEqual('≥'),
  contains('contains');

  const ConditionSign(this.symbol);

  /// How it's shown and written into the expression.
  final String symbol;
}

/// The other ways a sign can be written in an expression (Twine's
/// included), each with the sign it means. Longer ones first, so `<=` is
/// read before `<`.
const _signSpellings = <(String, ConditionSign)>[
  ('==', ConditionSign.equal),
  ('!=', ConditionSign.notEqual),
  ('<>', ConditionSign.notEqual),
  ('<=', ConditionSign.lessOrEqual),
  ('>=', ConditionSign.greaterOrEqual),
  ('≠', ConditionSign.notEqual),
  ('≤', ConditionSign.lessOrEqual),
  ('≥', ConditionSign.greaterOrEqual),
  ('=', ConditionSign.equal),
  ('<', ConditionSign.less),
  ('>', ConditionSign.greater),
];

/// The signs a variable of each kind can be compared with: true/false and
/// text only = and ≠, lists only `contains`.
List<ConditionSign> signsFor({
  bool isBool = false,
  bool isText = false,
  bool isList = false,
}) => isList
    ? const [ConditionSign.contains]
    : isBool || isText
    ? const [ConditionSign.equal, ConditionSign.notEqual]
    : const [
        ConditionSign.equal,
        ConditionSign.notEqual,
        ConditionSign.less,
        ConditionSign.lessOrEqual,
        ConditionSign.greater,
        ConditionSign.greaterOrEqual,
      ];

/// [row] with [variable] picked: a sign that doesn't fit its kind becomes
/// the first that does, and true/false starts at `true`.
ConditionRow conditionRowWith(ConditionRow row, Variable variable) {
  final signs = signsFor(
    isBool: variable is BoolVariable,
    isText: variable is TextVariable,
    isList: variable is ListVariable,
  );
  return row.copyWith(
    variable: variable.name,
    sign: signs.contains(row.sign) ? row.sign : signs.first,
    value: variable is BoolVariable && row.value.trim().isEmpty
        ? 'true'
        : row.value,
  );
}

/// One row of a condition: [variable] (a name; empty while none is picked)
/// [sign] [value] (an expression; empty while none is typed).
class ConditionRow {
  const ConditionRow({
    this.variable = '',
    this.sign = ConditionSign.equal,
    this.value = '',
  });

  final String variable;
  final ConditionSign sign;
  final String value;

  bool get isEmpty =>
      variable.isEmpty && value.isEmpty && sign == ConditionSign.equal;

  ConditionRow copyWith({
    String? variable,
    ConditionSign? sign,
    String? value,
  }) => ConditionRow(
    variable: variable ?? this.variable,
    sign: sign ?? this.sign,
    value: value ?? this.value,
  );

  /// The row as written in an expression: `coins ≥ 3`; empty for an empty
  /// row, so a new condition has no text.
  String get text =>
      isEmpty ? '' : [variable, sign.symbol, value].where(_some).join(' ');

  static bool _some(String s) => s.isNotEmpty;

  @override
  bool operator ==(Object other) =>
      other is ConditionRow &&
      other.variable == variable &&
      other.sign == sign &&
      other.value == value;

  @override
  int get hashCode => Object.hash(variable, sign, value);

  @override
  String toString() => 'ConditionRow($text)';
}

/// A condition as rows: all of them must hold, or (with [any]) one is
/// enough.
typedef ConditionRows = ({List<ConditionRow> rows, bool any});

/// The rows compare node [node] shows, or `null` when its condition is
/// edited as text.
ConditionRows? compareRows(CompareNode node) =>
    node.asText ? null : conditionRowsOf(node.expression);

/// Recently read expressions: node layout asks on every frame of a drag.
final _cache = <String, ConditionRows?>{};

/// [expression] as rows, or `null` if it isn't a flat `and` (or `or`) of
/// comparisons of a variable (then it's edited as text). Empty parts are
/// empty rows, so rows being filled in stay rows. Only the shape is read,
/// not whether the names are variables, so the node layout can count rows
/// without the project.
ConditionRows? conditionRowsOf(String expression) {
  if (_cache.containsKey(expression)) return _cache[expression];
  if (_cache.length > 500) _cache.clear();
  return _cache[expression] = _read(expression);
}

ConditionRows? _read(String expression) {
  final parts = _split(expression);
  if (parts == null) return null;
  final rows = <ConditionRow>[];
  for (final part in parts.parts) {
    final row = _row(part);
    if (row == null) return null;
    rows.add(row);
  }
  return (rows: rows, any: parts.any);
}

/// The expression [rows] stand for, joined by `and` (or `or` with [any]).
String conditionExpressionOf(List<ConditionRow> rows, {bool any = false}) =>
    rows.length == 1 && rows.single.isEmpty
    ? ''
    : rows.map((r) => r.text).join(any ? ' or ' : ' and ');

/// [text] as a text value in an expression: in quotes, without the quotes
/// it can't hold.
String quoteConditionText(String text) =>
    '"${text.replaceAll(RegExp('["“”]'), '')}"';

/// The text of [value] if it is just one text in quotes, else `null`.
String? conditionTextOf(String value) {
  final match = RegExp(r'^\s*["“”]([^"“”]*)["“”]\s*$').firstMatch(value);
  return match?.group(1);
}

final _name = RegExp(r'^\$?(\p{L}[\p{L}\p{N}_-]*)', unicode: true);

/// One part (`coins ≥ 3`, `= 3`, empty) as a row, or `null`.
ConditionRow? _row(String part) {
  var rest = part.trim();
  if (rest.isEmpty) return const ConditionRow();
  var variable = '';
  final name = _name.firstMatch(rest);
  if (name != null && !_isWord(name.group(1)!)) {
    variable = name.group(1)!;
    rest = rest.substring(name.end).trimLeft();
  }
  for (final (spelling, sign) in [
    ..._signSpellings,
    ('contains', ConditionSign.contains),
  ]) {
    if (!rest.startsWith(spelling)) continue;
    final after = rest.substring(spelling.length);
    // `contains` is a word: not the start of a longer one.
    if (sign == ConditionSign.contains &&
        after.isNotEmpty &&
        _name.hasMatch(after)) {
      continue;
    }
    return ConditionRow(variable: variable, sign: sign, value: after.trim());
  }
  return null;
}

/// Words that can't be a row's variable (they'd be the condition's own
/// words).
bool _isWord(String word) =>
    const {'and', 'or', 'not', 'true', 'false'}.contains(word.toLowerCase());

/// [expression] cut at its top-level `and`s or `or`s (outside quotes and
/// brackets); `null` if it has both, or other ways of joining (`&&`).
({List<String> parts, bool any})? _split(String expression) {
  final parts = <String>[];
  String? joiner;
  var depth = 0;
  var start = 0;
  var i = 0;
  bool isNameChar(String c) => RegExp(r'[\p{L}\p{N}_$-]', unicode: true)
      .hasMatch(c);
  while (i < expression.length) {
    final c = expression[i];
    if ('"“”'.contains(c)) {
      i++;
      while (i < expression.length && !'"“”'.contains(expression[i])) {
        i++;
      }
      i++;
      continue;
    }
    if (c == '(') depth++;
    if (c == ')') depth--;
    if (c == '&' || c == '|') return null;
    if (depth == 0 && (i == 0 || !isNameChar(expression[i - 1]))) {
      for (final word in const ['and', 'or']) {
        final end = i + word.length;
        if (end <= expression.length &&
            expression.substring(i, end).toLowerCase() == word &&
            (end == expression.length || !isNameChar(expression[end]))) {
          if (joiner != null && joiner != word) return null;
          joiner = word;
          parts.add(expression.substring(start, i));
          start = end;
          i = end - 1;
          break;
        }
      }
    }
    i++;
  }
  parts.add(expression.substring(start));
  return (parts: parts, any: joiner == 'or');
}
