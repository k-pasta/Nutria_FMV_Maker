// Variables and the logic nodes that change and compare them, and how
// playback applies them.
import 'dart:math' as math;

import 'package:nutria_fmv_protocol/src/enums.dart';
import 'package:nutria_fmv_protocol/src/expression.dart';

/// The kind of a story variable.
enum FmvVariableType {
  boolean,

  /// A whole number: results are rounded. The Maker no longer writes it
  /// (its numbers are [decimal]); files that have it still play as before.
  integer,

  /// A number. The Maker's one kind of number is written as this, which
  /// Players from before it read without rounding.
  decimal,

  /// Text. It's set to a text, which may show other variables (see
  /// [fmvInterpolate]), or to a text expression (`either("a", "b")`).
  /// (Added after the first variables.)
  string,

  /// A list of texts (an inventory): items are added and removed, and
  /// `contains` tests for one. (Added with Twine import.)
  list;

  static FmvVariableType? parse(Object? value) =>
      value is String ? fmvParseEnum(values, value) : null;

  /// Its type in expressions.
  FmvValueType get valueType => switch (this) {
        boolean => FmvValueType.boolean,
        string => FmvValueType.text,
        list => FmvValueType.list,
        _ => FmvValueType.number,
      };
}

/// A named value of the story, with its value at the start and, for
/// numbers, optional limits.
class FmvVariable {
  const FmvVariable({
    required this.type,
    required this.initial,
    this.min,
    this.max,
  });

  final FmvVariableType type;

  /// A bool, int, double, String or List<String>, by [type].
  final Object initial;
  final num? min;
  final num? max;

  /// [value] as this variable stores it: rounded (half away from zero) for
  /// whole numbers, and kept between [min] and [max].
  Object store(Object value) {
    if (type == FmvVariableType.boolean) return value as bool;
    if (type == FmvVariableType.string) return value as String;
    if (type == FmvVariableType.list) {
      return List<String>.unmodifiable((value as List).map((e) => '$e'));
    }
    var number = value as num;
    if (type == FmvVariableType.integer) number = fmvRound(number);
    if (min != null && number < min!) number = min!;
    if (max != null && number > max!) number = max!;
    return type == FmvVariableType.integer ? number.toInt() : number.toDouble();
  }

  Map<String, Object?> toJson() => {
        'type': type.name,
        'initial': initial,
        if (min != null) 'min': min,
        if (max != null) 'max': max,
      };

  /// Reads a variable; `null` if its type is unknown.
  static FmvVariable? fromJson(Map<String, Object?> json) {
    final type = FmvVariableType.parse(json['type']);
    if (type == null) return null;
    final initial = json['initial'];
    num? number(Object? v) => v is num ? v : null;
    return FmvVariable(
      type: type,
      initial: switch (type) {
        FmvVariableType.boolean => initial is bool ? initial : false,
        FmvVariableType.integer => initial is num ? fmvRound(initial) : 0,
        FmvVariableType.decimal => initial is num ? initial.toDouble() : 0.0,
        FmvVariableType.string => initial is String ? initial : '',
        FmvVariableType.list => List<String>.unmodifiable(
            initial is List ? initial.map((e) => '$e') : const <String>[],
          ),
      },
      min: number(json['min']),
      max: number(json['max']),
    );
  }
}

/// What a change node does to its variable.
enum FmvChangeOperation {
  /// Variable = value (numbers and true/false).
  set,
  add,
  subtract,
  multiply,
  divide,
  power,

  /// Variable = |variable| (no value).
  absolute,

  /// Variable = not variable (no value).
  toggle,
  and,
  or,
  xor,

  /// Lists: add the value (a text) at the end, unless it's there already.
  /// (Added with lists.)
  addItem,

  /// Lists: take the value (a text) out.
  removeItem,

  /// Lists: empty it (no value).
  clear;

  static FmvChangeOperation? parse(Object? value) =>
      value is String ? fmvParseEnum(values, value) : null;

  /// Whether it needs a value (all but [absolute], [toggle] and [clear]).
  bool get takesValue => this != absolute && this != toggle && this != clear;

  /// Whether it works on true/false variables.
  bool get isForBooleans =>
      this == set || this == toggle || this == and || this == or || this == xor;

  /// Whether it works on number variables.
  bool get isForNumbers =>
      this == set ||
      this == add ||
      this == subtract ||
      this == multiply ||
      this == divide ||
      this == power ||
      this == absolute;

  /// Whether it works on lists.
  bool get isForLists => this == addItem || this == removeItem || this == clear;
}

/// How a condition compares its variable with its value.
enum FmvComparison {
  less('<'),
  lessOrEqual('<='),
  greater('>'),
  greaterOrEqual('>='),
  equal('=='),
  notEqual('!=');

  const FmvComparison(this.symbol);

  /// How it's written in an expression.
  final String symbol;

