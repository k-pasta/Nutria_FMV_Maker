// What a Twine passage does, read from its SugarCube or Harlowe source:
// the variables it sets, its links (with their conditions and setters),
// its jumps, its prose, and what couldn't be read. Expressions are turned
// into Nutria FMV's own language.
import 'package:nutria_fmv_maker/core/import/twine/twine_story.dart';
import 'package:nutria_fmv_protocol/nutria_fmv_protocol.dart';

/// The kind of value a variable is given, when it can be told.
enum TwineValueKind { number, boolean, text, list }

/// A change to variable [variable] (already a valid Nutria FMV name).
class TwineSet {
  const TwineSet(
    this.variable,
    this.operation,
    this.value, {
    this.kind,
    this.initial,
  });

  final String variable;
  final FmvChangeOperation operation;

  /// An expression, or for texts and list items, the text.
  final String value;

  /// What [value] is, when it's plain to see.
  final TwineValueKind? kind;

  /// The value itself when it's written out (a number, true/false, a text,
  /// a list of items): a starting value, in the story's start-up passage.
  final Object? initial;
}

/// A way out of a passage: a link (with its [text]) or a jump ([text]
/// `null`), taken only while [condition] holds, setting [sets] first.
class TwineExit {
  const TwineExit({
    required this.target,
    this.text,
    this.condition,
    this.sets = const [],
  });

  final String? text;
  final String target;
  final String? condition;
  final List<TwineSet> sets;

  bool get isJump => text == null;
}

/// Everything read from one passage.
class PassageScript {
  final List<TwineSet> sets = [];
  final List<TwineExit> exits = [];
  final StringBuffer prose = StringBuffer();

  /// What couldn't be read (as written), and other things to look at.
  final List<String> notes = [];
}

/// Reads passage [text] written for [format].
PassageScript readPassageScript(String text, TwineFormat format) {
  final script = PassageScript();
  final reader = _Reader(format, script);
  format == TwineFormat.harlowe
      ? reader.harlowe(text, null)
      : reader.sugarCube(text, null);
  return script;
}

/// [raw] (a Twine variable's name, without `$`; [temporary] for `_name`)
/// as a valid name that isn't a word of expressions.
String twineVariableName(String raw, {bool temporary = false}) {
  var name = raw.replaceAll(RegExp(r'[^\p{L}\p{N}_-]', unicode: true), '_');
  if (temporary) name = 'temp_$name';
  if (!RegExp(r'^\p{L}', unicode: true).hasMatch(name)) name = 'v$name';
  if (fmvReservedWords.contains(name.toLowerCase())) name = '${name}_';
  return name;
}

