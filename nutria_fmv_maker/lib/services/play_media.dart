// The open project's media for Play mode: played from where they were
// imported, as the document names them (absolute paths), with no export.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:nutria_fmv_playback/nutria_fmv_playback.dart';

/// [StoryMedia] for a story exported in memory with the files' own paths.
class ImportedMedia implements StoryMedia {
  const ImportedMedia();

  @override
  String playable(String written) => written;

  @override
  Future<Uint8List?> bytes(String written) async {
    try {
      return await File(written).readAsBytes();
    } on FileSystemException {
      return null;
    }
  }

  @override
  Future<String?> text(String written) async {
    final data = await bytes(written);
    if (data == null) return null;
    // Subtitles saved in an old code page rather than UTF-8 still show.
    try {
      return utf8.decode(data);
    } on FormatException {
      return latin1.decode(data);
    }
  }

  @override
  Future<void> close() async {}
}
