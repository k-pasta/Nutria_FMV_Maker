// Makes the sample projects in ../samples and the media they use (with FFmpeg).
//
// Run from nutria_fmv_maker:  dart run tool/make_samples.dart [--force]
//
// The media are numbered cards with a running timer and a tone, so it is
// always clear which clip is playing and where in it. They are generated,
// not committed: existing files are kept unless --force is given. FFmpeg is
// found on the PATH, or in the FFMPEG environment variable.
//
// The projects are built with the app's own model and saved with its own
// encoder, so they always match the current .nfmv format. Each has a comment
// node saying what to check.
import 'dart:io';

import 'package:nutria_fmv_maker/core/document/edge.dart';
import 'package:nutria_fmv_maker/core/document/media.dart';
import 'package:nutria_fmv_maker/core/document/music.dart';
import 'package:nutria_fmv_maker/core/document/node.dart';
import 'package:nutria_fmv_maker/core/document/position.dart';
import 'package:nutria_fmv_maker/core/document/project_document.dart';
import 'package:nutria_fmv_maker/core/document/variable.dart';
import 'package:nutria_fmv_maker/core/document/video_settings.dart';
import 'package:nutria_fmv_maker/core/document/voting.dart';
import 'package:nutria_fmv_maker/core/graph/ports.dart';
import 'package:nutria_fmv_maker/core/serialization/nfmv_codec.dart';
import 'package:nutria_fmv_protocol/nutria_fmv_protocol.dart';
import 'package:path/path.dart' as p;

final _samplesDir = p.normalize(p.absolute('..', 'samples'));
final _mediaDir = p.join(_samplesDir, 'media');
final _ffmpeg = Platform.environment['FFMPEG'] ?? 'ffmpeg';
const _font = 'C\\:/Windows/Fonts/arialbd.ttf';

/// Seconds of each numbered clip: long enough to read the answers.
const _clipSeconds = 8;

/// The numbered clips' background colors (dark enough for white text).
const _colors = [
  '0x2a4d69',
  '0x6b2d5c',
  '0x2d6b3c',
  '0x7a4b1e',
  '0x3d3d8f',
  '0x8f3d3d',
  '0x1e6b6b',
  '0x5c5c1e',
  '0x4b2a69',
  '0x69402a',
  '0x2a6950',
  '0x50506b',
];

Future<void> main(List<String> args) async {
  final force = args.contains('--force');
  await _makeMedia(force: force);
  final projects = {
    '01_branching': _branching(),
    '02_variables': _variables(),
    '03_music': _music(),
    '04_subtitles': _subtitles(),
    '05_odd_media': _oddMedia(),
    '06_voting': _voting(),
  };
  for (final MapEntry(:key, :value) in projects.entries) {
    final file = File(p.join(_samplesDir, '$key.nfmv'));
    await file.writeAsString(NfmvCodec.encode(value, projectDir: _samplesDir));
    stdout.writeln('wrote ${p.relative(file.path)}');
  }
}

// ---------------------------------------------------------------- media

/// File name of numbered clip [n] (1-based).
String _clip(int n) => 'clip_${n.toString().padLeft(2, '0')}.mp4';

/// The odd files: (name, label, ffmpeg size, rate, seconds, extra args).
const _odd = [
  ('portrait_1080x1920.mp4', 'PORTRAIT', '1080x1920', '30', 6, _h264),
  ('uhd_3840x2160.mp4', '4K', '3840x2160', '30', 6, _h264),
  ('film_23.976fps.mp4', '23.976', '1280x720', '24000/1001', 6, _h264),
  ('smooth_60fps.mp4', '60 FPS', '1280x720', '60', 6, _h264),
  ('very_short_1s.mp4', '1 S', '1280x720', '30', 1, _h264),
  ('long_90s.mp4', '90 S', '1280x720', '30', 90, _h264),
  ('vp9_opus.webm', 'WEBM', '1280x720', '30', 6, _vp9),
  ('hevc.mkv', 'HEVC', '1280x720', '30', 6, _hevc),
  (
    'a file name that is very long so that it has to wrap on the node '
        'many times over and over.mp4',
    'LONG NAME',
    '1280x720',
    '30',
    6,
    _h264,
  ),
  ('ultrawide_2560x1080.mp4', '21:9', '2560x1080', '30', 6, _h264),
];
const _h264 = [
  '-c:v',
  'libx264',
  '-preset',
  'veryfast',
  '-crf',
  '30',
  '-pix_fmt',
  'yuv420p',
  '-c:a',
  'aac',
  '-b:a',
  '96k',
];
const _vp9 = [
  '-c:v',
  'libvpx-vp9',
  '-b:v',
  '600k',
  '-deadline',
  'realtime',
  '-c:a',
  'libopus',
  '-b:a',
  '64k',
];
const _hevc = [
  '-c:v',
  'libx265',
  '-preset',
  'veryfast',
  '-crf',
  '30',
  '-pix_fmt',
  'yuv420p',
  '-c:a',
  'aac',
  '-b:a',
  '96k',
];

