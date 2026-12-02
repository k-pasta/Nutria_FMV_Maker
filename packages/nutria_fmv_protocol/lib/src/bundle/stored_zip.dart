// A story bundle (.fmvpack): a zip archive whose files are stored, not
// compressed (videos and audio are compressed already), so each file sits
// whole at a known place and can be read (or streamed) without unpacking.
// Any zip tool opens it. ZIP64 records are used past 4 GB.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

/// The file extension of story bundles.
const kFmvBundleExtension = 'fmvpack';

/// The story inside a bundle, at its root; media paths in it are relative
/// to the bundle's root (`media/intro.mp4`).
const kFmvBundleStory = 'story.fmv';

const _localSignature = 0x04034b50;
const _centralSignature = 0x02014b50;
const _endSignature = 0x06054b50;
const _zip64EndSignature = 0x06064b50;
const _zip64LocatorSignature = 0x07064b50;
const _zip64ExtraId = 0x0001;
const _max32 = 0xFFFFFFFF;
const _max16 = 0xFFFF;
const _stored = 0;
const _deflated = 8;

/// One file in a bundle: where its bytes start and how many there are.
class FmvBundleEntry {
  const FmvBundleEntry(this.name, this.offset, this.length);

  /// Its path in the bundle, with `/` separators.
  final String name;

  /// Where its data starts, from the start of the bundle file.
  final int offset;
  final int length;
}

/// Writes a bundle: [addText] and [addFile] in order (the story first, so
/// readers find it at once), then [close].
///
/// It also writes ordinary zip files (a game exported for sharing), whose
/// files can be compressed ([addFile] with `deflate`). Bundles never are:
/// [FmvBundle] reads stored files only.
class FmvBundleWriter {
  FmvBundleWriter._(this._out);

  /// Starts a bundle at [path] (replacing what's there).
  static Future<FmvBundleWriter> create(String path) async =>
      FmvBundleWriter._(await File(path).open(mode: FileMode.write));

  final RandomAccessFile _out;
  final _central = BytesBuilder();
  int _count = 0;

  /// Adds [text] (UTF-8) as [name].
  Future<void> addText(String name, String text) =>
      _addBytes(name, utf8.encode(text));

  Future<void> _addBytes(String name, List<int> bytes) async {
    final start = await _out.position();
    await _writeLocalHeader(name, _stored);
    final crc = Crc32()..add(bytes);
    await _out.writeFrom(bytes);
    await _finish(name, start, bytes.length, bytes.length, crc.value, _stored);
  }

  /// Adds the file at [source] as [name], copying it in chunks, compressed
  /// with [deflate] (not in bundles); [onProgress] gets the bytes read so
  /// far.
  Future<void> addFile(
    String name,
    String source, {
    bool deflate = false,
    void Function(int copied)? onProgress,
  }) async {
    final method = deflate ? _deflated : _stored;
    final start = await _out.position();
    await _writeLocalHeader(name, method);
    final crc = Crc32();
    var length = 0;
    var written = 0;
    final read = File(source).openRead().map((chunk) {
      crc.add(chunk);
      length += chunk.length;
      onProgress?.call(length);
      return chunk;
    });
    await for (final chunk
        in deflate ? read.transform(ZLibCodec(raw: true).encoder) : read) {
      await _out.writeFrom(chunk);
      written += chunk.length;
    }
    await _finish(name, start, length, written, crc.value, method);
  }

  /// A local header with room for a ZIP64 record; sizes and CRC are filled
  /// in by [_finish] once the data is written.
  Future<void> _writeLocalHeader(String name, int method) async {
    final nameBytes = utf8.encode(name);
    final header = _Bytes()
      ..u32(_localSignature)
      ..u16(45) // version needed: ZIP64
      ..u16(0x0800) // UTF-8 names
      ..u16(method)
      ..u16(0)
      ..u16(0x21) // time and date: 1980-01-01
      ..u32(0) // crc, later
      ..u32(_max32) // sizes in the ZIP64 record
      ..u32(_max32)
      ..u16(nameBytes.length)
      ..u16(20)
      ..bytes(nameBytes)
      ..u16(_zip64ExtraId)
      ..u16(16)
      ..u64(0)
      ..u64(0);
    await _out.writeFrom(header.take());
  }

