// Reads and writes the .nfmv project save format (JSON, versioned).
import 'dart:convert';

import 'package:nutria_fmv_maker/core/document/node.dart';
import 'package:nutria_fmv_maker/core/document/project_document.dart';
import 'package:nutria_fmv_maker/core/graph/condition_rows.dart';
import 'package:nutria_fmv_maker/core/graph/screen_ops.dart';
import 'package:path/path.dart' as p;

/// Thrown when a `.nfmv` file can't be turned into a [ProjectDocument].
class NfmvFormatException implements Exception {
  const NfmvFormatException(this.reason, {this.foundVersion});

  /// Why decoding failed (for logs and user-facing notifications).
  final NfmvReason reason;

  /// The `formatVersion` found in the file, when relevant.
  final int? foundVersion;

  @override
  String toString() => 'NfmvFormatException($reason, version: $foundVersion)';
}

/// Machine-readable reasons a `.nfmv` file was rejected.
enum NfmvReason {
  /// Not JSON, or not the expected shape.
  invalidData,

  /// Written by an older Nutria FMV Maker (before format versioning).
  unsupportedOldVersion,

  /// Written by a newer Nutria FMV Maker than this one.
  unsupportedNewVersion,
}

/// Converts between [ProjectDocument] and `.nfmv` text.
///
/// Video paths are stored twice: absolute, and relative to the project file.
/// On load the relative path wins when that file exists, so a project folder
/// can be moved or copied to another machine together with its videos.
abstract final class NfmvCodec {
  /// Encodes [document]. Pass [projectDir] (the folder the `.nfmv` is saved
  /// in) to also store project-relative video paths.
  static String encode(ProjectDocument document, {String? projectDir}) {
    final json = document.toJson();
    json['media'] = [
      for (final video in document.media)
        {
          ...video.toJson(),
          if (projectDir != null)
            'relativePath': _portable(p.relative(video.path, from: projectDir)),
        },
    ];
    return const JsonEncoder.withIndent('  ').convert(json);
  }

  /// [relative] with `/` between folders, which every system reads. A path
  /// that can't be relative (another drive, on Windows) stays as it is.
  static String _portable(String relative) =>
      p.isAbsolute(relative) ? relative : p.url.joinAll(p.split(relative));

  /// Decodes `.nfmv` [source]. [fileExists] is used to pick between the
  /// stored relative and absolute video paths; it is injected so this stays
  /// free of file-system access.
  ///
  /// Throws [NfmvFormatException] if the file isn't a supported `.nfmv`.
  static ProjectDocument decode(
    String source, {
    String? projectDir,
    bool Function(String path)? fileExists,
  }) {
    final Object? decoded;
    try {
      decoded = jsonDecode(source);
    } on FormatException {
      throw const NfmvFormatException(NfmvReason.invalidData);
    }
    if (decoded is! Map<String, dynamic>) {
      throw const NfmvFormatException(NfmvReason.invalidData);
    }

    final version = decoded['formatVersion'];
    if (version == null) {
      throw const NfmvFormatException(NfmvReason.unsupportedOldVersion);
    }
    if (version is! int) {
      throw const NfmvFormatException(NfmvReason.invalidData);
    }
    if (version > kNfmvFormatVersion) {
      throw NfmvFormatException(
        NfmvReason.unsupportedNewVersion,
        foundVersion: version,
      );
    }
    var upgraded = decoded;
    if (version < 2) upgraded = _v1ToV2(upgraded);
    if (version < 3) upgraded = _v2ToV3(upgraded);
    if (version < 4) upgraded = _v3ToV4(upgraded);
    if (version < 5) upgraded = _v4ToV5(upgraded);
    if (version < 6) upgraded = _v5ToV6(upgraded);
    if (version < 7) upgraded = _v6ToV7(upgraded);
    if (version < 8) upgraded = _v7ToV8(upgraded);
    if (version < 9) upgraded = _v8ToV9(upgraded);
    if (version < 10) upgraded = _v9ToV10(upgraded);

    ProjectDocument document;
    try {
      document = ProjectDocument.fromJson(upgraded);
    } catch (_) {
      throw NfmvFormatException(NfmvReason.invalidData, foundVersion: version);
    }
    // Every project needs exactly one origin node to start from.
    if (document.nodes.values.whereType<OriginNode>().length != 1) {
      throw NfmvFormatException(NfmvReason.invalidData, foundVersion: version);
    }
    // And the screens every project has, with their required elements.
    document = document.withRequiredScreens();

    if (projectDir == null || fileExists == null) return document;
    final rawVideos = (upgraded['media'] as List?) ?? const [];
    return document.copyWith(
      media: [
        for (final (index, video) in document.media.indexed)
          video.copyWith(
            path: _resolvePath(
              absolute: video.path,
              relative: index < rawVideos.length
                  ? (rawVideos[index] as Map)['relativePath'] as String?
                  : null,
              projectDir: projectDir,
              fileExists: fileExists,
            ),
          ),
      ],
    );
  }

