// Project variables: named values the story will read and change.
import 'package:freezed_annotation/freezed_annotation.dart';

part 'variable.freezed.dart';
part 'variable.g.dart';

/// The kinds of value a variable holds. One number type: rounding is
/// something an expression asks for (`round(x)`).
enum VariableType { boolean, number, string, list }

/// The starting text of a variable that becomes text with none to restore.
const kDefaultVariableText = 'Value';

/// What a variable held as each kind of value before its type changed, so
/// changing back restores it. Editor-only, never saved.
typedef VariableMemory = ({
  bool? boolean,
  String? text,
  double? number,
  List<String>? list,
});

const VariableMemory kNoVariableMemory = (
  boolean: null,
  text: null,
  number: null,
  list: null,
);

/// A named value with its starting value. Saved in the project and
/// exported to the Player.
@Freezed(unionKey: 'type')
sealed class Variable with _$Variable {
  const Variable._();

  @FreezedUnionValue('boolean')
  const factory Variable.boolean({
    required String id,
    required String name,
    @Default(false) bool initial,
  }) = BoolVariable;

  /// A number, whole or not.
  @FreezedUnionValue('number')
  const factory Variable.number({
    required String id,
    required String name,
    @Default(0.0) double initial,

    /// Lowest and highest allowed value; `null` means no limit.
    double? min,
    double? max,
  }) = NumberVariable;

  /// Text: set (to a text that may show other variables with `$name`, or a
  /// text expression) and compared with = and ≠.
  @FreezedUnionValue('string')
  const factory Variable.string({
    required String id,
    required String name,
    @Default('') String initial,
  }) = TextVariable;

  /// A list of words (an inventory): items are added and removed, and
  /// conditions ask whether it `contains` one or `count` it.
  @FreezedUnionValue('list')
  const factory Variable.list({
    required String id,
    required String name,
    @Default(<String>[]) List<String> initial,
  }) = ListVariable;

  factory Variable.fromJson(Map<String, dynamic> json) =>
      _$VariableFromJson(json);

  /// A complete name: a letter first, then letters, digits, `-` or `_`.
  /// Letters of any script count, so names can be in the author's language.
  static final namePattern = RegExp(r'^\p{L}[\p{L}\p{N}_-]*$', unicode: true);

  /// What a name may look like while it's being typed (it may be empty).
  static final typingPattern = RegExp(
    r'^(\p{L}[\p{L}\p{N}_-]*)?$',
    unicode: true,
  );

  static bool isValidName(String name) => namePattern.hasMatch(name);

  /// The limits of a number variable, `(null, null)` for other kinds.
  (double?, double?) get limits => switch (this) {
    NumberVariable(:final min, :final max) => (min, max),
    _ => (null, null),
  };

  /// Whether the limits are usable: not a minimum above the maximum.
  bool get hasValidRange {
    final (min, max) = limits;
    return min == null || max == null || min <= max;
  }

  /// This variable with its starting value moved inside its limits (unless
  /// they are contradictory, which the editor shows as an error instead).
  Variable clamped() {
    if (!hasValidRange) return this;
    return switch (this) {
      final NumberVariable v => v.copyWith(
        initial: _clamp(v.initial, v.min, v.max),
      ),
      final other => other,
    };
  }

  static double _clamp(double value, double? min, double? max) {
    if (min != null && value < min) return min;
    if (max != null && value > max) return max;
    return value;
  }

  /// [text] as a number: a comma works as the decimal point too ("2,5");
  /// `null` if it isn't one.
  static double? parseNumber(String text) {
    final value = double.tryParse(text.trim().replaceAll(',', '.'));
    return value != null && value.isFinite ? value : null;
  }

  /// [value] as people write it: 3, not 3.0.
  static String formatNumber(double value) =>
      value == value.roundToDouble() && value.abs() < 1e15
      ? '${value.toInt()}'
      : '$value';

  /// The minimum ([isMin]) or maximum as typed in its field; empty if none.
  String limitText({required bool isMin}) {
    final (min, max) = limits;
    final limit = isMin ? min : max;
    return limit == null ? '' : formatNumber(limit);
  }

