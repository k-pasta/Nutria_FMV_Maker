// Named, undoable editing commands for the story's variables.
import 'package:nutria_fmv_maker/core/document/variable.dart';
import 'package:nutria_fmv_maker/core/graph/variable_ops.dart';
import 'package:nutria_fmv_maker/features/project/providers/document_editor.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'variable_editor.g.dart';

/// The Variables section's commands.
class VariableEditor extends DocumentEditor {
  VariableEditor(super.ref);

  /// Adds a whole-number variable named [baseName] plus a free number, and
  /// returns its id.
  String add(String baseName) {
    final id = newId();
    document.apply(
      'Add variable',
      (d) => d.addVariable(
        Variable.integer(id: id, name: d.freeVariableName(baseName)),
      ),
    );
    return id;
  }

  void remove(String id) =>
      document.apply('Delete variable', (d) => d.removeVariable(id));

  /// Pass the same [mergeKey] for every keystroke of one editing session.
  void rename(String id, String name, {Object? mergeKey}) => document.apply(
    'Rename variable',
    (d) => d.renameVariable(id, name),
    mergeKey: mergeKey,
  );

  /// What each variable held as other types this session (see
  /// [VariableMemory]).
  final _memory = <String, VariableMemory>{};

  /// Changes the type, converting the starting value or restoring what it
  /// was the last time it had that type.
  void setType(String id, VariableType type) =>
      document.apply('Change variable type', (d) {
        final variable = d.variables.where((v) => v.id == id).firstOrNull;
        if (variable == null) return d;
        final memory = variable.remembered(_memory[id] ?? kNoVariableMemory);
        _memory[id] = memory;
        return d.setVariableType(id, type, memory: memory);
      });

  /// Sets the starting value from typed [text]. Text that isn't a value of
  /// the variable's type (e.g. half-typed "-") changes nothing.
  void setInitialText(String id, String text, {Object? mergeKey}) =>
      document.apply(
        'Edit variable',
        (d) => d.updateVariable(id, (v) => v.withInitialText(text) ?? v),
        mergeKey: mergeKey,
      );

  /// Sets the minimum ([isMin]) or maximum of a number variable from typed
  /// [text]; empty removes the limit.
  void setLimit(
    String id, {
    required bool isMin,
    required String text,
    Object? mergeKey,
  }) => document.apply(
    'Edit variable',
    (d) => d.setVariableLimit(id, isMin: isMin, text: text),
    mergeKey: mergeKey,
  );

  /// Steps the starting value with the field's arrows (see
  /// [Variable.stepped]).
  void step(String id, int direction) => document.apply(
    'Edit variable',
    (d) => d.updateVariable(id, (v) => v.stepped(direction)),
  );

  /// Sets a true/false variable's starting value.
  void setBool(String id, bool value) => document.apply(
    'Edit variable',
    (d) => d.updateVariable(
      id,
      (v) => v is BoolVariable ? v.copyWith(initial: value) : v,
    ),
  );

  /// Flips a true/false variable's starting value.
  void toggle(String id) => document.apply(
    'Edit variable',
    (d) => d.updateVariable(
      id,
      (v) => v is BoolVariable ? v.copyWith(initial: !v.initial) : v,
    ),
  );
}

/// The app's [VariableEditor].
@Riverpod(keepAlive: true)
VariableEditor variableEditor(Ref ref) => VariableEditor(ref);