  /// Version 1 called the imported files "videos" (it had no other kinds).
  static Map<String, dynamic> _v1ToV2(Map<String, dynamic> json) => {
    for (final MapEntry(:key, :value) in json.entries)
      key == 'videos' ? 'media' : key: value,
    'formatVersion': 2,
  };

  /// Version 2 linked one subtitle file to a video (`subtitleId`); version
  /// 3 links one per language (`subtitles`), where `''` is "no language".
  static Map<String, dynamic> _v2ToV3(Map<String, dynamic> json) => {
    ...json,
    'media': [
      for (final asset in (json['media'] as List?) ?? const [])
        if (asset is Map<String, dynamic>)
          {
            for (final MapEntry(:key, :value) in asset.entries)
              if (key != 'subtitleId') key: value,
            if (asset['subtitleId'] case final String id) 'subtitles': {'': id},
          }
        else
          asset,
    ],
    'formatVersion': 3,
  };

  /// Version 3 kept a branched node's pause music on the node
  /// (`pauseMusicId`, `pauseMusicFadeOutMs`); version 4 makes it a setting,
  /// so it moves into the node's overrides.
  static Map<String, dynamic> _v3ToV4(Map<String, dynamic> json) {
    final nodes = json['nodes'];
    if (nodes is! Map<String, dynamic>) return {...json, 'formatVersion': 4};
    Object? upgrade(Object? node) {
      if (node is! Map<String, dynamic> ||
          node['type'] != 'branchedVideo' ||
          node['pauseMusicId'] is! String) {
        return node;
      }
      final overrides = node['overrides'];
      return <String, dynamic>{
        for (final MapEntry(:key, :value) in node.entries)
          if (key != 'pauseMusicId' && key != 'pauseMusicFadeOutMs') key: value,
        'overrides': <String, dynamic>{
          if (overrides is Map<String, dynamic>) ...overrides,
          'pauseMusicId': node['pauseMusicId'],
          'pauseMusicFadeOutMs': node['pauseMusicFadeOutMs'] ?? 1000,
        },
      };
    }

    return {
      ...json,
      'nodes': <String, dynamic>{
        for (final MapEntry(:key, :value) in nodes.entries) key: upgrade(value),
      },
      'formatVersion': 4,
    };
  }

  /// Version 4 had three screens (`menuScreen`, `choiceScreen`,
  /// `pauseScreen`); version 5 has a list of them, with ids, kinds and
  /// names. A screen never designed is left out: it gets its default
  /// layout instead of staying empty.
  static Map<String, dynamic> _v4ToV5(Map<String, dynamic> json) => {
    for (final MapEntry(:key, :value) in json.entries)
      if (key != 'menuScreen' && key != 'choiceScreen' && key != 'pauseScreen')
        key: value,
    'screens': [
      for (final (key, kind) in const [
        ('menuScreen', 'menu'),
        ('choiceScreen', 'choice'),
        ('pauseScreen', 'pause'),
      ])
        if (json[key] case final Map<String, dynamic> screen
            when ((screen['elements'] as List?)?.isNotEmpty ?? false) ||
                screen['backgroundId'] != null)
          <String, dynamic>{...screen, 'id': kind, 'kind': kind},
    ],
    'formatVersion': 5,
  };

