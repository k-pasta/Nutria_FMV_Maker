// The screenshots of the README and the website, taken from the real app
// (real fonts) with a made-up story. Run on the desktop:
//   flutter test integration_test/screenshots_test.dart -d windows
// The pictures go to ../docs/screenshots/ (the repository's docs folder).
import 'dart:io';
import 'dart:math' as math;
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
import 'package:nutria_fmv_maker/features/nodes/providers/condition_panel_provider.dart';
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
    app.select('keeper');
    app.frame(const Rect.fromLTRB(120, -40, 2700, 1150));
    await app.shoot('story-graph');
  });

  testWidgets('story graph, light theme', (tester) async {
    final app = await _open(tester, _story(), theme: ThemeChoice.light);
    app.select('stairs');
    app.frame(const Rect.fromLTRB(120, -40, 2700, 1150));
    await app.shoot('story-graph-light');
  });

  testWidgets('variables and conditions', (tester) async {
    final app = await _open(tester, _story());
    app.container
        .read(panelLayoutProvider.notifier)
        .showSection(LeftPanelSection.variables);
    app.select('lit');
    app.container
        .read(canvasViewProvider)
        .centerOn(const Offset(1800, 330), scale: 1);
    await app.settle();
    app.container.read(openConditionProvider.notifier).open('stairs', 's1');
    await app.shoot('conditions');
  });

  testWidgets('answer screen designer', (tester) async {
    final app = await _open(tester, _story());
    app.select('keeper');
    app.container.read(editorViewProvider.notifier).show(EditorView.screens);
    app.container.read(selectedScreenProvider.notifier).select('choice');
    await app.shoot('answer-designer');
  });

  testWidgets('main menu designer', (tester) async {
    final app = await _open(tester, _story());
    app.select('arrival');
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

const _folder = r'C:\Films\The Lighthouse';

/// "The Lighthouse": a keeper, a storm and a lantern to light.
ProjectDocument _story() {
  final media = <MediaAsset>[];
  String video(String name) {
    final id = 'v${media.length + 1}';
    media.add(MediaAsset(id: id, path: '$_folder\\$name.mp4'));
    return id;
  }

  Node simple(String id, String name, double x, double y, {int swatch = 0}) =>
      SimpleVideoNode(
        id: id,
        position: Position(x, y),
        name: name,
        swatch: swatch,
        videoId: video(name.toLowerCase().replaceAll(' ', '_')),
      );

  final nodes = <Node>[
    const OriginNode(id: kOriginNodeId, position: Position(150, 250)),
    simple('arrival', 'Arrival', 480, 230),
    const CommentNode(
      id: 'note',
      position: Position(480, 60),
      attachedTo: 'arrival',
      text: '**Act one.** Wide shot of the cliffs at dusk.',
    ),
    BranchedVideoNode(
      id: 'keeper',
      position: const Position(860, 230),
      name: 'The keeper',
      videoId: video('the_keeper'),
      question: 'What do you do?',
      overrides: const VideoSettingsOverride(showQuestion: true),
      choices: const [
        Choice(id: 'k1', text: 'Climb the tower'),
        Choice(id: 'k2', text: 'Walk the shore'),
        Choice(
          id: 'k3',
          text: 'Ask about the storm',
          condition: 'visited("Shore")',
        ),
      ],
    ),
    const ChangeVariableNode(
      id: 'brave',
      position: Position(1290, 120),
      variableId: 'courage',
      operation: FmvChangeOperation.add,
      value: '1',
    ),
    const ChangeVariableNode(
      id: 'matches',
      position: Position(1290, 520),
      variableId: 'inventory',
      operation: FmvChangeOperation.addItem,
      value: '"matches"',
    ),
    simple('shore', 'Shore', 1640, 560, swatch: 3),
    simple('storm', 'The storm', 1290, 860, swatch: 3),
    BranchedVideoNode(
      id: 'stairs',
      position: const Position(1640, 100),
      name: 'Stairs',
      videoId: video('stairs'),
      swatch: 2,
      choices: const [
        Choice(
          id: 's1',
          text: 'Light the lantern',
          condition: 'inventory contains "matches"',
        ),
        Choice(id: 's2', text: 'Go back down'),
      ],
    ),
    const CompareNode(
      id: 'lit',
      position: Position(2060, 120),
      expression: 'courage ≥ 2 and inventory contains "matches"',
    ),
    simple('dawn', 'Dawn', 2440, 0, swatch: 2),
    simple('lost', 'Lost at sea', 2440, 420, swatch: 5),
  ];

  Edge edge(String from, String port, String to) => Edge(
    from: PortRef(nodeId: from, port: port),
    to: PortRef(nodeId: to, port: PortRef.inputPortKey),
  );

  final document = ProjectDocument.empty();
  return document.copyWith(
    info: const ProjectInfo(
      title: 'The Lighthouse',
      description: 'A keeper, a storm and a lantern to light.',
    ),
    screens: [
      for (final screen in document.screens)
        screen.kind == ScreenKind.menu
            ? screen.copyWith(backgroundId: 'v1')
            : screen,
    ],
    variables: const [
      Variable.number(id: 'courage', name: 'courage'),
      Variable.list(id: 'inventory', name: 'inventory'),
      Variable.string(id: 'keeper', name: 'keeper_name', initial: 'Elias'),
      Variable.boolean(id: 'storm', name: 'storm_warned'),
    ],
    media: [...media, ...document.media],
    nodes: {for (final node in nodes) node.id: node},
    edges: [
      edge(kOriginNodeId, kNextPortKey, 'arrival'),
      edge('arrival', kNextPortKey, 'keeper'),
      edge('keeper', 'k1', 'brave'),
      edge('keeper', 'k2', 'matches'),
      edge('keeper', 'k3', 'storm'),
      edge('brave', kNextPortKey, 'stairs'),
      edge('matches', kNextPortKey, 'shore'),
      edge('shore', kNextPortKey, 'keeper'),
      edge('storm', kNextPortKey, 'stairs'),
      edge('stairs', 's1', 'lit'),
      edge('stairs', 's2', 'keeper'),
      edge('lit', kTruePortKey, 'dawn'),
      edge('lit', kFalsePortKey, 'lost'),
    ],
  );
}

/// The same story as Twine would write it (SugarCube, Twee 3).
const _twee = r'''
:: StoryTitle
The Lighthouse

:: StoryData
{"ifid": "5F2C6F86-1B9A-4C56-9D0F-6A9E1D2B7C11", "format": "SugarCube", "start": "Arrival"}

:: StoryInit
<<set $courage to 0>>
<<set $inventory to []>>

:: Arrival
The cliffs at dusk. A light turns, high above.
[[Knock on the door|The keeper]]

:: The keeper
"Another one lost on the cliffs?" asks the keeper.
[[Climb the tower|Stairs][$courage += 1]]
[[Walk the shore|Shore]]
<<if visited("Shore")>>[[Ask about the storm|The storm]]<</if>>

:: Shore
<<set $inventory.push("matches")>>
Driftwood, a tin box, a box of matches.
[[Back to the keeper|The keeper]]

:: The storm
"It comes every year on this night."
[[Climb the tower|Stairs]]

:: Stairs
Two hundred steps to the lantern.
<<if $inventory.includes("matches")>>[[Light the lantern|Lantern]]<</if>>
[[Go back down|The keeper]]

:: Lantern
<<if $courage gte 2>><<goto "Dawn">><<else>><<goto "Lost at sea">><</if>>

:: Dawn
The ship comes in safe.

:: Lost at sea
The light never turned.
''';

// ------------------------------------------------------------- the media

/// A painted landscape for each video, in the colors of its scene, in
/// place of a frame of film.
class _Scenes implements ThumbnailService {
  @override
  Future<Uint8List?> thumbnailFor(String path) async {
    final name = path.split(r'\').last.split('.').first;
    final scene = _palettes[name] ?? _palettes['arrival']!;
    const size = Size(1280, 720);
    final recorder = ui.PictureRecorder();
    _paint(Canvas(recorder), size, scene, name.hashCode);
    final image = await recorder.endRecording().toImage(
      size.width.toInt(),
      size.height.toInt(),
    );
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    return png!.buffer.asUint8List();
  }
}

/// Sky from top to horizon, the sun or moon, and the hills, far to near.
typedef _Palette = ({
  Color top,
  Color horizon,
  Color sun,
  double sunX,
  double sunY,
  List<Color> hills,
  bool tower,
});

const _palettes = <String, _Palette>{
  'arrival': (
    top: Color(0xFF2B1B4A),
    horizon: Color(0xFFF08A4B),
    sun: Color(0xFFFFD27A),
    sunX: 0.7,
    sunY: 0.62,
    hills: [Color(0xFF7A3D5C), Color(0xFF4A2445), Color(0xFF22142E)],
    tower: true,
  ),
  'the_keeper': (
    top: Color(0xFF0B1630),
    horizon: Color(0xFF3B5A8C),
    sun: Color(0xFFE8EEF8),
    sunX: 0.25,
    sunY: 0.25,
    hills: [Color(0xFF263D63), Color(0xFF182A47), Color(0xFF0C1526)],
    tower: true,
  ),
  'stairs': (
    top: Color(0xFF3A2410),
    horizon: Color(0xFFD9A441),
    sun: Color(0xFFFFE6A8),
    sunX: 0.5,
    sunY: 0.4,
    hills: [Color(0xFF8A5A24), Color(0xFF5A3816), Color(0xFF2A1A0B)],
    tower: false,
  ),
  'shore': (
    top: Color(0xFF7FB8D9),
    horizon: Color(0xFFE6F0E8),
    sun: Color(0xFFFFFFFF),
    sunX: 0.8,
    sunY: 0.3,
    hills: [Color(0xFF5F9A9E), Color(0xFF3C7377), Color(0xFFC9B48A)],
    tower: true,
  ),
  'the_storm': (
    top: Color(0xFF1C2226),
    horizon: Color(0xFF59646B),
    sun: Color(0xFF9AA5AB),
    sunX: 0.6,
    sunY: 0.35,
    hills: [Color(0xFF3A4449), Color(0xFF263034), Color(0xFF12181B)],
    tower: true,
  ),
  'dawn': (
    top: Color(0xFF6A7FC4),
    horizon: Color(0xFFFFC9A8),
    sun: Color(0xFFFFF1D6),
    sunX: 0.45,
    sunY: 0.6,
    hills: [Color(0xFFB98AA8), Color(0xFF7C5E86), Color(0xFF3D3352)],
    tower: true,
  ),
  'lost_at_sea': (
    top: Color(0xFF050A12),
    horizon: Color(0xFF16324A),
    sun: Color(0xFF6E8CA8),
    sunX: 0.85,
    sunY: 0.2,
    hills: [Color(0xFF0F2436), Color(0xFF0A1826), Color(0xFF050C14)],
    tower: false,
  ),
};

void _paint(Canvas canvas, Size size, _Palette scene, int seed) {
  final w = size.width;
  final h = size.height;
  canvas.drawRect(
    Offset.zero & size,
    Paint()
      ..shader = ui.Gradient.linear(Offset.zero, Offset(0, h * 0.7), [
        scene.top,
        scene.horizon,
      ]),
  );
  final sun = Offset(w * scene.sunX, h * scene.sunY);
  canvas
    ..drawCircle(
      sun,
      h * 0.3,
      Paint()
        ..shader = ui.Gradient.radial(sun, h * 0.3, [
          scene.sun.withValues(alpha: 0.35),
          scene.sun.withValues(alpha: 0),
        ]),
    )
    ..drawCircle(sun, h * 0.07, Paint()..color = scene.sun);
  final random = math.Random(seed);
  for (var layer = 0; layer < scene.hills.length; layer++) {
    final base = h * (0.62 + 0.12 * layer);
    final phase = random.nextDouble() * math.pi * 2;
    final hill = Path()..moveTo(0, h);
    for (var x = 0.0; x <= w; x += 8) {
      final y =
          base -
          math.sin(x / w * math.pi * (1.5 + layer) + phase) * h * 0.06 -
          math.sin(x / w * math.pi * 7 + phase * 2) * h * 0.015;
      hill.lineTo(x, y);
    }
    hill
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(hill, Paint()..color = scene.hills[layer]);
    if (layer == 1 && scene.tower) _tower(canvas, w * 0.18, base - h * 0.05, h);
  }
}

/// The lighthouse, standing on the middle hills.
void _tower(Canvas canvas, double x, double ground, double h) {
  final body = Paint()..color = const Color(0xFFEDE6DA);
  final dark = Paint()..color = const Color(0xFF2A2A30);
  final top = ground - h * 0.34;
  canvas
    ..drawPath(
      Path()
        ..moveTo(x - h * 0.045, ground)
        ..lineTo(x - h * 0.028, top)
        ..lineTo(x + h * 0.028, top)
        ..lineTo(x + h * 0.045, ground)
        ..close(),
      body,
    )
    ..drawRect(
      Rect.fromLTRB(
        x - h * 0.04,
        ground - h * 0.2,
        x + h * 0.04,
        ground - h * 0.16,
      ),
      Paint()..color = const Color(0xFFB8433A),
    )
    ..drawRect(
      Rect.fromLTRB(x - h * 0.035, top - h * 0.05, x + h * 0.035, top),
      dark,
    )
    ..drawCircle(
      Offset(x, top - h * 0.025),
      h * 0.02,
      Paint()..color = const Color(0xFFFFE08A),
    );
}

class _Info implements MediaInfoService {
  const _Info();

  @override
  Future<VideoInfo?> read(String path) async => VideoInfo(
    path: path,
    duration: Duration(seconds: 8 + path.length % 40),
    width: 1920,
    height: 1080,
    frameRate: 24,
  );
}
