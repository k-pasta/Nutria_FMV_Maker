// File > Import a Twine Story: the passages come in as selected nodes,
// with a notice.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nutria_fmv_maker/core/document/node.dart';
import 'package:nutria_fmv_maker/features/project/providers/document_provider.dart';
import 'package:nutria_fmv_maker/features/project/providers/document_selectors.dart';
import 'package:nutria_fmv_maker/features/selection/providers/selection_provider.dart';
import 'package:nutria_fmv_maker/features/shell/providers/notifications_provider.dart';
import 'package:nutria_fmv_maker/services/project_file_service.dart';

import '../app_tester.dart';
import '../harness.dart';

void main() {
  testWidgets('a Twine story is imported from the File menu, as one undo '
      'step', (tester) async {
    final files = MemoryProjectFiles()
      ..nextFile = 'tower.html'
      ..texts['tower.html'] = File(
        'test/core/twine/harlowe.html',
      ).readAsStringSync();
    final c = await pumpApp(
      tester,
      overrides: [projectFileServiceProvider.overrideWithValue(files)],
    );
    final before = c.read(projectDocumentProvider);

    await tester.tap(find.text('File'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Import a Twine Story… (Beta)'));
    await tester.pumpAndSettle();

    final doc = c.read(projectDocumentProvider);
    final names = {
      for (final n in doc.nodes.values)
        if (n is BranchedVideoNode || n is SimpleVideoNode) n.name,
    };
    expect(names, containsAll(['Gate', 'Top', 'Rest', 'Leave']));
    expect(c.read(selectionProvider).selected, isNotEmpty);
    expect(
      c.read(notificationHistoryProvider).last.message,
      contains('4 passages'),
    );
    c.read(documentProvider.notifier).undo();
    expect(identical(c.read(projectDocumentProvider), before), isTrue);
    await tester.pump(const Duration(seconds: 5)); // the notice fades
  });

  testWidgets('a file that is no story says so', (tester) async {
    final files = MemoryProjectFiles()
      ..nextFile = 'notes.txt'
      ..texts['notes.txt'] = 'Just some notes.';
    final c = await pumpApp(
      tester,
      overrides: [projectFileServiceProvider.overrideWithValue(files)],
    );
    await tester.tap(find.text('File'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Import a Twine Story… (Beta)'));
    await tester.pumpAndSettle();
    expect(
      c.read(notificationHistoryProvider).last.message,
      contains('isn’t a Twine story'),
    );
    await tester.pump(const Duration(seconds: 5));
  });
}