  /// Fills in the local header of the file at [start] ([length] bytes,
  /// [written] of them once compressed) and records it for the directory.
  Future<void> _finish(
    String name,
    int start,
    int length,
    int written,
    int crc,
    int method,
  ) async {
    final end = await _out.position();
    final nameLength = utf8.encode(name).length;
    // The CRC, then the sizes in the ZIP64 record.
    await _out.setPosition(start + 14);
    await _out.writeFrom((_Bytes()..u32(crc)).take());
    await _out.setPosition(start + 30 + nameLength + 4);
    await _out.writeFrom((_Bytes()
          ..u64(length)
          ..u64(written))
        .take());
    await _out.setPosition(end);

    final nameBytes = utf8.encode(name);
    _central.add(
      (_Bytes()
            ..u32(_centralSignature)
            ..u16(45)
            ..u16(45)
            ..u16(0x0800)
            ..u16(method)
            ..u16(0)
            ..u16(0x21)
            ..u32(crc)
            ..u32(_max32)
            ..u32(_max32)
            ..u16(nameBytes.length)
            ..u16(28)
            ..u16(0)
            ..u16(0)
            ..u16(0)
            ..u32(0)
            ..u32(_max32)
            ..bytes(nameBytes)
            ..u16(_zip64ExtraId)
            ..u16(24)
            ..u64(length)
            ..u64(written)
            ..u64(start))
          .take(),
    );
    _count++;
  }

  /// Writes the directory of the files and closes the bundle.
  Future<void> close() async {
    final centralStart = await _out.position();
    final central = _central.takeBytes();
    await _out.writeFrom(central);
    final zip64End = await _out.position();
    final end = _Bytes()
      ..u32(_zip64EndSignature)
      ..u64(44)
      ..u16(45)
      ..u16(45)
      ..u32(0)
      ..u32(0)
      ..u64(_count)
      ..u64(_count)
      ..u64(central.length)
      ..u64(centralStart)
      ..u32(_zip64LocatorSignature)
      ..u32(0)
      ..u64(zip64End)
      ..u32(1)
      ..u32(_endSignature)
      ..u16(0)
      ..u16(0)
      ..u16(_count > _max16 ? _max16 : _count)
      ..u16(_count > _max16 ? _max16 : _count)
      ..u32(central.length > _max32 ? _max32 : central.length)
      ..u32(centralStart > _max32 ? _max32 : centralStart)
      ..u16(0);
    await _out.writeFrom(end.take());
    await _out.close();
  }
}

/// Reads a bundle's directory: where each file is. Its files are stored, so
/// they can be read straight from the bundle file.
class FmvBundle {
  FmvBundle._(this.path, this.entries);

  /// The bundle file.
  final String path;

  /// Its files by name.
  final Map<String, FmvBundleEntry> entries;

