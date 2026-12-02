// A story exported as a game for Windows: the Player's runtime renamed after
// the story, its bundle next to it, and its icon. The pure parts: names,
// and the .ico format the icon is written in.
import 'dart:typed_data';

import 'package:nutria_fmv_protocol/nutria_fmv_protocol.dart';

/// The Player's program in the runtime folder the Maker ships.
const kRuntimeExe = 'nutria_fmv_player.exe';

/// The game's story, next to its program (the Player looks for it there).
const kGameStoryFile = 'story.fmvpack';

/// The sizes the game's icon is made in (Windows picks one per place).
const kGameIconSizes = [16, 24, 32, 48, 64, 128, 256];

/// Names Windows keeps for devices: not usable as file names.
const _reserved = {
  'CON', 'PRN', 'AUX', 'NUL', //
  'COM1', 'COM2', 'COM3', 'COM4', 'COM5', 'COM6', 'COM7', 'COM8', 'COM9',
  'LPT1', 'LPT2', 'LPT3', 'LPT4', 'LPT5', 'LPT6', 'LPT7', 'LPT8', 'LPT9',
};

/// [title] as a file and folder name on Windows: without the characters it
/// forbids or trailing dots and spaces; [fallback] when nothing is left.
String gameFileName(String? title, {String fallback = 'Game'}) {
  // Bold and italic marks aren't part of the name.
  var name = plainTextOf(title ?? '')
      .replaceAll(RegExp(r'[<>:"/\\|?*\x00-\x1F]'), '')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim()
      .replaceAll(RegExp(r'[. ]+$'), '');
  if (name.isEmpty) name = fallback;
  if (_reserved.contains(name.toUpperCase())) name = '${name}_';
  return name.length > 80 ? name.substring(0, 80).trim() : name;
}

/// Whether a file of the game should be compressed in its zip: everything
/// but the bundle, whose videos and audio are compressed already.
bool compressInGameZip(String name) => !name.toLowerCase().endsWith('.fmvpack');

/// One image of an icon.
class IcoImage {
  const IcoImage(this.size, this.data);

  /// Its width and height, in pixels.
  final int size;

  /// PNG data (an .ico may hold PNGs, which Windows reads since Vista).
  final Uint8List data;
}

/// An .ico file holding [images].
Uint8List buildIco(List<IcoImage> images) {
  final header = ByteData(6 + 16 * images.length)
    ..setUint16(0, 0, Endian.little)
    ..setUint16(2, 1, Endian.little) // an icon
    ..setUint16(4, images.length, Endian.little);
  var offset = header.lengthInBytes;
  for (final (i, image) in images.indexed) {
    final at = 6 + 16 * i;
    _entry(header, at, image);
    header.setUint32(at + 12, offset, Endian.little);
    offset += image.data.length;
  }
  return Uint8List.fromList([
    ...header.buffer.asUint8List(),
    for (final image in images) ...image.data,
  ]);
}

/// The images of .ico [bytes]; empty if it isn't one.
List<IcoImage> parseIco(Uint8List bytes) {
  if (bytes.length < 6) return const [];
  final view = ByteData.sublistView(bytes);
  if (view.getUint16(0, Endian.little) != 0 ||
      view.getUint16(2, Endian.little) != 1) {
    return const [];
  }
  final count = view.getUint16(4, Endian.little);
  if (bytes.length < 6 + 16 * count) return const [];
  return [for (var i = 0; i < count; i++) ?_image(bytes, view, 6 + 16 * i)];
}

IcoImage? _image(Uint8List bytes, ByteData view, int at) {
  final size = view.getUint8(at);
  final length = view.getUint32(at + 8, Endian.little);
  final offset = view.getUint32(at + 12, Endian.little);
  if (offset + length > bytes.length) return null;
  return IcoImage(
    size == 0 ? 256 : size,
    Uint8List.sublistView(bytes, offset, offset + length),
  );
}

/// The 12 bytes an icon directory entry and a resource's group entry share:
/// size, colors, planes, bits per pixel and the data's length.
void _entry(ByteData out, int at, IcoImage image) {
  final side = image.size >= 256 ? 0 : image.size;
  out
    ..setUint8(at, side)
    ..setUint8(at + 1, side)
    ..setUint8(at + 2, 0) // no palette
    ..setUint8(at + 3, 0)
    ..setUint16(at + 4, 1, Endian.little) // planes
    ..setUint16(at + 6, 32, Endian.little) // bits per pixel
    ..setUint32(at + 8, image.data.length, Endian.little);
}

/// The group-icon resource of an exe (`RT_GROUP_ICON`) listing [images],
/// which are stored as icon resources (`RT_ICON`) numbered from [firstId].
Uint8List iconGroupResource(List<IcoImage> images, {int firstId = 1}) {
  final out = ByteData(6 + 14 * images.length)
    ..setUint16(0, 0, Endian.little)
    ..setUint16(2, 1, Endian.little)
    ..setUint16(4, images.length, Endian.little);
  for (final (i, image) in images.indexed) {
    final at = 6 + 14 * i;
    _entry(out, at, image);
    out.setUint16(at + 12, firstId + i, Endian.little);
  }
  return out.buffer.asUint8List();
}

/// The icon resource ids a group-icon resource ([group]) lists.
List<int> iconIdsOfGroup(Uint8List group) {
  if (group.length < 6) return const [];
  final view = ByteData.sublistView(group);
  final count = view.getUint16(4, Endian.little);
  return [
    for (var i = 0; i < count && 6 + 14 * i + 14 <= group.length; i++)
      view.getUint16(6 + 14 * i + 12, Endian.little),
  ];
}
