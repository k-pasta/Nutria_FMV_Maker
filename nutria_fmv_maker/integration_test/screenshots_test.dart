// The screenshots of the README and the website, taken from the real app
// (real fonts) with a made-up story. Run on the desktop:
//   flutter test integration_test/screenshots_test.dart -d windows
// The pictures go to ../docs/screenshots/ (the repository's docs folder).
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutria_fmv_maker/app/app.dart';
import 'package:nutria_fmv_maker/core/document/edge.dart';
import 'package:nutria_fmv_maker/core/document/media.dart';
import 'package:nutria_fmv_maker/core/document/node.dart';
import 'package:nutria_fmv_maker/core/document/position.dart';
import 'package:nutria_fmv_maker/core/document/project_document.dart';
import 'package:nutria_fmv_maker/core/document/screen.dart';
import 'package:nutria_fmv_maker/core/document/variable.dart';
import 'package:nutria_fmv_maker/core/document/video_settings.dart';
import 'package:nutria_fmv_maker/core/graph/ports.dart';
import 'package:nutria_fmv_maker/core/import/twine/twine_story.dart';
import 'package:nutria_fmv_maker/features/canvas/providers/canvas_view_provider.dart';
import 'package:nutria_fmv_maker/features/preferences/providers/preferences_provider.dart';
import 'package:nutria_fmv_maker/features/project/providers/document_provider.dart';
import 'package:nutria_fmv_maker/features/project/providers/graph_editor.dart';
import 'package:nutria_fmv_maker/features/screens/providers/screens_provider.dart';
import 'package:nutria_fmv_maker/features/selection/providers/selection_provider.dart';
import 'package:nutria_fmv_maker/features/shell/providers/panel_layout_provider.dart';
import 'package:nutria_fmv_maker/features/video_preview/providers/video_preview_provider.dart';
import 'package:nutria_fmv_maker/services/media_files_service.dart';
import 'package:nutria_fmv_maker/services/media_info_service.dart';
import 'package:nutria_fmv_maker/services/project_file_service.dart';
import 'package:nutria_fmv_maker/services/thumbnail_service.dart';
import 'package:nutria_fmv_maker/services/window_service.dart';
import 'package:nutria_fmv_protocol/nutria_fmv_protocol.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../test/features/harness.dart';

/// The window, in logical pixels, and how many pixels a picture has per
/// logical pixel.
const _window = Size(1600, 900);
const _pixelRatio = 1.5;

final _out = Directory('../docs/screenshots');

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('story graph', (tester) async {
    final app = await _open(tester, _story());
    app.select('the_butterfly');
    app.frameAll();
    await app.shoot('story-graph');
  });

  testWidgets('story graph, light theme', (tester) async {
    final app = await _open(tester, _story(), theme: ThemeChoice.light);
    app.select('the_rodents');
    app.frameAll();
    await app.shoot('story-graph-light');
  });

  testWidgets('variables and conditions', (tester) async {
    final app = await _open(tester, _story());
    app.container
        .read(panelLayoutProvider.notifier)
        .showSection(LeftPanelSection.variables);
    app.select('the_rodents');
    app.frame(const Rect.fromLTRB(1.97 * _column, -130, 5.8 * _column, 720));
    await app.shoot('conditions');
  });

  testWidgets('answer screen designer', (tester) async {
    final app = await _open(tester, _story());
    app.select('the_butterfly');
    app.container.read(editorViewProvider.notifier).show(EditorView.screens);
    app.container.read(selectedScreenProvider.notifier).select('choice');
    await app.shoot('answer-designer');
  });

  testWidgets('main menu designer', (tester) async {
    final app = await _open(tester, _story());
    app.select('waking_up');
    app.container.read(editorViewProvider.notifier).show(EditorView.screens);
    await app.shoot('menu-designer');
  });

  testWidgets('Twine import', (tester) async {
    final app = await _open(tester, ProjectDocument.empty());
    app.container
        .read(graphEditorProvider)
        .importTwine(
          readTwineStory(_twee)!,
          text: (
            notImported: 'Not imported',
            missingPassage: (passage) => 'No passage named "$passage"',
          ),
        );
    await app.settle();
    app.frameAll();
    await app.shoot('twine-import');
  });
}

