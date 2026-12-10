// Reading a Twine story: Twee 3 (and older Twee) text, or the HTML Twine 2
// publishes, into its passages.
import 'dart:convert';

/// The story formats the importer understands.
enum TwineFormat { sugarCube, harlowe, other }

/// One passage: its [name], [tags] and [text] (the source, not rendered).
class TwinePassage {
  const TwinePassage(this.name, this.text, {this.tags = const []});

  final String name;
  final String text;
  final List<String> tags;
}

/// A whole story.
class TwineStory {
  const TwineStory({
    required this.title,
    required this.format,
    required this.start,
    required this.passages,
  });

  final String title;
  final TwineFormat format;

  /// The passage the story starts at, if it says.
  final String? start;
  final List<TwinePassage> passages;
}

/// [source] as a Twine story (published HTML or Twee), or `null` if it
/// isn't one.
TwineStory? readTwineStory(String source) =>
    source.contains('<tw-storydata') ? _readHtml(source) : _readTwee(source);

TwineFormat _formatNamed(String? name, String text) {
  final lower = name?.toLowerCase() ?? '';
  if (lower.contains('sugarcube')) return TwineFormat.sugarCube;
  if (lower.contains('harlowe')) return TwineFormat.harlowe;
  if (lower.isNotEmpty) return TwineFormat.other;
  // Older Twee files don't say: guess from the macros.
  if (text.contains('<<')) return TwineFormat.sugarCube;
  if (RegExp(r'\((set|if|link|go-to|put):').hasMatch(text)) {
    return TwineFormat.harlowe;
  }
  return TwineFormat.other;
}

TwineStory? _readTwee(String source) {
  final header = RegExp(r'^::(.*)$', multiLine: true);
  final matches = header.allMatches(source).toList();
  if (matches.isEmpty) return null;
  final passages = <TwinePassage>[];
  var title = '';
  Map<String, dynamic>? data;
  for (final (i, m) in matches.indexed) {
    final end = i + 1 < matches.length ? matches[i + 1].start : source.length;
    final text = source.substring(m.end, end).replaceAll('\r\n', '\n').trim();
    var line = m.group(1)!.trim();
    // Metadata {…} and tags […] at the end of the header line.
    if (line.endsWith('}')) {
      final open = line.lastIndexOf(' {');
      if (open >= 0) line = line.substring(0, open).trimRight();
    }
    var tags = <String>[];
    if (line.endsWith(']') && !line.endsWith(r'\]')) {
      final open = line.lastIndexOf('[');
      if (open > 0 && line[open - 1] != r'\') {
        tags = line
            .substring(open + 1, line.length - 1)
            .split(RegExp(r'\s+'))
            .where((t) => t.isNotEmpty)
            .toList();
        line = line.substring(0, open).trimRight();
      }
    }
    final name = line.replaceAllMapped(RegExp(r'\\(.)'), (m) => m.group(1)!);
    if (name == 'StoryTitle') {
      title = text;
    } else if (name == 'StoryData') {
      try {
        data = jsonDecode(text) as Map<String, dynamic>;
      } on FormatException {
        data = null;
      }
    } else {
      passages.add(TwinePassage(name, text, tags: tags));
    }
  }
  final all = passages.map((p) => p.text).join('\n');
  return TwineStory(
    title: title,
    format: _formatNamed(data?['format'] as String?, all),
    start:
        data?['start'] as String? ??
        (passages.any((p) => p.name == 'Start') ? 'Start' : null),
    passages: passages,
  );
}

TwineStory? _readHtml(String source) {
  final story = RegExp(r'<tw-storydata\b([^>]*)>').firstMatch(source);
  if (story == null) return null;
  final storyAttributes = _attributes(story.group(1)!);
  final passages = <TwinePassage>[];
  final ids = <String, String>{};
  for (final m in RegExp(
    r'<tw-passagedata\b([^>]*)>([\s\S]*?)</tw-passagedata>',
  ).allMatches(source)) {
    final attributes = _attributes(m.group(1)!);
    final name = attributes['name'] ?? '';
    ids[attributes['pid'] ?? ''] = name;
    passages.add(
      TwinePassage(
        name,
        _unescape(m.group(2)!).replaceAll('\r\n', '\n').trim(),
        tags: (attributes['tags'] ?? '')
            .split(RegExp(r'\s+'))
            .where((t) => t.isNotEmpty)
            .toList(),
      ),
    );
  }
  final all = passages.map((p) => p.text).join('\n');
  return TwineStory(
    title: storyAttributes['name'] ?? '',
    format: _formatNamed(storyAttributes['format'], all),
    start: ids[storyAttributes['startnode']],
    passages: passages,
  );
}

Map<String, String> _attributes(String text) => {
  for (final m in RegExp(
    r'''([\w-]+)\s*=\s*(?:"([^"]*)"|'([^']*)')''',
  ).allMatches(text))
    m.group(1)!: _unescape(m.group(2) ?? m.group(3) ?? ''),
};

String _unescape(String text) => text.replaceAllMapped(
  RegExp(r'&(#x[0-9a-fA-F]+|#\d+|amp|lt|gt|quot|apos);'),
  (m) {
    final code = m.group(1)!;
    return switch (code) {
      'amp' => '&',
      'lt' => '<',
      'gt' => '>',
      'quot' => '"',
      'apos' => "'",
      _ when code.startsWith('#x') => String.fromCharCode(
        int.parse(code.substring(2), radix: 16),
      ),
      _ => String.fromCharCode(int.parse(code.substring(1))),
    };
  },
);