Future<void> _makeMedia({required bool force}) async {
  await Directory(_mediaDir).create(recursive: true);
  for (var n = 1; n <= _colors.length; n++) {
    await _card(
      _clip(n),
      label: n.toString().padLeft(2, '0'),
      color: _colors[n - 1],
      size: '1280x720',
      rate: '30',
      seconds: _clipSeconds,
      toneHz: 220 + 40 * n,
      codec: _h264,
      force: force,
    );
  }
  for (final (name, label, size, rate, seconds, codec) in _odd) {
    await _card(
      name,
      label: label,
      color: '0x333333',
      size: size,
      rate: rate,
      seconds: seconds,
      toneHz: 330,
      codec: codec,
      force: force,
    );
  }
  await _card(
    'no_audio.mp4',
    label: 'NO AUDIO',
    color: '0x333333',
    size: '1280x720',
    rate: '30',
    seconds: 6,
    toneHz: null,
    codec: _h264,
    force: force,
  );
  // Two music tracks: chords that are easy to tell apart, with a beat.
  await _musicFile('music_a.ogg', [220, 277, 330], force: force);
  await _musicFile('music_b.ogg', [196, 247, 294, 392], force: force);
  await _ffmpegOnce('icon.png', force, [
    '-f',
    'lavfi',
    '-i',
    'color=c=0x2a4d69:s=512x512:d=1',
    '-vf',
    _text('N', size: 'h/2', y: '(h-th)/2'),
    '-frames:v',
    '1',
  ]);
  for (final (n, lang) in _subtitledClips) {
    final file = File(p.join(_mediaDir, _srtName(n, lang)));
    if (force || !file.existsSync()) await file.writeAsString(_srt(n, lang));
  }
}

/// A card: [label] large, the file name small, a timer and a progress bar,
/// and a tone of [toneHz] (none if null) that beeps every second.
Future<void> _card(
  String name, {
  required String label,
  required String color,
  required String size,
  required String rate,
  required int seconds,
  required int? toneHz,
  required List<String> codec,
  required bool force,
}) {
  final [width, height] = size.split('x').map(int.parse).toList();
  final texts = [
    _text(_escape(label), size: _fit('h/4', label), y: '(h-th)/2-h/10'),
    _text(_escape(name), size: _fit('h/30', name), x: 'h/40', y: 'h/40'),
    _text('%{pts\\:hms}', size: _fit('h/12', '00:00:00.000'), y: 'h*0.68'),
  ].join(',');
  // Progress: a white bar sliding in from the left, full at the end
  // (drawbox can't animate: its "t" is the line thickness).
  final filters =
      '[0:v]$texts[card];'
      'color=c=white:s=${width}x${height ~/ 40}:r=$rate[bar];'
      "[card][bar]overlay=x='-W+W*t/$seconds':y=H-h:shortest=1";
  return _ffmpegOnce(name, force, [
    '-f',
    'lavfi',
    '-i',
    'color=c=$color:s=$size:r=$rate:d=$seconds',
    if (toneHz != null) ...[
      '-f', 'lavfi',
      // A quiet tone, louder for the first tenth of each second.
      '-i',
      "aevalsrc='(0.08+0.12*lt(mod(t,1),0.1))*sin(2*PI*$toneHz*t)'"
          ':s=48000:d=$seconds',
    ],
    '-filter_complex',
    filters,
    ...codec,
    if (toneHz == null) '-an',
    '-t',
    '$seconds',
  ]);
}

