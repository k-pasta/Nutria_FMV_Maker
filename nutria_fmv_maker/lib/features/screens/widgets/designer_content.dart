// What the designer shows on its screens: the elements' default texts and
// the sample content (question, answers, variables, fonts) of the preview.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nutria_fmv_maker/core/document/node.dart';
import 'package:nutria_fmv_maker/core/document/project_document.dart';
import 'package:nutria_fmv_maker/core/document/screen.dart';
import 'package:nutria_fmv_maker/core/document/variable.dart';
import 'package:nutria_fmv_maker/features/media_library/providers/media_library_providers.dart';
import 'package:nutria_fmv_maker/features/screens/providers/screens_provider.dart';
import 'package:nutria_fmv_maker/l10n/generated/app_localizations.dart';
import 'package:nutria_fmv_protocol/nutria_fmv_protocol.dart';
import 'package:nutria_fmv_screens/nutria_fmv_screens.dart';

/// What element [kind] says unless it has its own text.
String screenElementLabel(ScreenElementKind kind, AppLocalizations t) =>
    switch (kind) {
      ScreenElementKind.title => t.screenTitle,
      ScreenElementKind.description => t.screenDescription,
      ScreenElementKind.start => t.screenStart,
      ScreenElementKind.load => t.screenLoad,
      ScreenElementKind.settings => t.screenSettings,
      ScreenElementKind.credits => t.screenCredits,
      ScreenElementKind.quit => t.screenQuit,
      ScreenElementKind.question => t.screenQuestion,
      ScreenElementKind.choices => t.screenChoices,
      ScreenElementKind.timer => t.screenTimer,
      ScreenElementKind.resume => t.screenResume,
      ScreenElementKind.save => t.screenSave,
      ScreenElementKind.mainMenu => t.screenMainMenu,
      ScreenElementKind.back => t.screenBack,
      ScreenElementKind.volume => t.screenVolume,
      ScreenElementKind.subtitles => t.screenSubtitles,
      ScreenElementKind.fullScreen => t.screenFullScreen,
      ScreenElementKind.saves => t.screenSaves,
      ScreenElementKind.text => t.screenText,
      ScreenElementKind.image => t.screenImage,
      ScreenElementKind.caption => t.screenCaption,
    };

/// The name of screen [kind].
String screenKindLabel(ScreenKind kind, AppLocalizations t) => switch (kind) {
  ScreenKind.menu => t.screenKindMenu,
  ScreenKind.choice => t.screenKindChoice,
  ScreenKind.pause => t.screenKindPause,
  ScreenKind.settings => t.screenKindSettings,
  ScreenKind.saves => t.screenKindSaves,
  ScreenKind.subtitles => t.screenKindSubtitles,
  ScreenKind.credits => t.screenKindCredits,
};

/// The name of [screen]: the author's, or its kind's.
String screenLabel(ScreenDesign screen, AppLocalizations t) =>
    screen.name ?? screenKindLabel(screen.kind, t);

/// The texts the Player shows on its own (button names, "On", …), in the
/// editor's language, for drawing screens in the designer.
Map<String, String> screenTexts(AppLocalizations t) => {
  for (final kind in ScreenElementKind.values)
    kind.name: screenElementLabel(kind, t),
  'on': t.screenOn,
  'off': t.screenOff,
  'noSaves': t.screenNoSaves,
};

/// Votes the designer shows on answers, as an audience's might be.
const kSampleVotes = [5, 9, 2, 7, 3, 6, 1, 8, 4, 2, 5, 3, 7, 1, 6, 2];

/// What the designer shows on [screen]: the project's title and
/// description; on answer screens the preview node's question and answers
/// (see [PreviewSetup]) or, without one or where they're empty, samples by
/// [scenario]; sample votes when the story allows voting; sample saves and
/// settings. Elements with nothing to show are
/// still drawn, so they can be placed.
ScreenContent designerContent(
  ProjectDocument doc,
  ScreenDesign screen,
  ChoiceScenario scenario,
  AppLocalizations t, {
  PreviewSetup? setup,
}) {
  final answering = screen.kind == ScreenKind.choice;
  final node = setup?.node;
  final nodeAnswers = [
    for (final c in node?.choices ?? const <Choice>[])
      if (c.text.trim().isNotEmpty) c.text,
  ];
  final nodeQuestion = node != null && setup!.settings.showQuestion
      ? node.question.trim()
      : '';
  final answerCount = nodeAnswers.isNotEmpty
      ? nodeAnswers.length
      : scenario.answers;
  final audience = answering && doc.voting.enabled && scenario.votes;
  return ScreenContent(
    title: doc.info.title,
    description: doc.info.description,
    question: !answering
        ? null
        : nodeQuestion.isNotEmpty
        ? nodeQuestion
        : scenario.question
        ? t.screenSampleQuestion
        : null,
    answers: [
      if (answering)
        if (nodeAnswers.isNotEmpty)
          ...nodeAnswers
        else
          for (var i = 1; i <= scenario.answers; i++)
            scenario.longText
                ? t.screenSampleLongAnswer(i)
                : t.screenSampleAnswer(i),
    ],
    // While an audience votes with time to vote, answers have no timer.
    timeLeft:
        (setup?.settings.showTimer ?? true) &&
            !(audience && doc.voting.waitForVotes)
        ? 0.6
        : null,
    votes: audience ? kSampleVotes.take(answerCount).toList() : null,
    volume: 70,
    subtitles: switch (doc.info.languages.firstOrNull) {
      final code? => fmvLanguageLabel(code),
      null => t.screenOff,
    },
    fullScreen: true,
    saves: [t.screenSampleSave],
    caption: t.screenSampleCaption,
    texts: screenTexts(t),
    showEmpty: true,
    resolve: (text) => fmvInterpolate(text, startingValues(doc)),
  );
}

/// Each variable's starting value, by name: how the designer shows `$name`
/// in texts.
Map<String, Object> startingValues(ProjectDocument doc) => {
  for (final v in doc.variables)
    v.name: switch (v) {
      BoolVariable(:final initial) => initial,
      IntVariable(:final initial) => initial,
      DecimalVariable(:final initial) => initial,
      TextVariable(:final initial) => initial,
    },
};

/// The family each imported font of [doc]'s styles is loaded under (while
/// one is still loading, it's missing and the text uses the built-in font).
Map<String, String> loadedFonts(WidgetRef ref, ProjectDocument doc) {
  final fonts = <String, String>{};
  for (final style in doc.styles) {
    final path = doc.mediaById(style.fontId)?.path;
    if (path == null) continue;
    final family = ref.watch(mediaFontFamilyProvider(path)).value;
    if (family != null) fonts[path] = family;
  }
  return fonts;
}
