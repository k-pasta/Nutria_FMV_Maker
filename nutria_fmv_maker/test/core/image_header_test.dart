import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:nutria_fmv_maker/core/document/image_header.dart';

void main() {
  test('PNG: size and colour type', () {
    final bytes = Uint8List(32);
    bytes.setAll(0, [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]);
    ByteData.sublistView(bytes)
      ..setUint32(16, 1920)
      ..setUint32(20, 1080);
    bytes[25] = 6;
    expect(readImageHeader(bytes), (
      width: 1920,
      height: 1080,
      channels: ImageChannels.rgba,
    ));
    bytes[25] = 3;
    expect(readImageHeader(bytes)!.channels, ImageChannels.indexed);
  });

  test('JPEG: the frame header after another block', () {
    final bytes = Uint8List.fromList([
      0xFF, 0xD8, //
      0xFF, 0xE0, 0x00, 0x04, 0x00, 0x00, // an APP0 block, length 4
      0xFF, 0xC0, 0x00, 0x11, 0x08, 0x02, 0xD0, 0x05, 0x00, 0x03, // SOF0
      0, 0, 0, 0, 0, 0, 0, 0,
    ]);
    expect(readImageHeader(bytes), (
      width: 1280,
      height: 720,
      channels: ImageChannels.rgb,
    ));
  });

  test('GIF is indexed; anything else is unknown', () {
    final gif = Uint8List.fromList([
      ...'GIF89a'.codeUnits,
      0x40, 0x01, 0xF0, 0x00, // 320 × 240
    ]);
    expect(readImageHeader(gif), (
      width: 320,
      height: 240,
      channels: ImageChannels.indexed,
    ));
    expect(readImageHeader(Uint8List.fromList('hello'.codeUnits)), isNull);
    expect(readImageHeader(Uint8List(0)), isNull);
  });
}
