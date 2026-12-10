// What a compare node tests: rows of variable · sign · value (Simple) or one
// expression written freely (Script).
import 'package:freezed_annotation/freezed_annotation.dart';

part 'compare.freezed.dart';
part 'compare.g.dart';

/// How a compare node's test is written. Each mode keeps its own content;
/// the node's mode decides which one is tested.
enum CompareMode {
  /// Rows of variable · sign · value, all or any of them.
  simple,

  /// One expression.
  script,
}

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

/// One row of a Simple compare node: the variable ([variableId], `null`
/// until one is picked), the [sign] and one [value] (a number, true or
/// false, a variable, a text in quotes or, for text and list variables, a
/// single word).
@freezed
abstract class CompareRow with _$CompareRow {
  const factory CompareRow({
    String? variableId,
    @Default(ConditionSign.equal) ConditionSign sign,
    @Default('') String value,
  }) = _CompareRow;

  factory CompareRow.fromJson(Map<String, dynamic> json) =>
      _$CompareRowFromJson(json);
}
