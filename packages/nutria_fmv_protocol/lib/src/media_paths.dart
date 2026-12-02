// Where a story's media are: the folder the Maker copies them into, and the
// order the Player looks for them in. Pure string work (no dart:io), so it
// runs anywhere.

/// The folder an exported story's media are copied into, next to the story
/// (or at the root of a bundle).
const kFmvMediaFolder = 'media';

/// Where to look for media file [written] (as the story writes it) of a
/// story in folder [storyDir], in order:
/// 1. the path as written, from the story's folder (exact, even when two
///    files share a name);
/// 2. `media/<file name>` next to the story;
/// 3. `<file name>` next to the story;
/// 4. the path itself when it's absolute (stories exported before paths
///    were relative).
///
/// Paths are joined with [storyDir]'s separator (`\` if it has one, else
/// `/`); the story may have been written on another system, so [written]
/// may use either.
List<String> fmvMediaCandidates(String written, String storyDir) {
  final separator = storyDir.contains(r'\') ? r'\' : '/';
  final parts = written.split(RegExp(r'[\\/]'));
  final name = parts.last;
  final absolute = written.startsWith('/') ||
      written.startsWith(r'\') ||
      RegExp(r'^[A-Za-z]:').hasMatch(written);
  String join(List<String> more) => _join(storyDir, more, separator);
  return [
    if (!absolute) join(parts),
    join([kFmvMediaFolder, name]),
    join([name]),
    if (absolute) written,
  ];
}

/// [base] and then [more], `.` and `..` resolved, joined by [separator].
/// [base]'s leading separators (a root, or a network share's `\\`) are
/// kept.
String _join(String base, List<String> more, String separator) {
  final lead = RegExp(r'^[\\/]*').firstMatch(base)![0]!.length;
  final segments = <String>[];
  for (final segment in [
    ...base.substring(lead).split(RegExp(r'[\\/]')),
    ...more
  ]) {
    if (segment.isEmpty || segment == '.') continue;
    if (segment == '..' && segments.isNotEmpty && segments.last != '..') {
      segments.removeLast();
    } else {
      segments.add(segment);
    }
  }
  return separator * lead + segments.join(separator);
}