  /// Reads the directory of the bundle at [path]; throws
  /// [FormatException] if it isn't a bundle (a zip with stored files).
  static Future<FmvBundle> open(String path) async {
    final file = await File(path).open();
    try {
      final length = await file.length();
      // The end record is in the last 64 KiB (it may have a comment).
      final tailLength = length < 65557 ? length : 65557;
      await file.setPosition(length - tailLength);
      final tail = await file.read(tailLength);
      final view = ByteData.sublistView(tail);
      var endAt = -1;
      for (var i = tail.length - 22; i >= 0; i--) {
        if (view.getUint32(i, Endian.little) == _endSignature) {
          endAt = i;
          break;
        }
      }
      if (endAt < 0) throw const FormatException('Not a zip archive');
      var count = view.getUint16(endAt + 10, Endian.little);
      var centralSize = view.getUint32(endAt + 12, Endian.little);
      var centralStart = view.getUint32(endAt + 16, Endian.little);
      // ZIP64: the locator just before the end record.
      final locatorAt = endAt - 20;
      if (locatorAt >= 0 &&
          view.getUint32(locatorAt, Endian.little) == _zip64LocatorSignature) {
        final zip64EndAt = view.getUint64(locatorAt + 8, Endian.little);
        await file.setPosition(zip64EndAt);
        final record = ByteData.sublistView(await file.read(56));
        if (record.getUint32(0, Endian.little) == _zip64EndSignature) {
          count = record.getUint64(32, Endian.little);
          centralSize = record.getUint64(40, Endian.little);
          centralStart = record.getUint64(48, Endian.little);
        }
      }
      await file.setPosition(centralStart);
      final central = await file.read(centralSize);
      final c = ByteData.sublistView(central);
      final entries = <String, FmvBundleEntry>{};
      var at = 0;
      for (var n = 0; n < count; n++) {
        if (c.getUint32(at, Endian.little) != _centralSignature) {
          throw const FormatException('Damaged zip directory');
        }
        final method = c.getUint16(at + 10, Endian.little);
        var size = c.getUint32(at + 24, Endian.little);
        final nameLength = c.getUint16(at + 28, Endian.little);
        final extraLength = c.getUint16(at + 30, Endian.little);
        final commentLength = c.getUint16(at + 32, Endian.little);
        var localAt = c.getUint32(at + 42, Endian.little);
        final name = utf8.decode(
          central.sublist(at + 46, at + 46 + nameLength),
        );
        // ZIP64 sizes and offset, in that order, for the fields that are
        // full.
        var extra = at + 46 + nameLength;
        final extraEnd = extra + extraLength;
        while (extra + 4 <= extraEnd) {
          final id = c.getUint16(extra, Endian.little);
          final dataLength = c.getUint16(extra + 2, Endian.little);
          if (id == _zip64ExtraId) {
            var field = extra + 4;
            if (size == _max32) {
              size = c.getUint64(field, Endian.little);
              field += 8;
            }
            if (c.getUint32(at + 20, Endian.little) == _max32) field += 8;
            if (localAt == _max32) {
              localAt = c.getUint64(field, Endian.little);
            }
          }
          extra += 4 + dataLength;
        }
        if (method != 0) {
          throw FormatException('$name is compressed; bundles store files');
        }
        // The data follows the local header, whose name and extra lengths
        // can differ from the directory's.
        await file.setPosition(localAt + 26);
        final local = ByteData.sublistView(await file.read(4));
        final dataAt = localAt +
            30 +
            local.getUint16(0, Endian.little) +
            local.getUint16(2, Endian.little);
        entries[name] = FmvBundleEntry(name, dataAt, size);
        at = extraEnd + commentLength;
      }
      return FmvBundle._(path, entries);
    } finally {
      await file.close();
    }
  }

  /// The bytes of [name] (all of them, or [length] from [start]); `null`
  /// if the bundle has no such file.
  Future<Uint8List?> read(String name, {int start = 0, int? length}) async {
    final entry = entries[name];
    if (entry == null) return null;
    final count = (length ?? entry.length - start).clamp(0, entry.length);
    final file = await File(path).open();
    try {
      await file.setPosition(entry.offset + start);
      return await file.read(count);
    } finally {
      await file.close();
    }
  }

  /// The text of [name] (UTF-8), or `null` without it.
  Future<String?> readText(String name) async {
    final bytes = await read(name);
    return bytes == null ? null : utf8.decode(bytes, allowMalformed: true);
  }
}

/// CRC-32 (the zip one), fed in chunks.
class Crc32 {
  static final _table = List<int>.generate(256, (n) {
    var c = n;
    for (var k = 0; k < 8; k++) {
      c = c & 1 != 0 ? 0xEDB88320 ^ (c >> 1) : c >> 1;
    }
    return c;
  });

  int _crc = 0xFFFFFFFF;

  void add(List<int> bytes) {
    var crc = _crc;
    for (final b in bytes) {
      crc = _table[(crc ^ b) & 0xFF] ^ (crc >> 8);
    }
    _crc = crc;
  }

  int get value => _crc ^ 0xFFFFFFFF;
}

/// Little-endian bytes, built up.
class _Bytes {
  final _builder = BytesBuilder();

  void u16(int v) => _builder.add([v & 0xFF, (v >> 8) & 0xFF]);

  void u32(int v) => _builder.add([
        v & 0xFF,
        (v >> 8) & 0xFF,
        (v >> 16) & 0xFF,
        (v >> 24) & 0xFF,
      ]);

  void u64(int v) {
    u32(v & 0xFFFFFFFF);
    u32((v >> 32) & 0xFFFFFFFF);
  }

  void bytes(List<int> b) => _builder.add(b);

  Uint8List take() => _builder.takeBytes();
}
