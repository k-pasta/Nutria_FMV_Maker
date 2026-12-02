// The base of the editors (graph, screens, media, variables): named,
// undoable commands over the document notifier.
import 'package:flutter/foundation.dart';
import 'package:nutria_fmv_maker/core/document/project_document.dart';
import 'package:nutria_fmv_maker/core/graph/graph_ops.dart';
import 'package:nutria_fmv_maker/features/project/providers/document_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

/// Gives an editor the document and fresh ids. Each public method of an
/// editor is one user command and one undo step, labelled for the Edit
/// menu.
abstract class DocumentEditor {
  DocumentEditor(this.ref);

  @protected
  final Ref ref;

  @protected
  DocumentNotifier get document => ref.read(documentProvider.notifier);

  /// The document as it is now.
  @protected
  ProjectDocument get current => ref.read(documentProvider).document;

  @protected
  IdGenerator get newId => ref.read(idGeneratorProvider);
}
