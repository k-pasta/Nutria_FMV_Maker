// The expression language of logic nodes and answer conditions: numbers,
// true/false, "text", variables (with or without a `$`, as in Twine),
// arithmetic, comparisons, and/or/not, lists' `contains`, and functions
// (round, min, random, visited("node"), …). It also reads the words Twine
// stories use (is, is not, eq, gte, …). Both apps parse and evaluate it with
// this code, so the Maker's checks match what plays.
import 'dart:math' as math;

/// What kind of token a stretch of expression text is, for colouring.
enum FmvTokenKind {
  number,
  boolean,
  variable,
  operator,

  /// `(`, `)` and `,`.
  paren,
  unknown,

  /// A function's name: `round`, `visited`, … (only before a `(`).
  function,

  /// Quoted text: a value, or the node named in `visited("…")`.
  text,
}

/// A token of an expression, from [start] to [end] in its text. For a
/// variable, [text] is its name, without the `$` it may be written with.
class FmvToken {
  const FmvToken(this.kind, this.start, this.end, this.text);

  final FmvTokenKind kind;
  final int start;
  final int end;
  final String text;

  @override
  String toString() => 'FmvToken($kind "$text")';
}

/// The type of a value: a number, true/false, a text, or a list of texts.
enum FmvValueType {
  number,
  boolean,

  /// Added with Twine import (text variables in expressions).
  text,

  /// A list of texts (an inventory). Added with Twine import.
  list,
}

/// Why an expression can't be used, and where ([start] to [end]).
enum FmvExpressionProblem {
  empty,
  unknownVariable,
  unexpected,
  missingValue,
  unclosedParen,
  wrongType,

  /// `visited("…")` names no node ([FmvExpressionError.detail]: the name).
  unknownNode,

  /// A name before `(` that isn't a function ([FmvExpressionError.detail]).
  unknownFunction,

  /// A function given too few or too many values
  /// ([FmvExpressionError.detail]: the function).
  wrongArgumentCount,
}

class FmvExpressionError {
  const FmvExpressionError(this.problem, this.start, this.end, [this.detail]);

  final FmvExpressionProblem problem;
  final int start;
  final int end;

  /// The variable name, for [FmvExpressionProblem.unknownVariable]; the
  /// node's, for [FmvExpressionProblem.unknownNode]; the function's, for
  /// the function problems.
  final String? detail;

  @override
  String toString() => 'FmvExpressionError($problem $start-$end $detail)';
}

/// A function expressions can call: its name, how many values it takes
/// ([maxArguments] `null`: any number from [minArguments]), and a short
/// sample of its use (for completion lists and documentation).
class FmvFunction {
  const FmvFunction(
    this.name,
    this.minArguments,
    this.maxArguments,
    this.sample,
  );

  final String name;
  final int minArguments;
  final int? maxArguments;
  final String sample;

  /// Whether it takes a node's name (in quotes) rather than values.
  bool get takesNode => name == 'visited' || name == 'visits';
}

/// Every function, in the order completion lists show them.
const fmvFunctions = [
  FmvFunction('round', 1, 1, 'round(x)'),
  FmvFunction('floor', 1, 1, 'floor(x)'),
  FmvFunction('ceil', 1, 1, 'ceil(x)'),
  FmvFunction('abs', 1, 1, 'abs(x)'),
  FmvFunction('min', 1, null, 'min(a, b)'),
  FmvFunction('max', 1, null, 'max(a, b)'),
  FmvFunction('random', 2, 2, 'random(1, 6)'),
  FmvFunction('either', 1, null, 'either("a", "b")'),
  FmvFunction('count', 1, 1, 'count(list)'),
  FmvFunction('visited', 1, 1, 'visited("node")'),
  FmvFunction('visits', 1, 1, 'visits("node")'),
];

FmvFunction? _function(String name) {
  for (final f in fmvFunctions) {
    if (f.name == name) return f;
  }
  return null;
}

/// Words with a meaning in expressions, which can't be variable names.
const fmvReservedWords = {
  'and',
  'or',
  'not',
  'true',
  'false',
  'is',
  'isnot',
  'eq',
  'neq',
  'ne',
  'gt',
  'gte',
  'ge',
  'lt',
  'lte',
  'le',
  'contains',
};

/// What the story has done so far, for `visited` and `visits`, and the
/// random numbers of `random` and `either`.
class FmvHistory {
  const FmvHistory({this.visits = const {}, this.random});