/// A 40 s looping chord of [hz] with a soft beat twice a second.
Future<void> _musicFile(String name, List<int> hz, {required bool force}) {
  final chord = [for (final f in hz) 'sin(2*PI*$f*t)'].join('+');
  return _ffmpegOnce(name, force, [
    '-f',
    'lavfi',
    '-i',
    "aevalsrc='(0.05+0.05*lt(mod(t,0.5),0.08))*($chord)':s=48000:d=40",
    '-c:a',
    'libvorbis',
    '-q:a',
    '3',
  ]);
}

String _text(
  String text, {
  required String size,
  String? x,
  required String y,
}) =>
    "drawtext=fontfile='$_font':text='$text':fontsize=$size:fontcolor=white"
    ':x=${x ?? '(w-tw)/2'}:y=$y';

/// A font size of [size], smaller if [text] would be wider than the frame
/// (bold digits and capitals are about 0.65 of the size wide).
String _fit(String size, String text) =>
    "'min($size,w/${(text.length * 0.65 + 2).ceil()})'";

/// Escapes what drawtext reads specially in a text.
String _escape(String text) =>
    text.replaceAll(':', '\\:').replaceAll("'", '').replaceAll('%', '%%');

/// Runs FFmpeg to make [name] in the media folder, unless it exists.
Future<void> _ffmpegOnce(String name, bool force, List<String> args) async {
  final out = p.join(_mediaDir, name);
  if (!force && File(out).existsSync()) return;
  stdout.writeln('making $name');
  final result = await Process.run(_ffmpeg, [
    '-y',
    '-hide_banner',
    '-loglevel',
    'error',
    ...args,
    out,
  ]);
  if (result.exitCode != 0) {
    // FFmpeg may leave a broken file, which a later run would keep.
    if (File(out).existsSync()) File(out).deleteSync();
    stderr.writeln(result.stderr);
    throw StateError('FFmpeg failed on $name');
  }
}

/// Clips with subtitles, and their languages.
const _subtitledClips = [
  (1, 'en'),
  (1, 'el'),
  (1, 'fr'),
  (2, 'en'),
  (2, 'el'),
  (3, 'en'),
];

String _srtName(int clip, String lang) =>
    'clip_${clip.toString().padLeft(2, '0')}.$lang.srt';

/// Four timed lines saying which clip and language, one in bold and one in
/// italics, and one long enough to wrap.
String _srt(int clip, String lang) {
  final words = switch (lang) {
    'el' => ('Κλιπ', 'Γραμμή', 'έντονα', 'πλάγια'),
    'fr' => ('Clip', 'Ligne', 'gras', 'italique'),
    _ => ('Clip', 'Line', 'bold', 'italic'),
  };
  final (c, line, bold, italic) = words;
  final lines = [
    '$c $clip ($lang). $line 1.',
    '$line 2, <b>$bold</b> and <i>$italic</i>.',
    '$line 3 is a long line that should wrap onto a second line on most '
        'screens, to check where it breaks.',
    '$line 4\n(two lines)',
  ];
  String time(int s) => '00:00:0$s,000';
  return [
    for (var i = 0; i < lines.length; i++)
      '${i + 1}\n${time(i * 2)} --> ${time(i * 2 + 2)}\n${lines[i]}\n',
  ].join('\n');
}

// ------------------------------------------------------------- building

/// A project under construction: media by file name, nodes on a grid.
class _Builder {
  _Builder(String title, String whatToCheck)
    : doc = ProjectDocument.empty().copyWith(info: ProjectInfo(title: title)) {
    nodes['note'] = CommentNode(
      id: 'note',
      position: const Position(150, -150),
      width: 520,
      text: whatToCheck,
    );
  }

  ProjectDocument doc;
  final nodes = <String, Node>{};
  final edges = <Edge>[];
  final media = <String, MediaAsset>{};

  /// The id of media file [name], added on first use.
  String use(String name, {Map<String, String> subtitles = const {}}) => media
      .putIfAbsent(
        name,
        () => MediaAsset(
          id: 'm${media.length + 1}',
          path: p.join(_mediaDir, name),
          subtitles: subtitles,
        ),
      )
      .id;

