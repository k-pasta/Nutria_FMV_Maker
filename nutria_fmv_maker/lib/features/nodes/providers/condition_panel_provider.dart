// Which answer's condition field should take focus (editor-only).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nutria_fmv_maker/features/project/providers/document_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'condition_panel_provider.g.dart';

/// The answer whose condition field should take focus, as `(node id,
/// choice id)`, or `null`: set when an answer is made conditional; the
/// field takes focus and clears it.
@Riverpod(keepAlive: true)
class OpenConditionNotifier extends _$OpenConditionNotifier {
  @override
  (String, String)? build() {
    // A new or opened project closes it.
    ref.watch(documentProvider.select((s) => s.generation));
    return null;
  }

  /// Asks the condition field of answer [choiceId] of node [nodeId] to
  /// take focus.
  void open(String nodeId, String choiceId) => state = (nodeId, choiceId);

  void close() => state = null;
}