  static FmvComparison? parse(Object? value) =>
      value is String ? fmvParseEnum(values, value) : null;

  /// Whether it can compare true/false values (only equal and not equal).
  bool get isForBooleans => this == equal || this == notEqual;
}

/// One condition of a compare node: [variable] [comparison] [value].
class FmvCondition {
  const FmvCondition({
    required this.variable,
    required this.comparison,
    required this.value,
  });

  final String variable;
  final FmvComparison comparison;

  /// An expression.
  final String value;

  /// The condition as one expression.
  String get asExpression => '($variable) ${comparison.symbol} ($value)';

  Map<String, Object?> toJson() => {
        'variable': variable,
        'comparison': comparison.name,
        'value': value,
      };

  static FmvCondition? fromJson(Map<String, Object?> json) {
    final variable = json['variable'];
    final comparison = FmvComparison.parse(json['comparison']);
    if (variable is! String || comparison == null) return null;
    final value = json['value'];
    return FmvCondition(
      variable: variable,
      comparison: comparison,
      value: value is String ? value : '$value',
    );
  }
}

/// The values of the story's variables during playback, and what logic
/// nodes do to them.
class FmvVariableState {
  /// Starts every variable of [definitions] at its initial value.
  /// [random] gives `random` and `either` their numbers (a new one if
  /// `null`; tests pass a seeded one).
  FmvVariableState(this.definitions, {math.Random? random})
      : random = random ?? math.Random(),
        values = {
          for (final MapEntry(:key, :value) in definitions.entries)
            key: value.initial,
        };

  /// For `random` and `either`.
  final math.Random random;

  final Map<String, FmvVariable> definitions;

  /// Current values by name.
  final Map<String, Object> values;

  /// The ids of the nodes the story went through (videos and logic nodes),
  /// for `visited("…")`.
  final Set<String> visited = {};

  /// How many times the story went through each node, by id, for
  /// `visits("…")`. (Saves from before it have only [visited].)
  final Map<String, int> visits = {};

  /// The story goes through node [id].
  void visit(String id) {
    visited.add(id);
    visits[id] = (visits[id] ?? 0) + 1;
  }

  /// A separate state with the same values (to try what logic nodes would
  /// do without changing this one). Lists are never changed in place, so
  /// sharing them is safe.
  FmvVariableState copy() => FmvVariableState(definitions, random: random)
    ..values.addAll(values)
    ..visited.addAll(visited)
    ..visits.addAll(visits);

  /// Sets the values saved earlier ([values] of another state), keeping
  /// only variables that still exist with a value of the right type.
  void restore(Map<String, Object?> saved) {
    for (final MapEntry(:key, :value) in saved.entries) {
      final definition = definitions[key];
      if (definition == null || value == null) continue;
      final fits = switch (definition.type) {
        FmvVariableType.boolean => value is bool,
        FmvVariableType.string => value is String,
        FmvVariableType.list => value is List,
        _ => value is num,
      };
      if (fits) values[key] = definition.store(value);
    }
  }

  Map<String, FmvValueType> get _types => {
        for (final MapEntry(:key, :value) in definitions.entries)
          key: value.type.valueType,
      };

  Object _evaluate(String source) {
    final expression = FmvExpression.parse(source, _types);
    final error = expression.error;
    if (error != null) {
      throw FmvEvaluationError('Invalid expression "$source": $error');
    }
    return expression.evaluate(
      values,
      visited: visited,
      history: FmvHistory(visits: visits, random: random),
    );
  }

  /// A text value: a text expression (`"Ada"`, `either("a", "b")`) when
  /// [value] is one, otherwise the text as written, `$name` showing
  /// variables.
  String _text(String value) => fmvTextExpression(value, _types)
      ? _evaluate(value) as String
      : fmvInterpolate(value, values);

  /// Whether answer condition [condition] holds: no condition always does;
  /// one that can't be evaluated doesn't.
  bool allows(String? condition) =>
      condition == null ||
      condition.trim().isEmpty ||
      test(expression: condition);

