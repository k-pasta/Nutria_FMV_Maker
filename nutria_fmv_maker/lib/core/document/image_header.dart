// Reads an image's size and colour channels from the first bytes of its file
// (PNG, JPEG, GIF, BMP, WebP), without decoding the picture.
import 'dart:typed_data';

/// How an image stores its colours.
enum ImageChannels { gray, grayAlpha, rgb, rgba, indexed, cmyk }

/// An image's size in pixels and its channels.
typedef ImageHeader = ({int width, int height, ImageChannels channels});

/// How many bytes [readImageHeader] needs at most (JPEG's size can come
/// after other blocks, such as a thumbnail).
const kImageHeaderBytes = 256 * 1024;

/// The [ImageHeader] in [bytes] (the start of an image file), or `null`
/// for a format it doesn't know or a file it can't make sense of.
ImageHeader? readImageHeader(Uint8List bytes) {
  try {
    final data = ByteData.sublistView(bytes);
    bool starts(List<int> magic, [int at = 0]) {
      if (bytes.length < at + magic.length) return false;
      for (var i = 0; i < magic.length; i++) {
        if (bytes[at + i] != magic[i]) return false;
      }
      return true;
    }

    if (starts(const [0x89, 0x50, 0x4E, 0x47])) return _png(data);
    if (starts(const [0xFF, 0xD8])) return _jpeg(bytes, data);
    if (starts('GIF8'.codeUnits)) {
      return (
        width: data.getUint16(6, Endian.little),
        height: data.getUint16(8, Endian.little),
        channels: ImageChannels.indexed,
      );
    }
    if (starts('BM'.codeUnits)) {
      final bits = data.getUint16(28, Endian.little);
      return (
        width: data.getInt32(18, Endian.little).abs(),
        height: data.getInt32(22, Endian.little).abs(),
        channels: bits == 32
            ? ImageChannels.rgba
            : bits <= 8
            ? ImageChannels.indexed
            : ImageChannels.rgb,
      );
    }
    if (starts('RIFF'.codeUnits) && starts('WEBP'.codeUnits, 8)) {
      return _webp(bytes, data);
    }
  } on RangeError {
    return null;
  }
  return null;
}

ImageHeader _png(ByteData data) => (
  width: data.getUint32(16),
  height: data.getUint32(20),
  channels: switch (data.getUint8(25)) {
    0 => ImageChannels.gray,
    2 => ImageChannels.rgb,
    3 => ImageChannels.indexed,
    4 => ImageChannels.grayAlpha,
    _ => ImageChannels.rgba,
  },
);

/// Walks the JPEG's blocks to the first frame header (SOF).
ImageHeader? _jpeg(Uint8List bytes, ByteData data) {
  var i = 2;
  while (i + 9 < bytes.length) {
    if (bytes[i] != 0xFF) return null;
    final marker = bytes[i + 1];
    // Padding between blocks.
    if (marker == 0xFF) {
      i++;
      continue;
    }
    final length = data.getUint16(i + 2);
    final isFrame =
        marker >= 0xC0 &&
        marker <= 0xCF &&
        marker != 0xC4 &&
        marker != 0xC8 &&
        marker != 0xCC;
    if (isFrame) {
      return (
        height: data.getUint16(i + 5),
        width: data.getUint16(i + 7),
        channels: switch (bytes[i + 9]) {
          1 => ImageChannels.gray,
          4 => ImageChannels.cmyk,
          _ => ImageChannels.rgb,
        },
      );
    }
    i += 2 + length;
  }
  return null;
}

ImageHeader? _webp(Uint8List bytes, ByteData data) {
  final chunk = String.fromCharCodes(bytes.sublist(12, 16));
  switch (chunk) {
    case 'VP8 ':
      return (
        width: data.getUint16(26, Endian.little) & 0x3FFF,
        height: data.getUint16(28, Endian.little) & 0x3FFF,
        channels: ImageChannels.rgb,
      );
    case 'VP8L':
      final b = bytes.sublist(21, 25);
      return (
        width: 1 + (b[0] | ((b[1] & 0x3F) << 8)),
        height: 1 + ((b[1] >> 6) | (b[2] << 2) | ((b[3] & 0x0F) << 10)),
        channels: (b[3] >> 4) & 1 == 1 ? ImageChannels.rgba : ImageChannels.rgb,
      );
    case 'VP8X':
      int u24(int at) =>
          bytes[at] | (bytes[at + 1] << 8) | (bytes[at + 2] << 16);
      return (
        width: 1 + u24(24),
        height: 1 + u24(27),
        channels: bytes[20] & 0x10 != 0
            ? ImageChannels.rgba
            : ImageChannels.rgb,
      );
  }
  return null;
}
