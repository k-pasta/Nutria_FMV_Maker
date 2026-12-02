// Draws a game's icon from an image at the sizes Windows uses, with
// Flutter's own image decoder (PNG, JPEG, WebP, GIF, BMP): no extra library.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:nutria_fmv_maker/core/protocol/game_export.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'icon_renderer.g.dart';

/// Makes icons from images.
abstract interface class IconRenderer {
  /// The image at [path] at each of [sizes], centered in a square (a
  /// non-square image keeps its shape, with transparent bands); empty if it
  /// can't be read.
  Future<List<IcoImage>> render(String path, List<int> sizes);
}

/// [IconRenderer] with dart:ui.
class FlutterIconRenderer implements IconRenderer {
  const FlutterIconRenderer();

  @override
  Future<List<IcoImage>> render(String path, List<int> sizes) async {
    final ui.Image source;
    try {
      final codec = await ui.instantiateImageCodec(
        await File(path).readAsBytes(),
      );
      source = (await codec.getNextFrame()).image;
      codec.dispose();
    } on Object {
      return const [];
    }
    try {
      return [for (final size in sizes) await _draw(source, size)];
    } finally {
      source.dispose();
    }
  }

  static Future<IcoImage> _draw(ui.Image source, int size) async {
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);
    final scale =
        size / (source.width > source.height ? source.width : source.height);
    final width = source.width * scale;
    final height = source.height * scale;
    canvas.drawImageRect(
      source,
      ui.Rect.fromLTWH(0, 0, source.width.toDouble(), source.height.toDouble()),
      ui.Rect.fromLTWH((size - width) / 2, (size - height) / 2, width, height),
      ui.Paint()..filterQuality = ui.FilterQuality.high,
    );
    final image = await recorder.endRecording().toImage(size, size);
    try {
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      return IcoImage(size, png!.buffer.asUint8List());
    } finally {
      image.dispose();
    }
  }
}

/// The app's [IconRenderer]. Override in tests.
@Riverpod(keepAlive: true)
IconRenderer iconRenderer(Ref ref) => const FlutterIconRenderer();
