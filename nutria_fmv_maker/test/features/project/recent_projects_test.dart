// File > Open Recent: which projects it lists, and opening one.
import 'package:flutter_test/flutter_test.dart';
import 'package:nutria_fmv_maker/features/project/providers/document_provider.dart';
import 'package:nutria_fmv_maker/features/project/providers/recent_projects_provider.dart';
import 'package:nutria_fmv_maker/features/shell/providers/notifications_provider.dart';
import 'package:nutria_fmv_maker/services/project_file_service.dart';

import '../app_tester.dart';
import '../harness.dart';

void main() {
  late Harness h;
  List<String> recent() => h.container.read(recentProjectsProvider);
  RecentProjects list() => h.container.read(recentProjectsProvider.notifier);

  setUp(() async => h = await Harness.create());

  test('opening and saving under a new name put a project first', () async {
    expect(recent(), ['story.nfmv'], reason: 'the harness opened it');
    h.files.nextSavePath = r'C:\stories\copy.nfmv';
    await h.container.read(documentProvider.notifier).saveAs();
    expect(recent(), [r'C:\stories\copy.nfmv', 'story.nfmv']);
    await h.container.read(documentProvider.notifier).openPath('story.nfmv');
    expect(recent(), ['story.nfmv', r'C:\stories\copy.nfmv']);
  });

  test('a path is listed once, whatever its case and slashes', () {
    list()
      ..add(r'C:\A\one.nfmv')
      ..add('c:/a/ONE.nfmv');
    expect(recent(), ['c:/a/ONE.nfmv', 'story.nfmv']);
  });

  test('the list keeps the last ten, and can be cleared', () {
    for (var i = 0; i < 12; i++) {
      list().add('p$i.nfmv');
    }
    expect(recent(), hasLength(kMaxRecentProjects));
    expect(recent().first, 'p11.nfmv');
    list().clear();
    expect(recent(), isEmpty);
  });

  testWidgets('a recent project that is gone is taken off with a notice', (
    tester,
  ) async {
    final files = MemoryProjectFiles();
    final c = await pumpApp(
      tester,
      overrides: [projectFileServiceProvider.overrideWithValue(files)],
    );
    files.files['here.nfmv'] = c.read(documentProvider).document;
    c.read(recentProjectsProvider.notifier)
      ..add('gone.nfmv')
      ..add('here.nfmv');

    await tester.tap(find.text('File'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open Recent'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('gone.nfmv'));
    await tester.pumpAndSettle();

    expect(c.read(recentProjectsProvider), ['here.nfmv']);
    expect(
      c.read(notificationHistoryProvider).last.message,
      contains('gone.nfmv'),
    );
    await tester.pump(const Duration(seconds: 5)); // the notice fades
  });
}