  /// Grid position: column [col], row [row].
  static Position at(num col, num row) =>
      Position(450 + 330.0 * col, 250 + 230.0 * row);

  void simple(
    String id,
    String clip,
    Position at, {
    String? name,
    VideoSettingsOverride overrides = const VideoSettingsOverride(),
  }) => nodes[id] = SimpleVideoNode(
    id: id,
    position: at,
    name: name,
    videoId: use(clip),
    overrides: overrides,
  );

  void branched(
    String id,
    String clip,
    Position at,
    List<String> answers, {
    String? name,
    String question = '',
    VideoSettingsOverride overrides = const VideoSettingsOverride(),
  }) => nodes[id] = BranchedVideoNode(
    id: id,
    position: at,
    name: name,
    videoId: use(clip),
    question: question,
    overrides: overrides,
    choices: [
      for (var i = 0; i < answers.length; i++)
        Choice(id: '$id.${i + 1}', text: answers[i]),
    ],
  );

  /// Connects [from]'s [port] (a port key, or a 1-based answer number) to
  /// [to]'s input.
  void link(String from, Object port, String to) => edges.add(
    Edge(
      from: PortRef(nodeId: from, port: port is int ? '$from.$port' : '$port'),
      to: PortRef(nodeId: to, port: PortRef.inputPortKey),
    ),
  );

  ProjectDocument build() => doc.copyWith(
    nodes: {...doc.nodes, ...nodes},
    edges: edges,
    media: [...media.values, ...doc.media],
  );
}

String _c(int n) => _clip(n);

ProjectDocument _branching() {
  final b = _Builder(
    'Sample 1: branching',
    '**Branching.** Every clip shows its number, a timer and a progress bar.\n'
        '- 01 asks 3 answers (question shown, 6 s timer); 3 has no default.\n'
        '- 02 is a 2-answer node that defaults to the *last* answer.\n'
        '- 03 loops back to 01: check that the loop works more than once.\n'
        '- 04 pauses on its end until you pick.\n'
        '- 05, 06 and 07 are endings; 08 is unreachable (not exported).',
  );
  b
    ..branched(
      'q1',
      _c(1),
      _Builder.at(0, 0),
      ['To 02', 'To 03 (loops)', 'To 04'],
      question: 'Where to?',
      overrides: const VideoSettingsOverride(showQuestion: true),
    )
    ..branched(
      'q2',
      _c(2),
      _Builder.at(1, -1),
      ['Ending 05', 'Ending 06 (default)'],
      overrides: const VideoSettingsOverride(
        defaultSelection: DefaultSelectionMethod.last,
      ),
    )
    ..simple('loop', _c(3), _Builder.at(1, 0.2), name: 'Back to 01')
    ..branched(
      'q4',
      _c(4),
      _Builder.at(1, 1.2),
      ['Ending 06', 'Ending 07'],
      overrides: const VideoSettingsOverride(
        pauseOnEnd: true,
        showTimer: false,
      ),
    )
    ..simple('end5', _c(5), _Builder.at(2, -1.5))
    ..simple('end6', _c(6), _Builder.at(2, -0.3))
    ..simple('end7', _c(7), _Builder.at(2, 1.2))
    ..simple('lost', _c(8), _Builder.at(2, 2.4), name: 'Unreachable')
    ..link(kOriginNodeId, kNextPortKey, 'q1')
    ..link('q1', 1, 'q2')
    ..link('q1', 2, 'loop')
    ..link('q1', 3, 'q4')
    ..link('loop', kNextPortKey, 'q1')
    ..link('q2', 1, 'end5')
    ..link('q2', 2, 'end6')
    ..link('q4', 1, 'end6')
    ..link('q4', 2, 'end7');
  return b.build();
}

