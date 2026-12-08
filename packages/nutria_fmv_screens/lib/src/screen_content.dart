// What a screen shows besides its design: the default texts, and the
// story's content and state (question, answers, timer, picks, values).

import 'package:flutter/widgets.dart';
import 'package:nutria_fmv_protocol/nutria_fmv_protocol.dart';

/// Texts of elements that have none of their own, and of values (in
/// English; the Maker passes its own language's).
const kScreenTexts = {
  'start': 'Start',
  'load': 'Load',
  'save': 'Save',
  'settings': 'Settings',
  'credits': 'Credits',
  'quit': 'Quit',
  'resume': 'Resume',
  'mainMenu': 'Main Menu',
  'back': 'Back',
  'volume': 'Volume',
  'subtitles': 'Subtitles',
  'fullScreen': 'Full Screen',
  'on': 'On',
  'off': 'Off',
  'noSaves': 'No saved games',
  'text': 'Text',
  'image': 'Image',
  'caption': 'Subtitles',
};

/// The element kinds that are buttons.
const kScreenButtonKinds = {
  'start',
  'load',
  'save',
  'settings',
  'credits',
  'quit',
  'resume',
  'mainMenu',
  'back',
};

/// Narrowest an answer gets in the horizontal layout before the answers
/// wrap onto another row, as a fraction of the screen width.
const kMinAnswerWidth = 0.14;

/// The most of the screen a block of answers may take; bigger blocks are
/// scaled down to fit, so any number of answers stays on the screen.
const kMaxAnswerBlock = 0.96;

/// [text] with `**bold**` and `*italic*` shown as such (the markers are
/// left out).
TextSpan markdownSpan(String text, TextStyle style) => TextSpan(
  style: style,
  children: [
    for (final run in parseInlineMarkdown(text))
      if (!run.isMarker)
        TextSpan(
          text: run.text,
          style: TextStyle(
            fontWeight: run.bold ? FontWeight.bold : null,
            fontStyle: run.italic ? FontStyle.italic : null,
          ),
        ),
  ],
);

/// What the elements of a screen show and do.
class ScreenContent {
  const ScreenContent({
    this.title,
    this.description,
    this.question,
    this.answers = const [],
    this.picked,
    this.pickedByDefault = false,
    this.focused,
    this.pressed,
    this.onFocus,
    this.timeLeft,
    this.onButton,
    this.onAnswer,
    this.disabled = const {},
    this.texts = kScreenTexts,
    this.volume,
    this.onVolume,
    this.subtitles,
    this.onSubtitles,
    this.fullScreen,
    this.onFullScreen,
    this.saves = const [],
    this.onSaveSlot,
    this.showEmpty = false,
    this.caption,
    this.resolve,
    this.votes,
    this.votable,
  });

  final String? title;
  final String? description;
  final String? question;
  final List<String> answers;

  /// The answer picked, drawn highlighted.
  final int? picked;

  /// Whether [picked] was taken for the viewer when time ran out (drawn
  /// blinking, so it shows the story chose).
  final bool pickedByDefault;

  /// The answer highlighted by the keys or a gamepad (see `ChoiceInput`).
  final int? focused;

  /// The answer held down by a key or button.
  final int? pressed;

  /// The mouse hovers answer [index]: it becomes the highlighted one (and
  /// stays so when the mouse leaves), the same as stepping to it with the
  /// keys. `null`: answers light up only while hovered.
  final ValueChanged<int>? onFocus;

  /// For the timer: how much of the choosing time is left (1 to 0), or
  /// `null` to hide it.
  final double? timeLeft;

  /// The audience's votes, one count per answer, drawn as a bar under each;
  /// `null` when nobody votes.
  final List<int>? votes;

  /// The answers that can still be picked (a tied vote the person at the
  /// computer settles); the others are dimmed. `null`: all of them.
  final Set<int>? votable;

  /// The share of the votes answer [index] has (0 to 1), or `null` when
  /// nobody votes.
  double? voteShare(int index) {
    final votes = this.votes;
    if (votes == null || index >= votes.length) return null;
    final total = votes.fold(0, (a, b) => a + b);
    return total == 0 ? 0 : votes[index] / total;
  }

  /// A button element ("start", "quit", …) was clicked.
  final void Function(String kind)? onButton;

  /// Answer [index] was clicked.
  final void Function(int index)? onAnswer;

  /// Button kinds shown dimmed and not clickable (e.g. "load" without a
  /// saved game).
  final Set<String> disabled;

  /// Default texts by element kind (see [kScreenTexts]).
  final Map<String, String> texts;

  /// The settings screen: volume (0 to 100) and its change.
  final double? volume;
  final ValueChanged<double>? onVolume;

  /// The settings screen: the subtitle language's name, and stepping it
  /// (-1 or 1).
  final String? subtitles;
  final ValueChanged<int>? onSubtitles;

  /// The settings screen: whether the window fills the screen.
  final bool? fullScreen;
  final VoidCallback? onFullScreen;

  /// The saves screen: one label per saved game, and picking one.
  final List<String> saves;
  final ValueChanged<int>? onSaveSlot;

  /// Fills in what the author's texts refer to (the story's variables,
  /// `$name`, see `fmvInterpolate`), or `null` to show them as written.
  final String Function(String text)? resolve;

  /// [text] as shown: with [resolve] applied.
  String show(String text) => resolve?.call(text) ?? text;

  /// This content with [resolve] filling in the author's texts.
  ScreenContent withResolve(String Function(String text) resolve) =>
      ScreenContent(
        title: title,
        description: description,
        question: question,
        answers: answers,
        picked: picked,
        pickedByDefault: pickedByDefault,
        focused: focused,
        pressed: pressed,
        onFocus: onFocus,
        timeLeft: timeLeft,
        onButton: onButton,
        onAnswer: onAnswer,
        disabled: disabled,
        texts: texts,
        volume: volume,
        onVolume: onVolume,
        subtitles: subtitles,
        onSubtitles: onSubtitles,
        fullScreen: fullScreen,
        onFullScreen: onFullScreen,
        saves: saves,
        onSaveSlot: onSaveSlot,
        showEmpty: showEmpty,
        caption: caption,
        resolve: resolve,
        votes: votes,
        votable: votable,
      );

  /// The subtitle shown now (the "caption" element), or `null` for none.
  final String? caption;

  /// For the designer: elements with nothing to show (no question, no
  /// timer, …) are drawn anyway, with their name, so they can be placed.
  final bool showEmpty;

  String text(String key) => texts[key] ?? kScreenTexts[key] ?? key;
}