  /// How many times the story went through each node, by id.
  final Map<String, int> visits;

  /// For `random` and `either`; a new one if `null`.
  final math.Random? random;
}

/// A parsed expression. [error] is set when it can't be evaluated; [tokens]
/// are always there, for colouring.
class FmvExpression {
  FmvExpression._(this.source, this.tokens, this._root, this.error);

  final String source;
  final List<FmvToken> tokens;
  final _Node? _root;
  final FmvExpressionError? error;

  bool get isValid => error == null;

  /// The type of the result, or `null` if invalid.
  FmvValueType? get type => _root?.type;

  /// The variable names used, in order of first use.
  List<String> get variables => [
        for (final t in tokens)
          if (t.kind == FmvTokenKind.variable) t.text,
      ].toSet().toList();

  /// Whether the result can have a fractional part even when every
  /// variable is a whole number (there is a division, a power or a decimal
  /// number).
  bool get mayBeFractional => tokens.any((t) =>
      (t.kind == FmvTokenKind.operator && (t.text == '/' || t.text == '^')) ||
      (t.kind == FmvTokenKind.number && t.text.contains('.')));

  /// The nodes named in `visited("…")` and `visits("…")`, in order of first
  /// use.
  List<String> get visitedNodes => [
        for (final (i, t) in tokens.indexed)
          if (_isNodeName(tokens, i)) _unquote(t.text),
      ].toSet().toList();

  /// Reads [source]. [types] gives the type of every variable that exists,
  /// by name; [nodes], if given, the names `visited("…")` may use (any, if
  /// not).
  static FmvExpression parse(
    String source,
    Map<String, FmvValueType> types, {
    Set<String>? nodes,
  }) {
    final tokens = _tokenize(source, types.keys.toSet());
    final parser = _Parser(source, tokens, types, nodes);
    final root = parser.parse();
    return FmvExpression._(
        source, tokens, parser.error == null ? root : null, parser.error);
  }

  /// The value with [values] for the variables (num, bool, String or
  /// List<String>, by name) and [visited] the nodes the story went through
  /// ([history] gives how many times, and the random numbers). Throws
  /// [FmvEvaluationError] on division by zero or a missing value.
  Object evaluate(
    Map<String, Object> values, {
    Set<String> visited = const {},
    FmvHistory history = const FmvHistory(),
  }) {
    final root = _root;
    if (root == null) throw StateError('Invalid expression: $error');
    return root.evaluate(_Env(
      values,
      visited,
      history.visits,
      history.random ?? math.Random(),
    ));
  }
}

/// Whether token [i] of [tokens] is the node named in `visited("…")` or
/// `visits("…")`.
bool _isNodeName(List<FmvToken> tokens, int i) =>
    tokens[i].kind == FmvTokenKind.text &&
    i >= 2 &&
    tokens[i - 2].kind == FmvTokenKind.function &&
    (_function(tokens[i - 2].text)?.takesNode ?? false) &&
    tokens[i - 1].text == '(';