ProjectDocument _variables() {
  final b = _Builder(
    'Sample 2: variables',
    '**Variables.** *coins* (integer, 0) and *key* (true/false).\n'
        '- 01: take the key or not. 02: earn 5 coins, or 20.\n'
        '- Then: key and 20 coins or more → 10; key only → 11; '
        'otherwise → 12.\n'
        '- Check each path, and that saving and loading in 02 keeps the key.',
  );
  b.doc = b.doc.copyWith(
    variables: const [
      Variable.integer(id: 'coins', name: 'coins'),
      Variable.boolean(id: 'key', name: 'key'),
    ],
  );
  b
    ..branched('take', _c(1), _Builder.at(0, 0), ['Take the key', 'Leave it'])
    ..nodes['setKey'] = ChangeVariableNode(
      id: 'setKey',
      position: _Builder.at(1, -0.6),
      variableId: 'key',
      value: 'true',
    )
    ..branched('earn', _c(2), _Builder.at(2, 0), ['5 coins', '20 coins'])
    ..nodes['add5'] = ChangeVariableNode(
      id: 'add5',
      position: _Builder.at(3, -0.6),
      variableId: 'coins',
      operation: FmvChangeOperation.add,
      value: '5',
    )
    ..nodes['add20'] = ChangeVariableNode(
      id: 'add20',
      position: _Builder.at(3, 0.6),
      variableId: 'coins',
      operation: FmvChangeOperation.add,
      value: '20',
    )
    ..nodes['rich'] = const CompareNode(
      id: 'rich',
      position: Position(450 + 330.0 * 4, 250),
      conditions: [
        LogicCondition(id: 'c1', variableId: 'key', value: 'true'),
        LogicCondition(
          id: 'c2',
          variableId: 'coins',
          comparison: FmvComparison.greaterOrEqual,
          value: '20',
        ),
      ],
    )
    ..nodes['hasKey'] = const CompareNode(
      id: 'hasKey',
      position: Position(450 + 330.0 * 5, 250 + 230.0 * 0.8),
      conditions: [LogicCondition(id: 'c3', variableId: 'key', value: 'true')],
    )
    ..simple('end10', _c(10), _Builder.at(6, -0.6))
    ..simple('end11', _c(11), _Builder.at(6, 0.6))
    ..simple('end12', _c(12), _Builder.at(6, 1.8))
    ..link(kOriginNodeId, kNextPortKey, 'take')
    ..link('take', 1, 'setKey')
    ..link('take', 2, 'earn')
    ..link('setKey', kNextPortKey, 'earn')
    ..link('earn', 1, 'add5')
    ..link('earn', 2, 'add20')
    ..link('add5', kNextPortKey, 'rich')
    ..link('add20', kNextPortKey, 'rich')
    ..link('rich', kTruePortKey, 'end10')
    ..link('rich', kFalsePortKey, 'hasKey')
    ..link('hasKey', kTruePortKey, 'end11')
    ..link('hasKey', kFalsePortKey, 'end12');
  return b.build();
}

ProjectDocument _music() {
  final b = _Builder(
    'Sample 3: music',
    '**Music.** Track A is a 3-note chord, B a 4-note one.\n'
        '- 01 starts A; 02 keeps it going (no restart); 03 crossfades to B '
        '(2 s); 04 fades out to silence; 05 starts A again.\n'
        '- Pause in 02: the music should pause and resume with the video.',
  );
  b.doc = b.doc.copyWith(
    musicTracks: [
      MusicTrack(id: 'ta', name: 'Track A', audioId: b.use('music_a.ogg')),
      MusicTrack(
        id: 'tb',
        name: 'Track B',
        audioId: b.use('music_b.ogg'),
        fadeInMs: 2000,
        fadeOutMs: 2000,
        volume: 0.7,
      ),
    ],
  );
  const music = VideoSettingsOverride.new;
  b
    ..simple(
      'n1',
      _c(1),
      _Builder.at(0, 0),
      overrides: music(musicTrackId: 'ta'),
    )
    ..simple('n2', _c(2), _Builder.at(1, 0), name: 'Keeps A')
    ..simple(
      'n3',
      _c(3),
      _Builder.at(2, 0),
      overrides: music(musicTrackId: 'tb'),
    )
    ..simple(
      'n4',
      _c(4),
      _Builder.at(3, 0),
      overrides: music(musicTrackId: kNoMusicTrack),
    )
    ..simple(
      'n5',
      _c(5),
      _Builder.at(4, 0),
      overrides: music(musicTrackId: 'ta'),
    )
    ..link(kOriginNodeId, kNextPortKey, 'n1')
    ..link('n1', kNextPortKey, 'n2')
    ..link('n2', kNextPortKey, 'n3')
    ..link('n3', kNextPortKey, 'n4')
    ..link('n4', kNextPortKey, 'n5');
  return b.build();
}