  /// Applies [operation] with [value] (an expression) to [variable].
  ///
  /// A division by zero, an invalid expression or an unknown variable leave
  /// the variable unchanged; the error is returned (`null` if it worked).
  FmvEvaluationError? change(
    String variable,
    FmvChangeOperation operation,
    String? value,
  ) {
    final definition = definitions[variable];
    if (definition == null) {
      return FmvEvaluationError('Unknown variable $variable');
    }
    try {
      // Text is only ever set.
      if (definition.type == FmvVariableType.string) {
        if (operation != FmvChangeOperation.set) {
          return FmvEvaluationError('Text variable $variable can only be set');
        }
        values[variable] = _text(value ?? '');
        return null;
      }
      if (definition.type == FmvVariableType.list) {
        final items = values[variable] as List<String>;
        final item = operation.takesValue ? _text(value ?? '').trim() : '';
        values[variable] = definition.store(switch (operation) {
          FmvChangeOperation.addItem =>
            items.contains(item) || item.isEmpty ? items : [...items, item],
          FmvChangeOperation.removeItem => [
              for (final i in items)
                if (i != item) i,
            ],
          FmvChangeOperation.clear => const <String>[],
          _ => throw FmvEvaluationError(
              'List $variable can only have items added or removed'),
        });
        return null;
      }
      final current = values[variable]!;
      final operand = operation.takesValue ? _evaluate(value ?? '') : current;
      Object next;
      if (definition.type == FmvVariableType.boolean) {
        final a = current as bool;
        final b = operand as bool;
        next = switch (operation) {
          FmvChangeOperation.toggle => !a,
          FmvChangeOperation.and => a && b,
          FmvChangeOperation.or => a || b,
          FmvChangeOperation.xor => a != b,
          _ => b,
        };
      } else {
        final a = current as num;
        final b = operand as num;
        next = switch (operation) {
          FmvChangeOperation.add => a + b,
          FmvChangeOperation.subtract => a - b,
          FmvChangeOperation.multiply => a * b,
          FmvChangeOperation.divide =>
            b == 0 ? throw const FmvEvaluationError('Division by zero') : a / b,
          FmvChangeOperation.power => a == 0 && b < 0
              ? throw const FmvEvaluationError('Division by zero')
              : math.pow(a, b),
          FmvChangeOperation.absolute => a.abs(),
          _ => b,
        };
      }
      values[variable] = definition.store(next);
      return null;
    } on FmvEvaluationError catch (e) {
      return e;
    } on TypeError {
      return FmvEvaluationError('Wrong type for $variable');
    }
  }

  /// Whether [conditions] hold (all of them, or any with [matchAny]); an
  /// [expression], if given, is used instead. Anything that can't be
  /// evaluated counts as false.
  bool test({
    List<FmvCondition> conditions = const [],
    bool matchAny = false,
    String? expression,
  }) {
    bool holds(String source) {
      try {
        return _evaluate(source) == true;
      } on FmvEvaluationError {
        return false;
      }
    }

    // Text variables are compared as text (== and != only).
    bool conditionHolds(FmvCondition c) {
      if (definitions[c.variable]?.type != FmvVariableType.string) {
        return holds(c.asExpression);
      }
      final same = values[c.variable] == fmvInterpolate(c.value, values);
      return switch (c.comparison) {
        FmvComparison.equal => same,
        FmvComparison.notEqual => !same,
        _ => false,
      };
    }

    if (expression != null && expression.trim().isNotEmpty) {
      return holds(expression);
    }
    if (conditions.isEmpty) return false;
    return matchAny
        ? conditions.any(conditionHolds)
        : conditions.every(conditionHolds);
  }
}

/// Whether [value] is a text expression for a variable of [types] (a
/// quoted text, or a function giving one, like `either("a", "b")`), rather
/// than plain text to show as written.
bool fmvTextExpression(String value, Map<String, FmvValueType> types) {
  final trimmed = value.trimLeft();
  if (trimmed.isEmpty) return false;
  final expression = FmvExpression.parse(value, types);
  final first = expression.tokens.firstOrNull?.kind;
  return expression.isValid &&
      expression.type == FmvValueType.text &&
      (first == FmvTokenKind.text || first == FmvTokenKind.function);
}

/// How a variable's value shows in text: whole numbers without decimals,
/// others without trailing zeros, true/false as such, lists as their items
/// with commas.
String fmvValueText(Object? value) => switch (value) {
      final List<Object?> items => items.join(', '),
      final double d when d == d.roundToDouble() && d.isFinite =>
        d.toInt().toString(),
      final double d => d.toString(),
      null => '',
      final other => '$other',
    };

/// [text] with each `$name` replaced by that variable's value in [values]
/// (the longest name that fits, so `$coins-left` can be a variable or
/// `$coins` followed by "-left"); `$$` writes a `$`. Unknown names are left
/// as they are.
String fmvInterpolate(String text, Map<String, Object> values) {
  if (!text.contains(r'$')) return text;
  final out = StringBuffer();
  var i = 0;
  while (i < text.length) {
    final c = text[i];
    if (c != r'$') {
      out.write(c);
      i++;
      continue;
    }
    if (i + 1 < text.length && text[i + 1] == r'$') {
      out.write(r'$');
      i += 2;
      continue;
    }
    // The longest known name after the $.
    String? found;
    for (final name in values.keys) {
      if ((found == null || name.length > found.length) &&
          text.startsWith(name, i + 1)) {
        found = name;
      }
    }
    if (found == null) {
      out.write(c);
      i++;
    } else {
      out.write(fmvValueText(values[found]));
      i += 1 + found.length;
    }
  }
  return out.toString();
}