/// [source], an expression written for [format], in Nutria FMV's
/// language; `null` if it uses something there's no equivalent for.
String? convertTwineExpression(String source, TwineFormat format) {
  var text = source.trim();
  if (format != TwineFormat.harlowe) {
    // $bag.includes("key") as (bag contains "key"), in brackets so `not`
    // before it means what it did.
    text = text.replaceAllMapped(
      RegExp(r"""([$_]\w+)\.includes\s*\(((?:[^()"']|"[^"]*"|'[^']*')*)\)"""),
      (m) => '(${m.group(1)} contains ${m.group(2)})',
    );
  }
  if (format == TwineFormat.harlowe) {
    // Before strings are told apart: these contain quotes.
    text = text
        .replaceAllMapped(
          RegExp(r'''\(history:\)\s*contains\s*("[^"]*"|'[^']*')'''),
          (m) => 'visited(${m.group(1)})',
        )
        .replaceAllMapped(
          RegExp(r"(\$\w+)'s\s+length"),
          (m) => 'count(${m.group(1)})',
        )
        .replaceAllMapped(
          RegExp(r'length\s+of\s+(\$\w+)'),
          (m) => 'count(${m.group(1)})',
        )
        .replaceAll(RegExp(r"\bisn't\b"), 'is not');
  }
  final out = StringBuffer();
  for (final (isText, part) in _splitStrings(text)) {
    if (isText) {
      // One kind of quotes, without the ones a text can't hold.
      out.write('"${part.substring(1, part.length - 1).replaceAll('"', '')}"');
      continue;
    }
    final converted = format == TwineFormat.harlowe
        ? _harloweCode(part)
        : _sugarCubeCode(part);
    if (converted == null) return null;
    out.write(_variables(converted));
  }
  var result = out.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
  if (format != TwineFormat.harlowe) result = _visitedAsTest(result);
  return _unbracketed(result);
}

/// SugarCube's `visited("P")` counts, and a count of 0 is false: used as a
/// test (compared with nothing), it's our `visited("P")`.
String _visitedAsTest(String text) => text.replaceAllMapped(
  RegExp(
    r'(?<![=≠<>≤≥+\-*/%]\s*)visits\(("[^"]*")\)'
    r'(?!\s*([=≠<>≤≥+\-*/%]|(is|gt|gte|lt|lte|eq|neq)\b))',
  ),
  (m) => 'visited(${m.group(1)})',
);

/// [text] without brackets around all of it.
String _unbracketed(String text) {
  if (!text.startsWith('(') || !text.endsWith(')')) return text;
  var depth = 0;
  var quoted = false;
  for (var i = 0; i < text.length; i++) {
    if (text[i] == '"') quoted = !quoted;
    if (quoted) continue;
    if (text[i] == '(') depth++;
    if (text[i] == ')') depth--;
    // Closed before the end: the brackets don't hold all of it.
    if (depth == 0 && i < text.length - 1) return text;
  }
  return text.substring(1, text.length - 1).trim();
}

String? _sugarCubeCode(String code) => code
    .replaceAllMapped(
      RegExp(r'Math\.(round|floor|ceil|abs|min|max)\s*\('),
      (m) => '${m.group(1)}(',
    )
    .replaceAllMapped(
      RegExp(r'([$_]\w+)\.length\b'),
      (m) => 'count(${m.group(1)})',
    )
    // SugarCube's visited() counts.
    .replaceAll(RegExp(r'\bvisited\s*\('), 'visits(')
    .replaceAll('===', ' = ')
    .replaceAll('!==', ' ≠ ')
    .replaceAll('==', ' = ')
    .replaceAll('!=', ' ≠ ')
    .replaceAll('&&', ' and ')
    .replaceAll('||', ' or ')
    .replaceAll(RegExp(r'!(?!=)'), ' not ');

const _harloweFunctions = {
  'round',
  'floor',
  'ceil',
  'abs',
  'min',
  'max',
  'random',
  'either',
  'visited',
  'count',
};

String? _harloweCode(String code) {
  // (name: …) calls, as name(…).
  for (final m in RegExp(r'\(([\w-]+):').allMatches(code)) {
    if (!_harloweFunctions.contains(m.group(1)!.toLowerCase())) return null;
  }
  if (RegExp(r'\bvisits\b|\bis\s+(in|a|an)\b|\bit\b').hasMatch(code)) {
    return null;
  }
  return code.replaceAllMapped(
    RegExp(r'\(([\w-]+):\s*'),
    (m) => '${m.group(1)!.toLowerCase()}(',
  );
}

/// `$name` and `_name` as valid names.
String _variables(String code) => code
    .replaceAllMapped(
      RegExp(r'(?<![\w$])\$([A-Za-z_]\w*)'),
      (m) => twineVariableName(m.group(1)!),
    )
    .replaceAllMapped(
      RegExp(r'(?<![\w$])_([A-Za-z]\w*)'),
      (m) => twineVariableName(m.group(1)!, temporary: true),
    );

/// [text] in pieces, each a quoted text (`true`) or code between them.
List<(bool, String)> _splitStrings(String text) {
  final parts = <(bool, String)>[];
  var start = 0;
  var i = 0;
  while (i < text.length) {
    final c = text[i];
    if (c == '"' || c == "'" || c == '`') {
      final end = _closingQuote(text, i);
      if (start < i) parts.add((false, text.substring(start, i)));
      parts.add((true, text.substring(i, end + 1)));
      i = start = end + 1;
      continue;
    }
    i++;
  }
  if (start < text.length) parts.add((false, text.substring(start)));
  return parts;
}

/// Where the text in quotes opened at [open] closes (the last character
/// if it doesn't).
int _closingQuote(String text, int open) {
  final quote = text[open];
  var i = open + 1;
  while (i < text.length && text[i] != quote) {
    if (text[i] == r'\') i++;
    i++;
  }
  return i < text.length ? i : text.length - 1;
}

/// [text] split at its top-level commas (and semicolons), outside quotes
/// and brackets.
List<String> _splitTop(String text, {String separators = ','}) {
  final parts = <String>[];
  var depth = 0;
  var start = 0;
  var i = 0;
  while (i < text.length) {
    final c = text[i];
    if (c == '"' || c == "'" || c == '`') {
      i = _closingQuote(text, i) + 1;
      continue;
    }
    if ('([{'.contains(c)) depth++;
    if (')]}'.contains(c)) depth--;
    if (depth == 0 && separators.contains(c)) {
      parts.add(text.substring(start, i));
      start = i + 1;
    }
    i++;
  }
  parts.add(text.substring(start));
  return [
    for (final p in parts)
      if (p.trim().isNotEmpty) p.trim(),
  ];
}

/// The end of a bracket opened at [open] ([close] matching it), outside
/// quotes; -1 if it doesn't close.
int _matching(String text, int open, String close) {
  final opening = text[open];
  var depth = 0;
  var i = open;
  while (i < text.length) {
    final c = text[i];
    if ((c == '"' || c == "'") && opening != '[') {
      i = _closingQuote(text, i) + 1;
      continue;
    }
    if (c == opening) depth++;
    if (c == close && --depth == 0) return i;
    i++;
  }
  return -1;
}

/// The texts in quotes in [args], unquoted.
List<String> _texts(String args) => [
  for (final (isText, part) in _splitStrings(args))
    if (isText) part.substring(1, part.length - 1),
];

/// `a and b`, with each part in brackets when it has `and` or `or` of its
/// own (and there's more than one); `null` when there are none.
String? _and(Iterable<String?> parts) {
  final kept = [
    for (final p in parts)
      if (p != null && p.trim().isNotEmpty) p,
  ];
  if (kept.length < 2) return kept.firstOrNull;
  return [
    for (final p in kept) RegExp(r'\b(and|or)\b').hasMatch(p) ? '($p)' : p,
  ].join(' and ');
}

/// The condition an `<<else>>` (or `(else:)`) after jumps tested on
/// [earlier] gets: what the reader writes, so the import can tell it.
String? twineOtherwise(Iterable<String> earlier) => _and(earlier.map(_not));

String _not(String condition) => RegExp(r'\s').hasMatch(condition.trim())
    ? 'not ($condition)'
    : 'not $condition';

/// A text cut short for a note.
String _short(String text) {
  final flat = text.replaceAll(RegExp(r'\s+'), ' ').trim();
  return flat.length > 120 ? '${flat.substring(0, 117)}…' : flat;
}

final _number = RegExp(r'^-?\d+(\.\d+)?$');

class _Reader {
  _Reader(this.format, this.out);

  final TwineFormat format;
  final PassageScript out;

  String? _condition(String source) {
    final converted = convertTwineExpression(source, format);
    if (converted == null) out.notes.add(_short(source));
    return converted;
  }

  // ------------------------------------------------------------ links

  /// `[[text|Target]]`, `[[text->Target]]`, `[[Target<-text]]`,
  /// `[[Target]]`, and SugarCube's `[[text|Target][$x to 1]]`.
  void link(String inner, String? condition) {
    var part = inner;
    final sets = <TwineSet>[];
    final setter = inner.indexOf('][');
    if (setter >= 0) {
      part = inner.substring(0, setter);
      sets.addAll(assignments(inner.substring(setter + 2)));
    }
    String text;
    String target;
    if (part.contains('|')) {
      final bar = part.lastIndexOf('|');
      text = part.substring(0, bar);
      target = part.substring(bar + 1);
    } else if (part.contains('->')) {
      final arrow = part.lastIndexOf('->');
      text = part.substring(0, arrow);
      target = part.substring(arrow + 2);
    } else if (part.contains('<-')) {
      final arrow = part.indexOf('<-');
      target = part.substring(0, arrow);
      text = part.substring(arrow + 2);
    } else {
      text = target = part;
    }
    out.exits.add(
      TwineExit(
        text: text.trim(),
        target: target.trim(),
        condition: condition,
        sets: sets,
      ),
    );
  }

  // ------------------------------------------------------ assignments

  /// The changes [source] makes (`$x to 1, $y += 2`, `$bag.push("key")`).
  List<TwineSet> assignments(String source) {
    final sets = <TwineSet>[];
    for (final one in _splitTop(source, separators: ',;')) {
      final read = assignment(one);
      if (read == null) {
        out.notes.add(_short(one));
      } else {
        sets.addAll(read);
      }
    }
    return sets;
  }

  List<TwineSet>? assignment(String source) {
    final list = RegExp(
      r'^([$_])(\w+)\.(push|pushUnique|delete)\s*\(([\s\S]*)\)$',
    ).firstMatch(source.trim());
    if (list != null) {
      final name = twineVariableName(
        list.group(2)!,
        temporary: list.group(1) == '_',
      );
      final operation = list.group(3) == 'delete'
          ? FmvChangeOperation.removeItem
          : FmvChangeOperation.addItem;
      return [
        for (final item in _splitTop(list.group(4)!))
          TwineSet(name, operation, _item(item), kind: TwineValueKind.list),
      ];
    }
    final m = RegExp(
      r'^([$_])(\w+)\s*(to|=(?!=)|\+=|-=|\*=|/=)\s*([\s\S]+)$',
    ).firstMatch(source.trim());
    if (m == null) return null;
    final name = twineVariableName(m.group(2)!, temporary: m.group(1) == '_');
    final raw = '${m.group(1)}${m.group(2)}';
    var value = m.group(4)!.trim();
    final operation = switch (m.group(3)) {
      '+=' => FmvChangeOperation.add,
      '-=' => FmvChangeOperation.subtract,
      '*=' => FmvChangeOperation.multiply,
      '/=' => FmvChangeOperation.divide,
      _ => FmvChangeOperation.set,
    };
    if (format == TwineFormat.harlowe) {
      value = value.replaceAll(RegExp(r'\bit\b'), raw);
    }
    if (operation == FmvChangeOperation.set) {
      final asList = _listValue(name, raw, value);
      if (asList != null) return asList;
    }
    // A literal: its kind, and the starting value it gives.
    if (_number.hasMatch(value)) {
      return [
        TwineSet(
          name,
          operation,
          value,
          kind: TwineValueKind.number,
          initial: double.parse(value),
        ),
      ];
    }
    if (value == 'true' || value == 'false') {
      return [
        TwineSet(
          name,
          operation,
          value,
          kind: TwineValueKind.boolean,
          initial: value == 'true',
        ),
      ];
    }
    final quoted = RegExp(r'''^(["'`])([^"'`]*)\1$''').firstMatch(value);
    if (quoted != null) {
      return [
        TwineSet(
          name,
          operation,
          quoted.group(2)!,
          kind: TwineValueKind.text,
          initial: quoted.group(2),
        ),
      ];
    }
    final converted = convertTwineExpression(value, format);
    if (converted == null) return null;
    // x to x + 1 reads better as "add 1".
    final step = RegExp(
      '^${RegExp.escape(name)}\\s*([+-])\\s*(.+)\$',
    ).firstMatch(converted);
    if (operation == FmvChangeOperation.set &&
        step != null &&
        !RegExp(r'[+\-*/]|\band\b|\bor\b').hasMatch(step.group(2)!)) {
      return [
        TwineSet(
          name,
          step.group(1) == '+'
              ? FmvChangeOperation.add
              : FmvChangeOperation.subtract,
          step.group(2)!.trim(),
          kind: TwineValueKind.number,
        ),
      ];
    }
    return [TwineSet(name, operation, converted)];
  }

  /// Lists: `[]`, `["a", "b"]`, Harlowe's `(a: …)`, `$x + (a: "key")` and
  /// `$x - (a: "key")`; `null` for other values.
  List<TwineSet>? _listValue(String name, String raw, String value) {
    final literal =
        RegExp(r'^\[([\s\S]*)\]$').firstMatch(value) ??
        RegExp(r'^\(a:\s*([\s\S]*)\)$').firstMatch(value);
    if (literal != null) {
      final items = [for (final i in _splitTop(literal.group(1)!)) _item(i)];
      return [
        TwineSet(
          name,
          FmvChangeOperation.clear,
          '',
          kind: TwineValueKind.list,
          initial: items,
        ),
        for (final item in items)
          TwineSet(
            name,
            FmvChangeOperation.addItem,
            item,
            kind: TwineValueKind.list,
          ),
      ];
    }
    final change = RegExp(
      '^${RegExp.escape(raw)}\\s*([+-])\\s*\\(a:\\s*([\\s\\S]*)\\)\$',
    ).firstMatch(value);
    if (change != null) {
      return [
        for (final item in _splitTop(change.group(2)!))
          TwineSet(
            name,
            change.group(1) == '+'
                ? FmvChangeOperation.addItem
                : FmvChangeOperation.removeItem,
            _item(item),
            kind: TwineValueKind.list,
          ),
      ];
    }
    return null;
  }

  /// A list item: the text in quotes, or what's written.
  String _item(String source) {
    final texts = _texts(source);
    return texts.length == 1 ? texts.single : source.trim();
  }

  // -------------------------------------------------------- SugarCube

  void sugarCube(String text, String? condition) {
    var i = 0;
    while (i < text.length) {
      if (text.startsWith('[[', i)) {
        final end = text.indexOf(']]', i + 2);
        if (end < 0) break;
        link(text.substring(i + 2, end), condition);
        i = end + 2;
        continue;
      }
      if (text.startsWith('<<', i)) {
        final end = _macroEnd(text, i + 2);
        if (end < 0) break;
        i = _sugarCubeMacro(text, i, end, condition);
        continue;
      }
      out.prose.write(text[i]);
      i++;
    }
  }

  /// The `>>` closing the macro whose name starts at [from].
  int _macroEnd(String text, int from) {
    var i = from;
    while (i < text.length - 1) {
      final c = text[i];
      if (c == '"' || c == "'") {
        i = _closingQuote(text, i) + 1;
        continue;
      }
      if (c == '>' && text[i + 1] == '>') return i;
      i++;
    }
    return -1;
  }

  /// Where `<</name>>` closing the macro ending at [from] starts, with the
  /// `<<else…>>` (by [branches]) between, at its own depth; and its end.
  (int, int)? _block(
    String text,
    int from,
    String name, {
    List<(int, int, String)>? branches,
  }) {
    var depth = 1;
    var i = from;
    while (i < text.length) {
      if (!text.startsWith('<<', i)) {
        i++;
        continue;
      }
      final end = _macroEnd(text, i + 2);
      if (end < 0) return null;
      final body = text.substring(i + 2, end).trim();
      final word = body.split(RegExp(r'\s+')).first;
      if (word == name) depth++;
      if (word == '/$name' || word == 'end$name') {
        if (--depth == 0) return (i, end + 2);
      }
      if (depth == 1 && branches != null && word.startsWith('else')) {
        branches.add((i, end + 2, body));
      }
      i = end + 2;
    }
    return null;
  }

  int _sugarCubeMacro(String text, int start, int end, String? condition) {
    final body = text.substring(start + 2, end).trim();
    final name = body.split(RegExp(r'\s+')).first;
    final args = body.substring(name.length).trim();
    final after = end + 2;
    switch (name) {
      case 'set' || 'run':
        final sets = assignments(args);
        if (condition == null) {
          out.sets.addAll(sets);
        } else if (sets.isNotEmpty) {
          out.notes.add(_short('<<$body>>'));
        }
        return after;
      case 'if':
        final branches = <(int, int, String)>[];
        final block = _block(text, after, 'if', branches: branches);
        if (block == null) {
          out.notes.add(_short('<<$body>>'));
          return after;
        }
        final heads = [(start, after, body), ...branches];
        final before = <String>[];
        for (final (k, (_, headEnd, head)) in heads.indexed) {
          final bodyEnd = k + 1 < heads.length ? heads[k + 1].$1 : block.$1;
          final word = head.split(RegExp(r'\s+')).first;
          final rest = head.substring(word.length).trim();
          // <<else>>, or <<elseif …>> (also written <<else if …>>).
          final own = word == 'else' && !rest.startsWith('if ')
              ? null
              : _condition(word == 'else' ? rest.substring(3) : rest);
          sugarCube(
            text.substring(headEnd, bodyEnd),
            _and([condition, ...before.map(_not), own]),
          );
          if (own != null) before.add(own);
        }
        return block.$2;
      case 'link' || 'button':
        final block = _block(text, after, name);
        final inner = block == null ? '' : text.substring(after, block.$1);
        final nested = PassageScript();
        _Reader(format, nested).sugarCube(inner, null);
        out.notes.addAll(nested.notes);
        final linkArgs = RegExp(r'^\[\[(.*)\]\]$').firstMatch(args);
        final texts = _texts(args);
        final label = linkArgs != null
            ? linkArgs.group(1)!.split(RegExp(r'\||->')).first
            : texts.firstOrNull ?? args;
        final target = linkArgs != null
            ? linkArgs.group(1)!.split(RegExp(r'\||->')).last
            : texts.length > 1
            ? texts[1]
            : nested.exits.where((e) => e.isJump).firstOrNull?.target;
        if (target == null) {
          out.notes.add(_short('<<$body>>'));
        } else {
          out.exits.add(
            TwineExit(
              text: label.trim(),
              target: target.trim(),
              condition: condition,
              sets: nested.sets,
            ),
          );
        }
        return block?.$2 ?? after;
      case 'goto':
        final linkArgs = RegExp(r'^\[\[(.*)\]\]$').firstMatch(args);
        final target =
            linkArgs?.group(1)!.split(RegExp(r'\||->')).last ??
            _texts(args).firstOrNull;
        if (target == null) {
          out.notes.add(_short('<<$body>>'));
        } else {
          out.exits.add(TwineExit(target: target.trim(), condition: condition));
        }
        return after;
      case 'nobr' || 'silently' || '/nobr' || '/silently':
        // Only how the text is shown: read what's inside as usual.
        return after;
      default:
        out.notes.add(_short('<<$body>>'));
        return after;
    }
  }

  // ---------------------------------------------------------- Harlowe

  void harlowe(String text, String? condition) {
    var i = 0;
    // The conditions of the (if:)/(else-if:) chain just read, for (else:).
    List<String>? chain;
    while (i < text.length) {
      if (text.startsWith('[[', i)) {
        final end = text.indexOf(']]', i + 2);
        if (end < 0) break;
        link(text.substring(i + 2, end), condition);
        i = end + 2;
        chain = null;
        continue;
      }
      final macro = RegExp(r'\(([\w-]+):').matchAsPrefix(text, i);
      if (macro == null) {
        if (text[i].trim().isNotEmpty) chain = null;
        out.prose.write(text[i]);
        i++;
        continue;
      }
      final end = _matching(text, i, ')');
      if (end < 0) break;
      final name = macro.group(1)!.toLowerCase().replaceAll('-', '');
      final args = text.substring(macro.end, end).trim();
      // The hook it changes: [ … ] right after it.
      var next = end + 1;
      String? hook;
      var j = next;
      while (j < text.length && (text[j] == ' ' || text[j] == '\t')) {
        j++;
      }
      if (j < text.length && text[j] == '[' && !text.startsWith('[[', j)) {
        final close = _matching(text, j, ']');
        if (close > 0) {
          hook = text.substring(j + 1, close);
          next = close + 1;
        }
      }
      final whole = text.substring(i, next);
      switch (name) {
        case 'set' || 'put':
          final sets = name == 'put' ? _puts(args) : assignments(args);
          if (condition == null) {
            out.sets.addAll(sets);
          } else if (sets.isNotEmpty) {
            out.notes.add(_short(whole));
          }
          if (hook != null) harlowe(hook, condition);
          chain = null;
        case 'if' || 'unless':
          final own = _condition(args);
          final test = own == null
              ? null
              : name == 'unless'
              ? _not(own)
              : own;
          if (hook != null) harlowe(hook, _and([condition, test]));
          chain = [?test];
        case 'elseif' || 'else':
          final previous = chain;
          if (previous == null) {
            out.notes.add(_short(whole));
          } else {
            final own = name == 'else' ? null : _condition(args);
            if (hook != null) {
              harlowe(hook, _and([condition, ...previous.map(_not), own]));
            }
            chain = [...previous, ?own];
          }
        case 'link' || 'linkreveal':
          final nested = PassageScript();
          _Reader(format, nested).harlowe(hook ?? '', null);
          out.notes.addAll(nested.notes);
          final target = nested.exits
              .where((e) => e.isJump)
              .firstOrNull
              ?.target;
          if (target == null) {
            out.notes.add(_short(whole));
          } else {
            out.exits.add(
              TwineExit(
                text: _texts(args).firstOrNull ?? args,
                target: target,
                condition: condition,
                sets: nested.sets,
              ),
            );
          }
          chain = null;
        case 'linkgoto' || 'linkrevealgoto':
          final texts = _texts(args);
          final nested = PassageScript();
          if (hook != null) _Reader(format, nested).harlowe(hook, null);
          if (texts.isEmpty) {
            out.notes.add(_short(whole));
          } else {
            out.exits.add(
              TwineExit(
                text: texts.first,
                target: texts.last,
                condition: condition,
                sets: nested.sets,
              ),
            );
          }
          chain = null;
        case 'goto':
          final target = _texts(args).firstOrNull;
          if (target == null) {
            out.notes.add(_short(whole));
          } else {
            out.exits.add(TwineExit(target: target, condition: condition));
          }
          chain = null;
        default:
          out.notes.add(_short(whole));
          chain = null;
      }
      i = next;
    }
  }

  /// `(put: 1 into $x, …)` as changes.
  List<TwineSet> _puts(String args) {
    final sets = <TwineSet>[];
    for (final one in _splitTop(args)) {
      final m = RegExp(r'^([\s\S]+?)\s+into\s+([$_]\w+)$').firstMatch(one);
      final read = m == null
          ? null
          : assignment('${m.group(2)} to ${m.group(1)}');
      if (read == null) {
        out.notes.add(_short(one));
      } else {
        sets.addAll(read);
      }
    }
    return sets;
  }
}