ProjectDocument _subtitles() {
  final b = _Builder(
    'Sample 4: subtitles',
    '**Subtitles** in English, Greek and French.\n'
        '- 01 has all three; 02 has English and Greek; 03 English only; '
        '04 none.\n'
        '- Switch the language while 01 plays; pick French and check 02 '
        '(no French) and 03.\n'
        '- Line 2 has bold and italics; line 3 wraps; line 4 has two lines.',
  );
  b.doc = b.doc.copyWith(
    info: b.doc.info.copyWith(languages: const ['en', 'el', 'fr']),
  );
  for (final (n, lang) in _subtitledClips) {
    b.use(_srtName(n, lang));
  }
  for (final n in [1, 2, 3]) {
    b.use(
      _c(n),
      subtitles: {
        for (final (clip, lang) in _subtitledClips)
          if (clip == n) lang: b.use(_srtName(clip, lang)),
      },
    );
  }
  b
    ..simple('s1', _c(1), _Builder.at(0, 0))
    ..simple('s2', _c(2), _Builder.at(1, 0))
    ..simple('s3', _c(3), _Builder.at(2, 0))
    ..simple('s4', _c(4), _Builder.at(3, 0))
    ..link(kOriginNodeId, kNextPortKey, 's1')
    ..link('s1', kNextPortKey, 's2')
    ..link('s2', kNextPortKey, 's3')
    ..link('s3', kNextPortKey, 's4');
  return b.build();
}

ProjectDocument _oddMedia() {
  final b = _Builder(
    'Sample 5: odd media',
    '**Odd files**, one after the other: portrait, 4K, 23.976 and 60 fps, '
        '1 s, 90 s, WebM, HEVC in MKV, a very long name, 21:9, no audio.\n'
        '- Each should start without a gap and fit the screen.\n'
        '- The last one asks a question over the portrait clip, then plays '
        'it with *Fill*.',
  );
  final files = [for (final o in _odd) o.$1, 'no_audio.mp4'];
  for (var i = 0; i < files.length; i++) {
    b.simple('o$i', files[i], _Builder.at(i % 4, (i ~/ 4) * 1.6));
    b.link(i == 0 ? kOriginNodeId : 'o${i - 1}', kNextPortKey, 'o$i');
  }
  b
    ..branched(
      'portrait',
      'portrait_1080x1920.mp4',
      _Builder.at(0, 4.8),
      ['Again, filled', 'Stop'],
      question: 'Portrait video behind the answers',
      overrides: const VideoSettingsOverride(showQuestion: true),
    )
    ..simple(
      'filled',
      'portrait_1080x1920.mp4',
      _Builder.at(1, 4.8),
      overrides: const VideoSettingsOverride(videoFit: VideoFit.fill),
    )
    ..link('o${files.length - 1}', kNextPortKey, 'portrait')
    ..simple('stop', _c(12), _Builder.at(1, 6), name: 'The end')
    ..link('portrait', 1, 'filled')
    ..link('portrait', 2, 'stop');
  return b.build();
}

ProjectDocument _voting() {
  final b = _Builder(
    'Sample 6: audience voting',
    '**Voting.** Play with an audience and join from one or two phones.\n'
        '- 01: four answers; the vote ends when everyone has voted.\n'
        '- 02: two answers; vote one each from two phones for a tie: '
        'the default (first) answer wins.\n'
        '- 03: the clip without answers, then the end.',
  );
  b.doc = b.doc.copyWith(voting: const VotingSettings(enabled: true));
  b
    ..branched(
      'v1',
      _c(1),
      _Builder.at(0, 0),
      ['North', 'South', 'East', 'West'],
      question: 'Which way?',
      overrides: const VideoSettingsOverride(showQuestion: true),
    )
    ..branched('v2', _c(2), _Builder.at(1, 0), ['Tie me', 'Or me'])
    ..simple('end', _c(3), _Builder.at(2, 0))
    ..link(kOriginNodeId, kNextPortKey, 'v1');
  for (var i = 1; i <= 4; i++) {
    b.link('v1', i, 'v2');
  }
  b
    ..link('v2', 1, 'end')
    ..link('v2', 2, 'end');
  return b.build();
}