/// [source] with the node named in each `visited("…")` (and `visits`)
/// replaced by [rename] of it (left as it is where that gives `null`): the
/// Maker writes node names, the `.fmv` node ids.
String fmvRenameVisited(String source, String? Function(String name) rename) {
  final tokens = _tokenize(source, const {});
  final out = StringBuffer();
  var at = 0;
  for (final (i, t) in tokens.indexed) {
    if (!_isNodeName(tokens, i)) continue;
    final name = rename(_unquote(t.text));
    if (name == null) continue;
    out
      ..write(source.substring(at, t.start))
      ..write('"${name.replaceAll('"', '')}"');
    at = t.end;
  }
  return (out..write(source.substring(at))).toString();
}

/// The text between the quotes of a text token (a missing closing quote
/// allowed).
String _unquote(String text) {
  final inner = text.substring(1);
  return inner.isNotEmpty && _quotes.contains(inner[inner.length - 1])
      ? inner.substring(0, inner.length - 1)
      : inner;
}

const _quotes = {'"', '“', '”'};

/// What an expression is evaluated with.
class _Env {
  const _Env(this.values, this.visited, this.visits, this.random);
  final Map<String, Object> values;
  final Set<String> visited;
  final Map<String, int> visits;
  final math.Random random;
}

/// Evaluation failed: a division by zero, or a variable without a value.
class FmvEvaluationError implements Exception {
  const FmvEvaluationError(this.message);
  final String message;

  @override
  String toString() => 'FmvEvaluationError($message)';
}

/// Rounds [value] half away from zero, the rule for whole numbers.
int fmvRound(num value) =>
    value.isNegative ? -((-value) + 0.5).floor() : (value + 0.5).floor();

// ------------------------------------------------------------------ tokens

bool _isLetter(String c) => RegExp(r'\p{L}', unicode: true).hasMatch(c);
bool _isDigit(String c) => c.codeUnitAt(0) >= 48 && c.codeUnitAt(0) <= 57;
bool _isNameChar(String c) => _isLetter(c) || _isDigit(c) || c == '_';

/// Two-character operators, then one-character ones. `×`, `÷`, `−`, `≠`,
/// `≥` and `≤` are read as `*`, `/`, `-`, `!=`, `>=` and `<=`; `=` as `==`.
const _operators2 = ['&&', '||', '<=', '>=', '==', '!=', '<>'];
const _operators1 = {
  '+': '+',
  '-': '-',
  '*': '*',
  '/': '/',
  '%': '%',
  '^': '^',
  '<': '<',
  '>': '>',
  '!': '!',
  '=': '==',
  '×': '*',
  '÷': '/',
  '−': '-',
  '≠': '!=',
  '≥': '>=',
  '≤': '<=',
};

/// Words read as operators: ours, and those of Twine's story formats
/// (SugarCube's eq, gte…; Harlowe's is, is not, contains).
const _words = {
  'and': '&&',
  'or': '||',
  'not': '!',
  'is': '==',
  'eq': '==',
  'isnot': '!=',
  'neq': '!=',
  'ne': '!=',
  'gt': '>',
  'gte': '>=',
  'ge': '>=',
  'lt': '<',
  'lte': '<=',
  'le': '<=',
  'contains': 'contains',
};

List<FmvToken> _tokenize(String s, Set<String> names) {
  final tokens = <FmvToken>[];
  var i = 0;

  /// The end of the word starting at [from] (letters, digits, `_`, and
  /// `-` where it makes a known name).
  int wordEnd(int from) {
    var end = from;
    while (end < s.length && _isNameChar(s[end])) {
      end++;
    }
    // Names may contain `-`: take it as part of the name only when that
    // makes (the start of) a known name, so `a-b` is a minus otherwise.
    while (end < s.length - 1 && s[end] == '-' && _isNameChar(s[end + 1])) {
      var next = end + 1;
      while (next < s.length && _isNameChar(s[next])) {
        next++;
      }
      final candidate = s.substring(from, next);
      if (!names.any((n) => n == candidate || n.startsWith('$candidate-'))) {
        break;
      }
      end = next;
    }
    return end;
  }

  bool parenFollows(int from) => s.substring(from).trimLeft().startsWith('(');

  while (i < s.length) {
    final c = s[i];
    if (c.trim().isEmpty) {
      i++;
      continue;
    }
    if (_isDigit(c) || (c == '.' && i + 1 < s.length && _isDigit(s[i + 1]))) {
      var end = i;
      var dot = false;
      while (end < s.length && (_isDigit(s[end]) || (s[end] == '.' && !dot))) {
        if (s[end] == '.') dot = true;
        end++;
      }
      tokens.add(FmvToken(FmvTokenKind.number, i, end, s.substring(i, end)));
      i = end;
      continue;
    }
    if (_quotes.contains(c)) {
      var end = i + 1;
      while (end < s.length && !_quotes.contains(s[end])) {
        end++;
      }
      if (end < s.length) end++;
      tokens.add(FmvToken(FmvTokenKind.text, i, end, s.substring(i, end)));
      i = end;
      continue;
    }
    // `$name`, as Twine and our texts write variables.
    if (c == r'$' && i + 1 < s.length && _isLetter(s[i + 1])) {
      final end = wordEnd(i + 1);
      tokens.add(
          FmvToken(FmvTokenKind.variable, i, end, s.substring(i + 1, end)));
      i = end;
      continue;
    }
    if (_isLetter(c)) {
      final end = wordEnd(i);
      final word = s.substring(i, end);
      final lower = word.toLowerCase();
      if (lower == 'true' || lower == 'false') {
        tokens.add(FmvToken(FmvTokenKind.boolean, i, end, lower));
      } else if (!names.contains(word) &&
          !_words.containsKey(lower) &&
          parenFollows(end)) {
        tokens.add(FmvToken(FmvTokenKind.function, i, end, lower));
      } else if (lower == 'is' &&
          RegExp(r'^\s+not\b', caseSensitive: false)
              .hasMatch(s.substring(end))) {
        // Harlowe's `is not`, one operator.
        final notEnd = end +
            RegExp(r'^\s+not', caseSensitive: false)
                .firstMatch(
                  s.substring(end),
                )!
                .end;
        tokens.add(FmvToken(FmvTokenKind.operator, i, notEnd, '!='));
        i = notEnd;
        continue;
      } else if (_words.containsKey(lower) && !names.contains(word)) {
        tokens.add(FmvToken(FmvTokenKind.operator, i, end, _words[lower]!));
      } else {
        tokens.add(FmvToken(FmvTokenKind.variable, i, end, word));
      }
      i = end;
      continue;
    }
    if (c == '(' || c == ')' || c == ',') {
      tokens.add(FmvToken(FmvTokenKind.paren, i, i + 1, c));
      i++;
      continue;
    }
    final two = i + 1 < s.length ? s.substring(i, i + 2) : '';
    if (_operators2.contains(two)) {
      tokens.add(
          FmvToken(FmvTokenKind.operator, i, i + 2, two == '<>' ? '!=' : two));
      i += 2;
      continue;
    }
    if (_operators1[c] case final normal?) {
      tokens.add(FmvToken(FmvTokenKind.operator, i, i + 1, normal));
      i++;
      continue;
    }
    tokens.add(FmvToken(FmvTokenKind.unknown, i, i + 1, c));
    i++;
  }
  return tokens;
}

// ------------------------------------------------------------------ syntax

abstract class _Node {
  FmvValueType get type;
  Object evaluate(_Env env);
}

class _Literal extends _Node {
  _Literal(this.value);
  final Object value;
  @override
  FmvValueType get type => switch (value) {
        bool() => FmvValueType.boolean,
        String() => FmvValueType.text,
        _ => FmvValueType.number,
      };
  @override
  Object evaluate(_Env env) => value;
}

class _Variable extends _Node {
  _Variable(this.name, this.type);
  final String name;
  @override
  final FmvValueType type;
  @override
  Object evaluate(_Env env) =>
      env.values[name] ?? (throw FmvEvaluationError('No value for $name'));
}

/// A function call; [type] is its result's.
class _Call extends _Node {
  _Call(this.function, this.arguments, this.type);
  final FmvFunction function;
  final List<_Node> arguments;
  @override
  final FmvValueType type;

  @override
  Object evaluate(_Env env) {
    final name = function.name;
    if (function.takesNode) {
      final node = (arguments.single as _Literal).value as String;
      final count = env.visits[node] ?? (env.visited.contains(node) ? 1 : 0);
      return name == 'visited'
          ? count > 0 || env.visited.contains(node)
          : count;
    }
    final values = [for (final a in arguments) a.evaluate(env)];
    num n(int i) => values[i] as num;
    switch (name) {
      case 'round':
        return fmvRound(n(0));
      case 'floor':
        return n(0).floor();
      case 'ceil':
        return n(0).ceil();
      case 'abs':
        return n(0).abs();
      case 'min':
        return values.cast<num>().reduce(math.min);
      case 'max':
        return values.cast<num>().reduce(math.max);
      case 'random':
        // A whole number from a to b, both included (as in Twine).
        final low = math.min(n(0), n(1)).ceil();
        final high = math.max(n(0), n(1)).floor();
        if (high < low) return low;
        return low + env.random.nextInt(high - low + 1);
      case 'either':
        return values[env.random.nextInt(values.length)];
      case 'count':
        return (values.single as List).length;
    }
    throw StateError('Unknown function $name');
  }
}

class _Unary extends _Node {
  _Unary(this.op, this.operand);
  final String op;
  final _Node operand;
  @override
  FmvValueType get type =>
      op == '!' ? FmvValueType.boolean : FmvValueType.number;
  @override
  Object evaluate(_Env env) {
    final v = operand.evaluate(env);
    return op == '!' ? !(v as bool) : -(v as num);
  }
}

class _Binary extends _Node {
  _Binary(this.op, this.left, this.right);
  final String op;
  final _Node left;
  final _Node right;

  @override
  FmvValueType get type => switch (op) {
        '+' || '-' || '*' || '/' || '%' || '^' => FmvValueType.number,
        _ => FmvValueType.boolean,
      };

  @override
  Object evaluate(_Env env) {
    // and/or skip the right side when the left decides.
    if (op == '&&') {
      return (left.evaluate(env) as bool) && (right.evaluate(env) as bool);
    }
    if (op == '||') {
      return (left.evaluate(env) as bool) || (right.evaluate(env) as bool);
    }
    final a = left.evaluate(env);
    final b = right.evaluate(env);
    if (op == '==') return a == b;
    if (op == '!=') return a != b;
    if (op == 'contains') {
      return a is List ? a.contains(b) : (a as String).contains(b as String);
    }
    final x = a as num;
    final y = b as num;
    switch (op) {
      case '+':
        return x + y;
      case '-':
        return x - y;
      case '*':
        return x * y;
      case '/':
        if (y == 0) throw const FmvEvaluationError('Division by zero');
        return x / y;
      case '%':
        if (y == 0) throw const FmvEvaluationError('Division by zero');
        // The sign of the left side, as in JavaScript (Twine).
        return x.remainder(y);
      case '^':
        return _power(x, y);
      case '<':
        return x < y;
      case '<=':
        return x <= y;
      case '>':
        return x > y;
      case '>=':
        return x >= y;
    }
    throw StateError('Unknown operator $op');
  }
}

num _power(num x, num y) {
  if (x == 0 && y < 0) throw const FmvEvaluationError('Division by zero');
  return math.pow(x, y);
}

/// Precedence climbing over the tokens.
class _Parser {
  _Parser(this.source, this.tokens, this.types, this.nodes);

  final String source;
  final List<FmvToken> tokens;
  final Map<String, FmvValueType> types;
  final Set<String>? nodes;
  var _i = 0;
  FmvExpressionError? error;

  FmvToken? get _peek => _i < tokens.length ? tokens[_i] : null;

  void _fail(FmvExpressionProblem problem, int start, int end,
      [String? detail]) {
    error ??= FmvExpressionError(problem, start, end, detail);
  }

  _Node? parse() {
    if (tokens.isEmpty) {
      _fail(FmvExpressionProblem.empty, 0, source.length);
      return null;
    }
    final node = _or();
    final extra = _peek;
    if (extra != null) {
      _fail(FmvExpressionProblem.unexpected, extra.start, extra.end);
    }
    return node;
  }

  bool _isOp(String op) {
    final t = _peek;
    return t != null && t.kind == FmvTokenKind.operator && t.text == op;
  }

  bool _isPunct(String p) {
    final t = _peek;
    return t != null && t.kind == FmvTokenKind.paren && t.text == p;
  }

  _Node? _binary(_Node? Function() next, List<String> ops) {
    var left = next();
    while (left != null && ops.any(_isOp)) {
      final opToken = tokens[_i++];
      final right = next();
      if (right == null) return null;
      left = _check(_Binary(opToken.text, left, right), opToken);
    }
    return left;
  }

  _Node? _or() => _binary(_and, ['||']);
  _Node? _and() => _binary(_not, ['&&']);

  _Node? _not() {
    if (_isOp('!')) {
      final op = tokens[_i++];
      final operand = _not();
      if (operand == null) return null;
      return _check(_Unary('!', operand), op);
    }
    return _comparison();
  }

  _Node? _comparison() =>
      _binary(_additive, ['<', '<=', '>', '>=', '==', '!=', 'contains']);
  _Node? _additive() => _binary(_multiplicative, ['+', '-']);
  _Node? _multiplicative() => _binary(_unary, ['*', '/', '%']);

  _Node? _unary() {
    if (_isOp('-')) {
      final op = tokens[_i++];
      final operand = _unary();
      if (operand == null) return null;
      return _check(_Unary('-', operand), op);
    }
    return _power();
  }

  _Node? _power() {
    final base = _atom();
    if (base == null || !_isOp('^')) return base;
    final op = tokens[_i++];
    // Right-associative: 2^3^2 is 2^(3^2).
    final exponent = _unary();
    if (exponent == null) return null;
    return _check(_Binary('^', base, exponent), op);
  }

  _Node? _atom() {
    final t = _peek;
    if (t == null) {
      _fail(FmvExpressionProblem.missingValue, source.length, source.length);
      return null;
    }
    _i++;
    switch (t.kind) {
      case FmvTokenKind.number:
        final value =
            t.text.contains('.') ? double.parse(t.text) : int.parse(t.text);
        return _Literal(value);
      case FmvTokenKind.boolean:
        return _Literal(t.text == 'true');
      case FmvTokenKind.text:
        return _Literal(_unquote(t.text));
      case FmvTokenKind.variable:
        final type = types[t.text];
        if (type == null) {
          _fail(FmvExpressionProblem.unknownVariable, t.start, t.end, t.text);
          return null;
        }
        return _Variable(t.text, type);
      case FmvTokenKind.paren when t.text == '(':
        final inner = _or();
        if (inner == null) return null;
        if (!_isPunct(')')) {
          _fail(FmvExpressionProblem.unclosedParen, t.start, t.end);
          return null;
        }
        _i++;
        return inner;
      case FmvTokenKind.function:
        return _call(t);
      case FmvTokenKind.operator || FmvTokenKind.paren || FmvTokenKind.unknown:
        _fail(FmvExpressionProblem.missingValue, t.start, t.end);
        return null;
    }
  }

  /// A function call, its name [t] just read.
  _Node? _call(FmvToken t) {
    final function = _function(t.text);
    if (function == null) {
      _fail(FmvExpressionProblem.unknownFunction, t.start, t.end, t.text);
      return null;
    }
    final open = _peek!;
    _i++;
    final arguments = <_Node>[];
    final argumentTokens = <FmvToken>[];
    if (!_isPunct(')')) {
      while (true) {
        final at = _peek;
        if (function.takesNode) {
          // visited("name"): a node's name, in quotes.
          if (at == null || at.kind != FmvTokenKind.text) {
            final where = at ?? open;
            _fail(FmvExpressionProblem.missingValue, where.start, where.end);
            return null;
          }
          _i++;
          final node = _unquote(at.text);
          if (nodes != null && !nodes!.contains(node)) {
            _fail(FmvExpressionProblem.unknownNode, at.start, at.end, node);
            return null;
          }
          arguments.add(_Literal(node));
        } else {
          final argument = _or();
          if (argument == null) return null;
          arguments.add(argument);
        }
        argumentTokens.add(at ?? open);
        if (!_isPunct(',')) break;
        _i++;
      }
    }
    if (!_isPunct(')')) {
      _fail(FmvExpressionProblem.unclosedParen, open.start, open.end);
      return null;
    }
    final close = tokens[_i++];
    final count = arguments.length;
    if (count < function.minArguments ||
        (function.maxArguments != null && count > function.maxArguments!)) {
      _fail(FmvExpressionProblem.wrongArgumentCount, t.start, close.end,
          function.name);
      return null;
    }
    // The types the values must have, and the result's.
    bool all(FmvValueType type) => arguments.every((a) => a.type == type);
    final FmvValueType? result = switch (function.name) {
      'visited' => FmvValueType.boolean,
      'visits' => FmvValueType.number,
      'count' => all(FmvValueType.list) ? FmvValueType.number : null,
      'either' => arguments.every((a) => a.type == arguments.first.type) &&
              arguments.first.type != FmvValueType.list
          ? arguments.first.type
          : null,
      _ => all(FmvValueType.number) ? FmvValueType.number : null,
    };
    if (result == null) {
      _fail(FmvExpressionProblem.wrongType, t.start, close.end, function.name);
      return null;
    }
    return _Call(function, arguments, result);
  }

  /// Fails with [FmvExpressionProblem.wrongType] at [op] if the operands
  /// don't fit the operator.
  _Node? _check(_Node node, FmvToken op) {
    bool ok;
    if (node is _Unary) {
      ok = node.op == '!'
          ? node.operand.type == FmvValueType.boolean
          : node.operand.type == FmvValueType.number;
    } else {
      final b = node as _Binary;
      ok = switch (b.op) {
        '&&' || '||' => b.left.type == FmvValueType.boolean &&
            b.right.type == FmvValueType.boolean,
        '==' ||
        '!=' =>
          b.left.type == b.right.type && b.left.type != FmvValueType.list,
        // A list has a text, or a text has a shorter one.
        'contains' => (b.left.type == FmvValueType.list ||
                b.left.type == FmvValueType.text) &&
            b.right.type == FmvValueType.text,
        _ => b.left.type == FmvValueType.number &&
            b.right.type == FmvValueType.number,
      };
    }
    if (!ok) {
      _fail(FmvExpressionProblem.wrongType, op.start, op.end);
      return null;
    }
    return node;
  }
}