/// The app on screen, and what the screenshots do with it.
class _App {
  _App(this.tester, this.container, this.boundary);

  final WidgetTester tester;
  final ProviderContainer container;
  final GlobalKey boundary;

  void select(String id) =>
      container.read(selectionProvider.notifier).selectOnly(id);

  void frame(Rect rect) => container.read(canvasViewProvider).frame(rect);

  /// Frames every node.
  void frameAll() {
    Rect? all;
    for (final node in container.read(documentProvider).document.nodes.values) {
      final at = Offset(node.position.x, node.position.y);
      final rect = Rect.fromLTWH(at.dx, at.dy, node.width, 300);
      all = all?.expandToInclude(rect) ?? rect;
    }
    frame(all!);
  }

  /// Lets thumbnails load and animations finish.
  Future<void> settle() async {
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 33));
    }
  }

  /// Writes the window as `<name>.png`.
  Future<void> shoot(String name) async {
    await settle();
    final render =
        boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await render.toImage(pixelRatio: _pixelRatio);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    _out.createSync(recursive: true);
    File('${_out.path}/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
  }
}

Future<_App> _open(
  WidgetTester tester,
  ProjectDocument document, {
  ThemeChoice theme = ThemeChoice.dark,
}) async {
  tester.view.physicalSize = _window;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final files = MemoryProjectFiles()..files['story.nfmv'] = document;
  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      projectFileServiceProvider.overrideWithValue(files),
      previewPlayerProvider.overrideWithValue(FakePlayer()),
      playbackPlayerFactoryProvider.overrideWithValue(() => null),
      gamepadInputProvider.overrideWithValue(Stream.empty),
      thumbnailServiceProvider.overrideWithValue(_Scenes()),
      mediaInfoServiceProvider.overrideWithValue(const _Info()),
      mediaFilesProvider.overrideWithValue(FakeMediaFiles()),
      windowControlsProvider.overrideWithValue(
        FakeWindowControls(hasCustomFrame: true),
      ),
    ],
  );
  addTearDown(container.dispose);
  final boundary = GlobalKey();
  await tester.pumpWidget(
    RepaintBoundary(
      key: boundary,
      child: UncontrolledProviderScope(
        container: container,
        child: const NutriaApp(),
      ),
    ),
  );
  container.read(preferencesProvider.notifier).setTheme(theme);
  await container.read(documentProvider.notifier).openPath('story.nfmv');
  // The preview has no video to show here: closed, for more of the graph.
  container
      .read(panelLayoutProvider.notifier)
      .toggle(PanelSide.right, _window.width);
  final app = _App(tester, container, boundary);
  await app.settle();
  return app;
}

// ------------------------------------------------------------- the story

const _folder = r'C:\Films\Big Buck Bunny';

/// The stills of the clips (see tool/make_screenshot_media.dart).
final _stills = Directory('../samples/media/bbb');

/// Columns and rows of the story's grid.
const _column = 330.0;