  /// Version 5 had separate screens for answers over a video that waits
  /// (`endChoice`, with their own `endChoiceScreenId` setting), and kept a
  /// node's music and question on the node. Version 6 has one kind of
  /// answer screen, and makes music and showing the question settings.
  static Map<String, dynamic> _v5ToV6(Map<String, dynamic> json) {
    // Settings that waited at the end used the end screen: keep it.
    Map<String, dynamic> settings(Object? value, {bool? waits}) {
      if (value is! Map<String, dynamic>) return const {};
      final end = value['endChoiceScreenId'];
      return {
        for (final MapEntry(:key, :value) in value.entries)
          if (key != 'endChoiceScreenId') key: value,
        if (end is String && (value['pauseOnEnd'] ?? waits) == true)
          'choiceScreenId': end,
      };
    }

    final project = settings(json['settings']);
    final projectWaits = project['pauseOnEnd'] == true;
    Object? node(Object? value) {
      if (value is! Map<String, dynamic>) return value;
      final type = value['type'];
      if (type != 'simpleVideo' && type != 'branchedVideo') return value;
      final overrides = settings(value['overrides'], waits: projectWaits);
      final question = value['question'];
      return <String, dynamic>{
        for (final MapEntry(:key, :value) in value.entries)
          if (key != 'music' && key != 'overrides' && key != 'question')
            key: value,
        if (type == 'branchedVideo') 'question': question ?? '',
        'overrides': <String, dynamic>{
          ...overrides,
          if (value['music'] case final Map<String, dynamic> music)
            'music': music,
          if (type == 'branchedVideo' && question is String)
            'showQuestion': true,
        },
      };
    }

    final nodes = json['nodes'];
    final colors = json['colorDefaults'];
    return {
      ...json,
      if (json['settings'] != null) 'settings': project,
      if (colors is Map<String, dynamic>)
        'colorDefaults': {
          for (final MapEntry(:key, :value) in colors.entries)
            key: settings(value),
        },
      if (nodes is Map<String, dynamic>)
        'nodes': <String, dynamic>{
          for (final MapEntry(:key, :value) in nodes.entries) key: node(value),
        },
      'screens': [
        for (final screen in (json['screens'] as List?) ?? const [])
          if (screen is Map<String, dynamic> && screen['kind'] == 'endChoice')
            {
              ...screen,
              'kind': 'choice',
              'name': screen['name'] ?? 'Pause Choice Screen',
            }
          else
            screen,
      ],
      'formatVersion': 6,
    };
  }

  /// Version 6 gave answer screens one effect (`effect`); version 7 a stack
  /// of them (`effects`).
  static Map<String, dynamic> _v6ToV7(Map<String, dynamic> json) => {
    ...json,
    'screens': [
      for (final screen in (json['screens'] as List?) ?? const [])
        if (screen is Map<String, dynamic>)
          <String, dynamic>{
            for (final MapEntry(:key, :value) in screen.entries)
              if (key != 'effect') key: value,
            if (screen['effect'] case final String type when type != 'none')
              'effects': [
                {'id': '${screen['id']}-effect', 'type': type},
              ],
          }
        else
          screen,
    ],
    'formatVersion': 7,
  };

