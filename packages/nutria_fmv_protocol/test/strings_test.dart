// Text variables: set, compared as text, and shown in texts with $name.
import 'package:nutria_fmv_protocol/nutria_fmv_protocol.dart';
import 'package:test/test.dart';

void main() {
  final state = FmvVariableState({
    'name': const FmvVariable(type: FmvVariableType.string, initial: 'Ann'),
    'coins': const FmvVariable(type: FmvVariableType.integer, initial: 3),
    'coins-left': const FmvVariable(type: FmvVariableType.integer, initial: 1),
    'speed': const FmvVariable(type: FmvVariableType.decimal, initial: 2.0),
  });

  test(r'$name shows the value; the longest name wins; $$ is a $', () {
    expect(
      fmvInterpolate(
          r'Hi $name, $coins coins ($coins-left left)', state.values),
      'Hi Ann, 3 coins (1 left)',
    );
    expect(fmvInterpolate(r'$speed km/h', state.values), '2 km/h');
    expect(fmvInterpolate(r'costs $$5, $unknown', state.values),
        r'costs $5, $unknown');
  });

  test('text is set (to a text that may show others) and compared as text', () {
    final s = state.copy();
    expect(s.change('name', FmvChangeOperation.set, r'Bob of $coins'), isNull);
    expect(s.values['name'], 'Bob of 3');
    expect(s.change('name', FmvChangeOperation.add, 'x'), isNotNull);
    const isBob = FmvCondition(
      variable: 'name',
      comparison: FmvComparison.equal,
      value: r'Bob of $coins',
    );
    expect(s.test(conditions: [isBob]), isTrue);
    expect(
      s.test(
        conditions: [
          const FmvCondition(
            variable: 'name',
            comparison: FmvComparison.notEqual,
            value: 'Ann',
          ),
        ],
      ),
      isTrue,
    );
  });

  test('text variables round-trip and restore', () {
    const variable = FmvVariable(type: FmvVariableType.string, initial: 'x');
    final read = FmvVariable.fromJson(variable.toJson())!;
    expect(read.type, FmvVariableType.string);
    expect(read.initial, 'x');
    final s = state.copy()..restore({'name': 'Zoe', 'coins': 'nope'});
    expect(s.values['name'], 'Zoe');
    expect(s.values['coins'], 3, reason: 'wrong type ignored');
  });
}