/// "A Bunny's Morning": a butterfly, an apple, three rodents. Clips from
/// Big Buck Bunny (Blender Foundation, CC BY 3.0).
ProjectDocument _story() {
  final media = <MediaAsset>[];
  String video(String name) {
    media.add(MediaAsset(id: name, path: '$_folder\\$name.mp4'));
    return name;
  }

  Node simple(String id, String name, int column, double y, {int swatch = 0}) =>
      SimpleVideoNode(
        id: id,
        position: Position(column * _column, y),
        name: name,
        swatch: swatch,
        videoId: video(id),
      );

  final nodes = <Node>[
    const OriginNode(id: kOriginNodeId, position: Position(0, 0)),
    simple('waking_up', 'Waking up', 1, 0),
    const CommentNode(
      id: 'note',
      position: Position(_column, -80),
      attachedTo: 'waking_up',
      text: '**Act one.** Morning in the meadow.',
    ),
    BranchedVideoNode(
      id: 'the_butterfly',
      position: const Position(2 * _column, 0),
      name: 'The butterfly',
      videoId: video('the_butterfly'),
      question: r'What now, $hero?',
      overrides: const VideoSettingsOverride(showQuestion: true),
      choices: const [
        Choice(id: 'b1', text: 'Pick an apple'),
        Choice(id: 'b2', text: 'Follow the butterfly'),
        Choice(id: 'b3', text: 'Back to bed'),
      ],
    ),
    const ChangeVariableNode(
      id: 'apple',
      position: Position(3 * _column, -110),
      variableId: 'apples',
      operation: FmvChangeOperation.add,
      value: '1',
    ),
    simple('back_to_bed', 'Back to bed', 3, 470, swatch: 3),
    BranchedVideoNode(
      id: 'the_rodents',
      position: const Position(4 * _column, 130),
      name: 'The rodents',
      videoId: video('the_rodents'),
      swatch: 2,
      choices: const [
        Choice(id: 'r1', text: 'Set a trap', condition: 'apples ≥ 1'),
        Choice(id: 'r2', text: 'Walk away'),
      ],
    ),
    simple('the_trap', 'The trap', 5, 218, swatch: 2),
    simple('a_quiet_day', 'A quiet day', 5, 470, swatch: 3),
  ];
  video('dawn');

  Edge edge(String from, String port, String to) => Edge(
    from: PortRef(nodeId: from, port: port),
    to: PortRef(nodeId: to, port: PortRef.inputPortKey),
  );

  final document = ProjectDocument.empty();
  return document.copyWith(
    info: const ProjectInfo(
      title: "A Bunny's Morning",
      description: 'A butterfly, an apple and three rodents.',
    ),
    screens: [
      for (final screen in document.screens)
        screen.kind == ScreenKind.menu
            ? screen.copyWith(backgroundId: 'dawn')
            : screen,
    ],
    variables: const [
      Variable.number(id: 'apples', name: 'apples'),
      Variable.string(id: 'hero', name: 'hero', initial: 'Bunny'),
    ],
    media: [...media, ...document.media],
    nodes: {for (final node in nodes) node.id: node},
    edges: [
      edge(kOriginNodeId, kNextPortKey, 'waking_up'),
      edge('waking_up', kNextPortKey, 'the_butterfly'),
      edge('the_butterfly', 'b1', 'apple'),
      edge('the_butterfly', 'b2', 'the_rodents'),
      edge('the_butterfly', 'b3', 'back_to_bed'),
      edge('apple', kNextPortKey, 'the_rodents'),
      edge('the_rodents', 'r1', 'the_trap'),
      edge('the_rodents', 'r2', 'a_quiet_day'),
    ],
  );
}

/// The same story as Twine would write it (SugarCube, Twee 3).
const _twee = r"""
:: StoryTitle
A Bunny's Morning

:: StoryData
{"ifid": "5F2C6F86-1B9A-4C56-9D0F-6A9E1D2B7C11", "format": "SugarCube", "start": "Waking up"}

:: StoryInit
<<set $apples to 0>>

:: Waking up
Morning in the meadow. A yawn, a stretch.
[[Go outside|The butterfly]]

:: The butterfly
A butterfly lands on a flower.
[[Pick an apple|The rodents][$apples += 1]]
[[Follow the butterfly|The rodents]]
[[Back to bed]]

:: Back to bed
Some days are for sleeping.

:: The rodents
Three rodents throw nuts at the butterfly.
<<if $apples gte 1>>[[Set a trap|The trap]]<</if>>
[[Walk away|A quiet day]]

:: The trap
The apple as bait, sharp sticks around it.

:: A quiet day
The bunny lies in the sun.
""";

// ------------------------------------------------------------- the media

/// A still of each clip, cut from the film by tool/make_screenshot_media.dart.
class _Scenes implements ThumbnailService {
  @override
  Future<Uint8List?> thumbnailFor(String path) async {
    final name = path.split(r'\').last.split('.').first;
    final still = File('${_stills.path}/$name.jpg');
    if (!still.existsSync()) {
      throw StateError(
        'No still for $name: run dart run tool/make_screenshot_media.dart',
      );
    }
    return still.readAsBytes();
  }
}

class _Info implements MediaInfoService {
  const _Info();

  @override
  Future<VideoInfo?> read(String path) async => VideoInfo(
    path: path,
    duration: const Duration(seconds: 6),
    width: 1920,
    height: 1080,
    frameRate: 24,
  );
}
