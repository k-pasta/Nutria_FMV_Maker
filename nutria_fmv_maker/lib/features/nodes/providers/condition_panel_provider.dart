// Which answer's condition is open in its floating editor (editor-only).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nutria_fmv_maker/features/project/providers/document_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'condition_panel_provider.g.dart';

/// The answer whose condition editor is open, as `(node id, choice id)`,
/// or `null`. Its card on the canvas shows the editor while it is.
@Riverpod(keepAlive: true)
class OpenConditionNotifier extends _$OpenConditionNotifier {
  @override
  (String, String)? build() {
    // A new or opened project closes it.
    ref.watch(documentProvider.select((s) => s.generation));
    return null;
  }

  /// Opens the condition editor of answer [choiceId] of node [nodeId].
  void open(String nodeId, String choiceId) => state = (nodeId, choiceId);

  void close() => state = null;
}