  /// This variable with the minimum ([isMin]) or maximum read from [text]
  /// (empty removes it), and its starting value clamped; `null` if [text]
  /// isn't a number or this isn't a number variable.
  Variable? withLimitText({required bool isMin, required String text}) {
    final v = this;
    if (v is! NumberVariable) return null;
    final trimmed = text.trim();
    final value = trimmed.isEmpty ? null : parseNumber(trimmed);
    if (trimmed.isNotEmpty && value == null) return null;
    return (isMin ? v.copyWith(min: value) : v.copyWith(max: value)).clamped();
  }

  VariableType get type => switch (this) {
    BoolVariable() => VariableType.boolean,
    NumberVariable() => VariableType.number,
    TextVariable() => VariableType.string,
    ListVariable() => VariableType.list,
  };

  /// This variable as [type]. Text that is a number becomes that number;
  /// a list and a text turn into each other (items separated by commas).
  /// Otherwise a kind isn't made from another (true would become 1, then
  /// "1"): it takes what [memory] remembers of the variable, or false, 0,
  /// [kDefaultVariableText] or no items. The limits are dropped.
  Variable withType(
    VariableType type, {
    VariableMemory memory = kNoVariableMemory,
  }) {
    if (type == this.type) return this;
    return switch (type) {
      VariableType.boolean => Variable.boolean(
        id: id,
        name: name,
        initial: memory.boolean ?? false,
      ),
      VariableType.number => Variable.number(
        id: id,
        name: name,
        initial:
            switch (this) {
              TextVariable(:final initial) => parseNumber(initial),
              _ => null,
            } ??
            memory.number ??
            0,
      ),
      VariableType.string => Variable.string(
        id: id,
        name: name,
        initial: switch (this) {
          ListVariable(:final initial) when initial.isNotEmpty => initial.join(
            ', ',
          ),
          _ => memory.text ?? kDefaultVariableText,
        },
      ),
      VariableType.list => Variable.list(
        id: id,
        name: name,
        initial: memory.list ?? const [],
      ),
    };
  }

  /// [memory] with this variable's starting value remembered as its kind.
  VariableMemory remembered(VariableMemory memory) => (
    boolean: switch (this) {
      BoolVariable(:final initial) => initial,
      _ => memory.boolean,
    },
    text: switch (this) {
      TextVariable(:final initial) => initial,
      _ => memory.text,
    },
    number: switch (this) {
      NumberVariable(:final initial) => initial,
      _ => memory.number,
    },
    list: switch (this) {
      ListVariable(:final initial) => initial,
      _ => memory.list,
    },
  );

  /// This variable with the starting value one step up ([direction] 1) or
  /// down (-1), within its limits: numbers by 1, true/false flips.
  Variable stepped(int direction) => switch (this) {
    final BoolVariable v => v.copyWith(initial: !v.initial),
    final NumberVariable v => v.copyWith(initial: v.initial + direction),
    final other => other,
  }.clamped();

  /// The starting value as typed in a field (a list's items separated by
  /// commas).
  String get initialText => switch (this) {
    BoolVariable(:final initial) => '$initial',
    TextVariable(:final initial) => initial,
    NumberVariable(:final initial) => formatNumber(initial),
    ListVariable(:final initial) => initial.join(', '),
  };

  /// The items typed in [text], separated by commas (empty ones dropped).
  static List<String> parseItems(String text) => [
    for (final item in text.split(','))
      if (item.trim().isNotEmpty) item.trim(),
  ];

  /// This variable with the starting value read from [text] (and kept
  /// within its limits), or `null` if [text] isn't a value of its type.
  Variable? withInitialText(String text) => switch (this) {
    // Text is kept as typed (spaces too).
    final TextVariable v => v.copyWith(initial: text),
    final ListVariable v => v.copyWith(initial: parseItems(text)),
    final BoolVariable v => switch (text.trim().toLowerCase()) {
      'true' => v.copyWith(initial: true),
      'false' => v.copyWith(initial: false),
      _ => null,
    },
    final NumberVariable v => switch (parseNumber(text)) {
      final value? => v.copyWith(initial: value).clamped(),
      null => null,
    },
  };
}