  /// Version 7 gave each video node (or its defaults) its own music cue,
  /// branched nodes pause music, and the origin the menus' music. Version 8
  /// has background music tracks that nodes pick, and screens with their own
  /// music:
  /// - each different cue becomes a track (when it ended, and whether it
  ///   paused with the video, are gone: tracks play until a node changes
  ///   them);
  /// - a node's own "no music" becomes "none";
  /// - the defaults' pause music goes to the answer screens (pause music a
  ///   node or color set for itself is dropped), the menu music to the main
  ///   menu and the pause menu music to the pause menu.
  static Map<String, dynamic> _v7ToV8(Map<String, dynamic> json) {
    final tracks = <String, Map<String, dynamic>>{};
    final media = [
      for (final m in (json['media'] as List?) ?? const [])
        if (m is Map<String, dynamic>) m,
    ];
    String nameOf(String audioId) {
      final path = media
          .where((m) => m['id'] == audioId)
          .map((m) => m['path'])
          .whereType<String>()
          .firstOrNull;
      if (path == null) return 'Track ${tracks.length + 1}';
      final file = path.split(RegExp(r'[\\/]')).last;
      final dot = file.lastIndexOf('.');
      return dot > 0 ? file.substring(0, dot) : file;
    }

    /// The track for [cue], made the first time it's met.
    String trackFor(Map<String, dynamic> cue) {
      final audioId = cue['audioId'] as String;
      final loop = cue['loop'] == true;
      final fadeOut = cue['fadeOutMs'] is int ? cue['fadeOutMs'] as int : 1000;
      final key = '$audioId|$loop|$fadeOut';
      return (tracks[key] ??= {
            'id': 'track-${tracks.length + 1}',
            'name': nameOf(audioId),
            'audioId': audioId,
            'loop': loop,
            'fadeInMs': 0,
            'fadeOutMs': fadeOut,
          })['id']
          as String;
    }

    /// Settings (or overrides, [isOverride]) without the old music keys;
    /// the cue as a track.
    Map<String, dynamic> settings(
      Map<String, dynamic> map, {
      required bool isOverride,
    }) {
      final out = <String, dynamic>{
        for (final MapEntry(:key, :value) in map.entries)
          if (key != 'music' &&
              key != 'pauseMusicId' &&
              key != 'pauseMusicFadeOutMs')
            key: value,
      };
      final cue = map['music'];
      if (cue is Map<String, dynamic>) {
        final audioId = cue['audioId'];
        if (audioId is String && audioId.isNotEmpty) {
          out['musicTrackId'] = trackFor(cue);
        } else if (isOverride) {
          out['musicTrackId'] = 'none';
        }
      }
      return out;
    }

    final projectSettings = json['settings'] is Map<String, dynamic>
        ? json['settings'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final pauseMusicId = projectSettings['pauseMusicId'];
    final pauseFade = projectSettings['pauseMusicFadeOutMs'];
    String? menuMusic;
    String? pauseMenuMusic;
    final nodes = <String, dynamic>{};
    for (final MapEntry(:key, :value)
        in ((json['nodes'] as Map<String, dynamic>?) ?? const {}).entries) {
      if (value is! Map<String, dynamic>) {
        nodes[key] = value;
        continue;
      }
      if (value['type'] == 'origin') {
        menuMusic = value['menuMusicId'] as String?;
        pauseMenuMusic = value['pauseMenuMusicId'] as String?;
      }
      nodes[key] = {
        for (final MapEntry(key: k, value: v) in value.entries)
          if (k != 'menuMusicId' && k != 'pauseMenuMusicId')
            k: k == 'overrides' && v is Map<String, dynamic>
                ? settings(v, isOverride: true)
                : v,
      };
    }
    Map<String, dynamic>? music(Object? audioId, {Object? fadeOut}) =>
        audioId is String && audioId.isNotEmpty
        ? {'audioId': audioId, if (fadeOut is int) 'fadeOutMs': fadeOut}
        : null;
    final screens = [
      for (final screen in (json['screens'] as List?) ?? const [])
        if (screen is Map<String, dynamic>)
          {
            ...screen,
            'music': ?switch (screen['kind']) {
              'menu' => music(menuMusic),
              'pause' => music(pauseMenuMusic),
              'choice' => music(pauseMusicId, fadeOut: pauseFade),
              _ => null,
            },
          }
        else
          screen,
    ];
    return {
      ...json,
      'settings': settings(projectSettings, isOverride: false),
      if (json['colorDefaults'] case final Map<String, dynamic> defaults)
        'colorDefaults': {
          for (final MapEntry(:key, :value) in defaults.entries)
            key: value is Map<String, dynamic>
                ? settings(value, isOverride: false)
                : value,
        },
      'nodes': nodes,
      'screens': screens,
      'musicTracks': tracks.values.toList(),
      'formatVersion': 8,
    };
  }

  /// Version 9 has one number type, and compare nodes hold one expression:
  /// whole numbers and decimals become numbers, and a node's condition
  /// rows become `coins ≥ 3 and has_key = true` (text values in quotes).
  /// A node that used an expression keeps it, edited as text.
  static Map<String, dynamic> _v8ToV9(Map<String, dynamic> json) {
    final variables = [
      for (final v in (json['variables'] as List?) ?? const [])
        if (v is Map<String, dynamic>)
          v['type'] == 'integer' || v['type'] == 'decimal'
              ? {...v, 'type': 'number'}
              : v
        else
          v,
    ];
    final byId = {
      for (final v in variables)
        if (v is Map<String, dynamic> && v['id'] is String) v['id']: v,
    };
    const signs = {
      'equal': '=',
      'notEqual': '≠',
      'less': '<',
      'lessOrEqual': '≤',
      'greater': '>',
      'greaterOrEqual': '≥',
    };
    String rowOf(Map<String, dynamic> condition) {
      final variable = byId[condition['variableId']];
      final name = variable?['name'] as String? ?? '';
      var value = condition['value'] as String? ?? '';
      if (variable?['type'] == 'string') {
        value = quoteConditionText(value);
      } else if (variable?['type'] == 'boolean' && value.trim().isEmpty) {
        // An untouched true/false button showed True.
        value = 'true';
      }
      final sign = signs[condition['comparison']] ?? '=';
      return [name, sign, value].where((s) => s.isNotEmpty).join(' ');
    }

    final nodes = <String, dynamic>{};
    for (final MapEntry(:key, :value)
        in ((json['nodes'] as Map<String, dynamic>?) ?? const {}).entries) {
      if (value is! Map<String, dynamic> || value['type'] != 'compare') {
        nodes[key] = value;
        continue;
      }
      final expression = value['expression'];
      final rows = [
        for (final c in (value['conditions'] as List?) ?? const [])
          if (c is Map<String, dynamic>) rowOf(c),
      ];
      nodes[key] = {
        for (final MapEntry(key: k, value: v) in value.entries)
          if (k != 'conditions' && k != 'matchAny') k: v,
        if (expression is String)
          'asText': true
        else
          'expression': rows.length == 1 && rows.single == '='
              ? ''
              : rows.join(value['matchAny'] == true ? ' or ' : ' and '),
      };
    }
    return {
      ...json,
      'variables': variables,
      'nodes': nodes,
      'formatVersion': 9,
    };
  }

  /// Version 9 to 10: a compare node has a mode with its own content. One
  /// that showed rows (not `asText`) and still reads as rows becomes Simple
  /// rows (by variable id); any other becomes Script.
  static Map<String, dynamic> _v9ToV10(Map<String, dynamic> json) {
    final idsByName = {
      for (final v in (json['variables'] as List?) ?? const [])
        if (v is Map<String, dynamic> &&
            v['name'] is String &&
            v['id'] is String)
          v['name'] as String: v['id'] as String,
    };
    final nodes = <String, dynamic>{};
    for (final MapEntry(:key, :value)
        in ((json['nodes'] as Map<String, dynamic>?) ?? const {}).entries) {
      if (value is! Map<String, dynamic> || value['type'] != 'compare') {
        nodes[key] = value;
        continue;
      }
      final expression = value['expression'] as String? ?? '';
      final rows = value['asText'] == true
          ? null
          : compareRowsFrom(expression, idsByName);
      nodes[key] = {
        for (final MapEntry(key: k, value: v) in value.entries)
          if (k != 'asText' && k != 'expression') k: v,
        if (rows == null) ...{
          'mode': CompareMode.script.name,
          'expression': expression,
        } else ...{
          'mode': CompareMode.simple.name,
          'rows': [for (final r in rows.rows) r.toJson()],
          'matchAny': rows.any,
        },
      };
    }
    return {...json, 'nodes': nodes, 'formatVersion': 10};
  }

  static String _resolvePath({
    required String absolute,
    required String? relative,
    required String projectDir,
    required bool Function(String path) fileExists,
  }) {
    if (relative != null) {
      // Projects saved on Windows before 0.4 wrote `\` between folders.
      final candidate = p.normalize(
        p.isAbsolute(relative)
            ? relative
            : p.joinAll([projectDir, ...relative.split(RegExp(r'[\\/]'))]),
      );
      if (fileExists(candidate)) return candidate;
    }
    return absolute;
  }
}
