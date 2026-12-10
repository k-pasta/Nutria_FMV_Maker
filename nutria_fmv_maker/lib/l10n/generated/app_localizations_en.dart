// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get boardImportedMedia => 'Imported Media';

  @override
  String get libraryLargeThumbnails => 'Large Thumbnails';

  @override
  String get libraryThumbnails => 'Medium Thumbnails';

  @override
  String get librarySmallThumbnails => 'Small Thumbnails';

  @override
  String get libraryListWithThumbnails => 'List with Thumbnails';

  @override
  String get libraryList => 'List';

  @override
  String get librarySortDateAdded => 'Sort by Date Added';

  @override
  String get librarySortName => 'Sort by Name';

  @override
  String get librarySortType => 'Sort by Type';

  @override
  String get libraryGroupNone => 'Don’t Group';

  @override
  String get libraryGroupKind => 'Group by Kind';

  @override
  String get libraryGroupFileType => 'Group by File Type';

  @override
  String get fileLocateMissing => 'Locate Missing Files…';

  @override
  String get fileImportTwine => 'Import a Twine Story… (Beta)';

  @override
  String get twineNotImported => 'Not imported (check these):';

  @override
  String twineMissingPassage(String passage) {
    return 'A link to “$passage”, a passage the story doesn’t have';
  }

  @override
  String get notifyTwineNotAStory =>
      'This file isn’t a Twine story (Twee, or HTML published by Twine).';

  @override
  String notifyTwineImported(int count) {
    return 'Imported $count passages.';
  }

  @override
  String notifyTwineImportedNotes(int count, int notes) {
    return 'Imported $count passages; $notes things weren’t understood (see the comments on the nodes).';
  }

  @override
  String get mediaFindMissing => 'Find Missing File…';

  @override
  String get mediaReplace => 'Replace…';

  @override
  String tooltipMissingFile(String path) {
    return 'Not found: $path';
  }

  @override
  String get missingFilesTitle => 'Missing Files';

  @override
  String get missingFilesMessage =>
      'These files can’t be found. They may have been moved or renamed.';

  @override
  String get missingFilesNone => 'Every file was found.';

  @override
  String get missingFilesLocate => 'Look in a Folder…';

  @override
  String notifyLocatedFiles(int found, int total) {
    return 'Found $found of $total missing files';
  }

  @override
  String get notifyNoMissingFiles => 'No files are missing';

  @override
  String notifyFileNameDiffers(String name) {
    return 'The chosen file has another name: $name';
  }

  @override
  String get mediaUnlinkSubtitles => 'Unlink Subtitles';

  @override
  String tooltipHasSubtitles(String name) {
    return 'Subtitles: $name';
  }

  @override
  String notifySubtitlesLonger(String time) {
    return 'The subtitles go on $time longer than the video';
  }

  @override
  String previewLinkedTo(String name) {
    return 'Linked to $name';
  }

  @override
  String get previewUnreadable => 'This file can’t be read.';

  @override
  String get previewNoCues => 'No subtitles were found in this file.';

  @override
  String get previewFontSample => 'The quick brown fox jumps over the lazy dog';

  @override
  String get prefAutoLinkSubtitles => 'Link Subtitles by Name';

  @override
  String get mediaKindVideo => 'Videos';

  @override
  String get mediaKindAudio => 'Audio';

  @override
  String get mediaKindImage => 'Images';

  @override
  String get mediaKindSubtitle => 'Subtitles';

  @override
  String get mediaKindFont => 'Fonts';

  @override
  String get boardPreferences => 'Preferences';

  @override
  String get boardProjectSettings => 'Defaults';

  @override
  String get boardProject => 'Project';

  @override
  String get projectInformation => 'Information';

  @override
  String get projectLanguages => 'Languages';

  @override
  String get projectAddLanguage => 'Add a Language…';

  @override
  String get projectMainLanguage => 'Main';

  @override
  String get projectMakeMain => 'Make Main Language';

  @override
  String get projectRemoveLanguage => 'Remove this language';

  @override
  String get projectLanguagesNote =>
      'The first is the main language. With more than one, linking subtitles asks which language they are in.';

  @override
  String get projectIcon => 'Game Icon';

  @override
  String get projectIconNone => 'Nutria\'s icon';

  @override
  String get projectIconNote =>
      'The icon of the story exported as a game. Square images look best.';

  @override
  String get projectVoting => 'Audience voting';

  @override
  String get votingAllow => 'Allow voting from phones';

  @override
  String get votingNote =>
      'The Player opens a room on the internet; the audience joins with a code or a QR code and votes on the answers from their phones. The host is whoever runs the story on the computer.';

  @override
  String get votingWait => 'Give time to vote';

  @override
  String get votingWaitNote =>
      'No timers: each video with answers waits at its end until the answer is decided.';

  @override
  String get votingDecision => 'Decided';

  @override
  String get votingDecisionEveryone => 'When all have voted';

  @override
  String get votingDecisionHost => 'The host picks';

  @override
  String get votingDecisionHostEnds => 'When the host ends it';

  @override
  String get votingDecisionNoteEveryone =>
      'The answer with the most votes is taken once every phone in the room has voted (or when time runs out). The host can still pick one.';

  @override
  String get votingDecisionNoteHost =>
      'The votes are shown on the answers; the host picks the answer.';

  @override
  String get votingDecisionNoteHostEnds =>
      'The host ends each vote (Enter, or the button on screen); the answer with the most votes is taken.';

  @override
  String get votingTies => 'Ties settled by';

  @override
  String get votingTiesAutomatic => 'Default answer';

  @override
  String get votingTiesHost => 'The host';

  @override
  String get votingTiesNote =>
      'A tie (or a vote nobody took part in) goes to the node\'s Default Selection among the tied answers, or the host picks one of them.';

  @override
  String get projectRemoveIcon => 'Use Nutria\'s icon';

  @override
  String get projectOverview => 'Overview';

  @override
  String get projectProblems => 'Problems';

  @override
  String get projectNoProblems =>
      'None in the part of the story the origin reaches.';

  @override
  String get projectNodes => 'Nodes';

  @override
  String projectNodeCounts(int total, int main, int inactive) {
    return '$total ($main in the main branch, $inactive not reached)';
  }

  @override
  String projectWay(String time, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count videos',
      one: '1 video',
    );
    return '$time · $_temp0';
  }

  @override
  String get issueMissingVideo => 'No video';

  @override
  String get issueUnconnectedChoice => 'An answer with text leads nowhere';

  @override
  String get issueInvalidLogic => 'Logic that can\'t run';

  @override
  String get issueSingleChoice => 'Only one answer (Allow No-Brainers is off)';

  @override
  String get nodeUntitled => 'Untitled node';

  @override
  String dialogExportProblems(int count, String list) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count problems',
      one: 'One problem',
    );
    return '$_temp0 in the part of the story the origin reaches:\n$list\n\nExport anyway?';
  }

  @override
  String get dialogExportAnyway => 'Export Anyway';

  @override
  String get exportHow => 'How should the story be exported?';

  @override
  String get exportHelp => 'The ways to export, explained (documentation)';

  @override
  String get exportGameUnavailable => 'Not included in this copy of the Maker';

  @override
  String docsHelpOn(String area) {
    return 'Help: $area';
  }

  @override
  String get docsMenuBar => 'Menu Bar';

  @override
  String get docsStoryGraph => 'Story Graph';

  @override
  String get docsScreenDesigner => 'Screen Designer';

  @override
  String get docsInspector => 'Inspector';

  @override
  String get docsStatusBar => 'Status Bar';

  @override
  String get docsExporting => 'Exporting';

  @override
  String get exportFolder => '.fmv + media';

  @override
  String get exportFolderDetail =>
      'A folder containing the project settings and all used media';

  @override
  String get exportRelative => '.fmv';

  @override
  String get exportRelativeDetail => 'The project settings only';

  @override
  String get exportBundle => '.fmvpack';

  @override
  String get exportBundleDetail =>
      'A single file bundling project settings and media';

  @override
  String get exportGame => '.exe';

  @override
  String get exportGameDetail =>
      'A folder with a standalone player and the media';

  @override
  String get exportGameNoRuntime =>
      'This copy of the Maker doesn\'t include the Player\'s runtime, which games are made from.';

  @override
  String get exportGameZip => 'Pack into a .zip file';

  @override
  String notifyGameExported(String name) {
    return 'Game exported: $name';
  }

  @override
  String get notifyGameBrandFailed =>
      'Game exported, but its icon or name couldn\'t be written into its program';

  @override
  String exportProgress(Object percent) {
    return 'Exporting… $percent%';
  }

  @override
  String notifyExportMissing(Object count) {
    return 'Exported, but $count files weren\'t found and were left out';
  }

  @override
  String get editSelectOutsideMain => 'Select Nodes Outside the Main Branch';

  @override
  String get projectFile => 'File';

  @override
  String get projectFilesUsed => 'Files Used';

  @override
  String projectFilesSize(int count, String size) {
    return '$count · $size';
  }

  @override
  String projectUnreadable(int count) {
    return '$count of the files used can\'t be read, so the size is less than the real one.';
  }

  @override
  String get projectShortest => 'Shortest Way';

  @override
  String get projectLongest => 'Longest Way';

  @override
  String get projectNoEnding => 'No ending';

  @override
  String get projectLoops => 'No limit (loops)';

  @override
  String get projectReading => 'Reading…';

  @override
  String get projectLengthNote =>
      'Ways count the videos from the start to an ending, not the time spent choosing.';

  @override
  String projectUnknownLengths(int count) {
    return '$count videos of unknown length count as 0:00.';
  }

  @override
  String get defaultsFirstColor => 'Color 1 and colors without their own';

  @override
  String defaultsColor(int number) {
    return 'Color $number';
  }

  @override
  String tooltipAddColorDefaults(int number) {
    return 'Add defaults for color $number';
  }

  @override
  String tooltipRemoveColorDefaults(int number) {
    return 'Remove the defaults of color $number';
  }

  @override
  String get variablesEmpty => 'No variables yet. Add one with +.';

  @override
  String get variableDefaultName => 'variable';

  @override
  String get variableName => 'Name';

  @override
  String get variableNameError =>
      'Names must be unique, start with a letter, use only letters, numbers, - and _, and not be a word expressions use (and, or, is…)';

  @override
  String get variableNameRejected =>
      'Variable names start with a letter and use only letters, numbers, - and _';

  @override
  String get variableMin => 'Minimum (empty: no limit)';

  @override
  String get variableMax => 'Maximum (empty: no limit)';

  @override
  String get variableInitialValue => 'Initial value';

  @override
  String get variableTypeBool => 'Bool';

  @override
  String get variableTypeText => 'Text';

  @override
  String get variableTypeNumber => 'Number';

  @override
  String get variableTypeList => 'List';

  @override
  String get variableListItems => 'Items, separated by commas';

  @override
  String get variableInitialText => 'Initial text';

  @override
  String get logicTextHint => 'Text (\$name shows a variable)';

  @override
  String get textVariablesHint =>
      'Type \$name in any text of the story (questions, answers, screen texts) to show a variable\'s value; \$\$ writes a \$.';

  @override
  String get variableType => 'Type';

  @override
  String get variableTrue => 'True';

  @override
  String get variableFalse => 'False';

  @override
  String get tooltipAddVariable => 'Add a variable';

  @override
  String get tooltipDeleteVariable => 'Delete the variable';

  @override
  String get boardVariables => 'Variables';

  @override
  String get contextBranchingVideoNode => 'Branching Video';

  @override
  String get contextChangeVariable => 'Edit Variable';

  @override
  String get contextCompare => 'Compare';

  @override
  String get logicTitleSet => 'Set Variable';

  @override
  String get logicTitleIncrement => 'Increment';

  @override
  String get logicTitleDecrement => 'Decrement';

  @override
  String get logicTitleToggle => 'Toggle';

  @override
  String get logicTitleAbsolute => 'Absolute';

  @override
  String get logicTitleChange => 'Edit Variable';

  @override
  String get logicTitleCompare => 'Compare';

  @override
  String get logicOpSet => 'Set';

  @override
  String get logicOpAdd => 'Add';

  @override
  String get logicOpSubtract => 'Subtract';

  @override
  String get logicOpMultiply => 'Multiply';

  @override
  String get logicOpDivide => 'Divide';

  @override
  String get logicOpPower => 'Power';

  @override
  String get logicOpAbsolute => 'Absolute';

  @override
  String get logicOpToggle => 'Toggle';

  @override
  String get logicOpAnd => 'And';

  @override
  String get logicOpOr => 'Or';

  @override
  String get logicOpXor => 'Either (Xor)';

  @override
  String get logicOpAddItem => 'Add Item';

  @override
  String get logicOpRemoveItem => 'Remove Item';

  @override
  String get logicOpClear => 'Clear';

  @override
  String get logicPickVariable => 'Pick a Variable…';

  @override
  String get logicMissingVariable => 'Deleted Variable';

  @override
  String get logicSearchVariables => 'Search…';

  @override
  String get logicNewValueHint => 'New value…';

  @override
  String get logicByValueHint => 'By value…';

  @override
  String get logicValueHint => 'Value…';

  @override
  String get logicExpressionHint => 'e.g. coins > 3 and has_key';

  @override
  String get logicAddCondition => 'Add a condition';

  @override
  String get logicRemoveCondition => 'Remove this condition';

  @override
  String get logicMatchAll => 'All Must Hold';

  @override
  String get logicMatchAny => 'One Is Enough';

  @override
  String get logicTrue => 'True';

  @override
  String get logicFalse => 'False';

  @override
  String get logicOnlyVariable => 'Only a variable\'s name here';

  @override
  String get logicPlainTextTip =>
      'Plain text: \$name shows a variable. Put text in quotes, or start with a function, to make it an expression.';

  @override
  String get logicOneValue =>
      'One value here: a number, a word, \"a text\" or a variable. For more, use the Script tab.';

  @override
  String get logicModeSimple => 'Simple';

  @override
  String get logicModeScript => 'Script';

  @override
  String get logicModeSimpleTip => 'Rows of variable, sign and value';

  @override
  String get logicModeScriptTip => 'One expression, written freely';

  @override
  String logicProblemUnknownFunction(String name) {
    return 'There is no function called $name.';
  }

  @override
  String logicProblemArguments(String name) {
    return '$name doesn’t take this many values.';
  }

  @override
  String get musicTrack => 'Music';

  @override
  String get boardMusic => 'Music';

  @override
  String get musicKeep => 'Keep what plays';

  @override
  String get musicVolume => 'Volume (%)';

  @override
  String get musicFadeIn => 'Fade in (s)';

  @override
  String get musicScreen => 'Music';

  @override
  String get musicFile => 'File';

  @override
  String get musicTrackName => 'Track name';

  @override
  String get musicTrackDelete =>
      'Delete the track (nodes that played it keep what plays)';

  @override
  String get tooltipAddMusicTrack => 'New music track';

  @override
  String musicTrackDefaultName(Object n) {
    return 'Track $n';
  }

  @override
  String get musicTracksHint =>
      'Background music for the story. Each video node picks a track in its settings (or through its color\'s defaults): the same track as the one playing goes on, another track crossfades, None fades the music out, and Keep lets whatever plays go on. Drop an audio file on a node to make and pick its track.';

  @override
  String get musicEndsWhen => 'Ends When';

  @override
  String get musicEndTrack => 'Track Ends';

  @override
  String get musicEndChoices => 'Choices Appear';

  @override
  String get musicEndVideo => 'Video Ends';

  @override
  String get musicEndLater => 'Other Music Starts';

  @override
  String get musicLoop => 'Loop';

  @override
  String get musicFadeOut => 'Fade Out';

  @override
  String get musicPauseWithVideo => 'Pause With Video';

  @override
  String get musicPause => 'Pause Music';

  @override
  String get musicPauseFadeOut => 'Pause Music Fade Out';

  @override
  String get musicMenu => 'Menu Music';

  @override
  String get musicPauseMenu => 'Pause Menu Music';

  @override
  String get musicRemove => 'Remove this music';

  @override
  String get musicNone => 'None';

  @override
  String get musicNoAudio =>
      'No audio imported yet. Import audio files in Imported Media.';

  @override
  String get musicPlayPreview => 'Play in the Inspector';

  @override
  String get musicLoopNeverEnds =>
      'A looping track never ends by itself: it plays until other music starts.';

  @override
  String get musicDropAsMusic => 'Music With the Video';

  @override
  String get musicDropAsPause => 'Pause Music (While Choosing)';

  @override
  String get viewStoryGraph => 'Story Graph';

  @override
  String get viewScreens => 'Screens';

  @override
  String get screenTitle => 'Title';

  @override
  String get screenDescription => 'Description';

  @override
  String get screenStart => 'Start';

  @override
  String get screenLoad => 'Load';

  @override
  String get screenSettings => 'Settings';

  @override
  String get screenCredits => 'Credits';

  @override
  String get screenQuit => 'Quit';

  @override
  String get screenQuestion => 'Question';

  @override
  String get screenChoices => 'Answers';

  @override
  String get screenTimer => 'Timer';

  @override
  String get screenResume => 'Resume';

  @override
  String get screenSave => 'Save';

  @override
  String get screenMainMenu => 'Main Menu';

  @override
  String get screenKindMenu => 'Main Menu';

  @override
  String get screenKindChoice => 'Choice Screen';

  @override
  String get screenKindPause => 'Pause Menu';

  @override
  String get screenScreens => 'Screens';

  @override
  String get screenStyles => 'Styles';

  @override
  String get screenNewStyle => 'New Style';

  @override
  String screenNewStyleName(int number) {
    return 'Style $number';
  }

  @override
  String screenStyleUses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elements',
      one: '1 element',
      zero: 'unused',
    );
    return '$_temp0';
  }

  @override
  String get screenDeleteStyle => 'Delete this style';

  @override
  String get screenRenameHint => 'Style name';

  @override
  String get screenPresets => 'Layout Presets';

  @override
  String get screenPresetClassicMenu => 'Classic';

  @override
  String get screenPresetCenteredMenu => 'Centered';

  @override
  String get screenPresetSideMenu => 'On the Side';

  @override
  String get screenPresetBottomChoices => 'Answers Below';

  @override
  String get screenPresetSideChoices => 'Answers on the Side';

  @override
  String get screenPresetClassicPause => 'Classic';

  @override
  String get screenPresetCornerPause => 'In the Corner';

  @override
  String screenReplaceLayout(String name) {
    return 'Replace the elements of this screen with the \"$name\" layout? You can undo this.';
  }

  @override
  String get screenReplace => 'Replace';

  @override
  String get screenVideoBehind => 'The video is behind this screen';

  @override
  String get screenPreviewAnswers => 'Answers';

  @override
  String get screenPreviewLong => 'Long Answers';

  @override
  String get screenPreviewQuestion => 'With a Question';

  @override
  String get screenAnswersShort => 'Short';

  @override
  String get screenAnswersLong => 'Long';

  @override
  String get screenWithQuestion => 'Question';

  @override
  String get screenNoQuestion => 'No Question';

  @override
  String get screenWithVotes => 'Votes';

  @override
  String get screenNoVotes => 'No Votes';

  @override
  String screenSampleAnswer(int number) {
    return 'Answer $number';
  }

  @override
  String screenSampleLongAnswer(int number) {
    return 'Answer $number, which goes on long enough to need a second line';
  }

  @override
  String get screenSampleQuestion => 'Which door do you open?';

  @override
  String get screenGap => 'Space Between';

  @override
  String get screenSwitchToDesigner => 'Screen Designer (Ctrl+2)';

  @override
  String get screenSwitchToGraph => 'Story Graph (Ctrl+1)';

  @override
  String get screenDesign => 'Design';

  @override
  String get screenStyleHint =>
      'Click a style in the list to change it, or an element on the screen to change it and its style.';

  @override
  String get screenPickColor => 'Pick a Color';

  @override
  String get screenDropBackground =>
      'Drop an image or a video here for the background';

  @override
  String get screenBackground => 'Background';

  @override
  String get screenNoBackground => 'No Background';

  @override
  String get screenRemoveBackground => 'Remove the background';

  @override
  String get screenRemoveElement => 'Remove this element';

  @override
  String get screenTextHint => 'Own text (else the default)…';

  @override
  String get screenPreviewTextHint => 'Preview text (else the default)…';

  @override
  String get screenWidth => 'Width';

  @override
  String get screenStyle => 'Style';

  @override
  String screenStyleNote(String name) {
    return 'Changes below apply to every element in the $name style.';
  }

  @override
  String get screenTextSize => 'Text Size';

  @override
  String get screenBold => 'Bold';

  @override
  String get screenDefaultFont => 'Default Font';

  @override
  String get screenTextColor => 'Text color';

  @override
  String get screenBackColor => 'Background color';

  @override
  String get screenBackOpacity => 'Background Opacity';

  @override
  String get screenRoundness => 'Roundness';

  @override
  String get screenPadding => 'Padding';

  @override
  String get screenSelectHint =>
      'Click an element on the screen to change it. Drag elements to move them; they snap to the middle and to each other.';

  @override
  String get screenKindEndChoice => 'Pause Choice Screen';

  @override
  String get screenKindSettings => 'Settings Screen';

  @override
  String get screenKindSaves => 'Saved Games Screen';

  @override
  String get screenKindSubtitles => 'Subtitles';

  @override
  String get screenCaption => 'Subtitles';

  @override
  String get screenSampleCaption => 'This is how the *subtitles* look.';

  @override
  String get screenPresetClassicSubtitles => 'At the Bottom';

  @override
  String get screenKindEndChoiceHint =>
      'Shown over the last frame when a video waits for an answer (Pause on End).';

  @override
  String get screenBack => 'Back';

  @override
  String get screenVolume => 'Volume';

  @override
  String get screenSubtitles => 'Subtitles';

  @override
  String get screenFullScreen => 'Full Screen';

  @override
  String get screenSaves => 'Saved Games';

  @override
  String get screenOn => 'On';

  @override
  String get screenOff => 'Off';

  @override
  String get screenNoSaves => 'No saved games';

  @override
  String get screenSampleSave => 'Saved game, today 21:14';

  @override
  String get screenPresetRowChoices => 'Answers in a Row';

  @override
  String get screenPresetSplitChoices => 'Split Screen';

  @override
  String get screenPresetPieChoices => 'Pie';

  @override
  String get screenPresetStackedChoices => 'Stacked Bands';

  @override
  String get screenPresetClassicSettings => 'Classic Settings';

  @override
  String get screenPresetClassicSaves => 'Classic Saved Games';

  @override
  String get screenNewChoiceScreen => 'New Choice Screen';

  @override
  String get screenNewCreditsScreen => 'New Credits Screen';

  @override
  String get screenKindCredits => 'Credits';

  @override
  String get screenPresetClassicCredits => 'Title and Back';

  @override
  String get screenCreditsOpens => 'Opens';

  @override
  String get screenCreditsNothing =>
      'Nothing yet: pick a video or a credits screen';

  @override
  String get issueCreditsUnlinked =>
      'The Credits button opens nothing (link a video or a credits screen)';

  @override
  String get screenNewEndChoiceScreen => 'New Pause Choice Screen';

  @override
  String screenNewScreenName(String kind, int number) {
    return '$kind $number';
  }

  @override
  String get screenRename => 'Rename';

  @override
  String get screenDeleteScreen => 'Delete Screen';

  @override
  String get screenNotUsed => 'not used';

  @override
  String get screenNameHint => 'Screen name';

  @override
  String get screenRequiredElement =>
      'This screen needs it, so it can\'t be removed.';

  @override
  String get screenLayout => 'Layout';

  @override
  String get screenLayoutVertical => 'One under another';

  @override
  String get screenLayoutHorizontal => 'Side by side';

  @override
  String get screenLayoutColumns => 'Full screen, in columns';

  @override
  String get screenLayoutRows => 'Full screen, in bands';

  @override
  String get screenLayoutRadial => 'Full screen, as a pie';

  @override
  String get screenTimerMode => 'Runs Down';

  @override
  String get screenTimerToStart => 'To the left';

  @override
  String get screenTimerToMiddle => 'To the middle';

  @override
  String get screenTimerFromMiddle => 'From the middle';

  @override
  String get screenThickness => 'Thickness';

  @override
  String get screenBarColor => 'Bar colour';

  @override
  String get screenTrackColor => 'Track colour';

  @override
  String get screenBlur => 'Blur';

  @override
  String get screenFont => 'Font';

  @override
  String get screenBuiltInFonts => 'Fonts that come with Nutria FMV';

  @override
  String get screenImportedFonts => 'Imported fonts';

  @override
  String get screenFullScreenPreview => 'Preview in the window (Esc closes it)';

  @override
  String get screenPlayback =>
      'Play the answers as the viewer sees them, from when they appear (pick with the mouse, the arrows and Enter, or 1 to 9)';

  @override
  String get screenStopPlayback => 'Stop playing';

  @override
  String get screenRealFullScreenPreview =>
      'Preview in full screen (Esc closes it)';

  @override
  String get screenBackdropNode => 'Selected node';

  @override
  String get screenPreviewSettings => 'Preview Settings';

  @override
  String get screenPercentNote =>
      'Numbers are percentages of the screen: widths of its width, other sizes of its height.';

  @override
  String get screenText => 'Text';

  @override
  String get screenImage => 'Image';

  @override
  String get screenPicture => 'Image file';

  @override
  String get screenNoPicture => 'None';

  @override
  String get screenBackdrop => 'Behind';

  @override
  String get screenBackdropNone => 'Solid color';

  @override
  String get screenBackdropFrame => 'Video player\'s frame';

  @override
  String get screenBackdropFrameMissing =>
      'open the designer while the video player shows a video';

  @override
  String get screenBackdropNodeMissing =>
      'select a video node on the story graph first';

  @override
  String get screenOverlayNote =>
      'On a choice screen the background goes over the video: an image with see-through parts can frame it.';

  @override
  String get screenFadeIn => 'Fade In (s)';

  @override
  String get screenFadeInNote =>
      'When a video waits for an answer with no time to choose before its end, the fade starts this long before the end.';

  @override
  String get screenFadeOut => 'Fade Out (s)';

  @override
  String get screenEntrance => 'Comes In';

  @override
  String get screenEntranceFade => 'Fading';

  @override
  String get screenEntranceSlideUp => 'Rising';

  @override
  String get screenEntranceZoom => 'Growing';

  @override
  String get screenEffect => 'Effect';

  @override
  String get screenEffects => 'Effects (applied from the top)';

  @override
  String get screenAddEffect => 'Add Effect';

  @override
  String get screenEffectAmount => 'Strength';

  @override
  String get screenEffectToggle => 'Turn on or off';

  @override
  String get screenEffectRemove => 'Remove effect';

  @override
  String get screenEffectNone => 'None';

  @override
  String get screenEffectDarken => 'Darken the video';

  @override
  String get screenEffectBlur => 'Blur the video';

  @override
  String get screenEffectVignette => 'Dark edges';

  @override
  String get screenEffectPulse => 'Answers breathe';

  @override
  String get screenEffectGlitch => 'Glitch';

  @override
  String get screenEffectWiggle => 'Answers wiggle';

  @override
  String get screenEffectThrob => 'Throb';

  @override
  String screenEffectSpeed(Object bpm) {
    return 'Speed: $bpm BPM';
  }

  @override
  String get screenRotation => 'Rotation (°)';

  @override
  String get overrideChoiceScreen => 'Choice Screen';

  @override
  String get overrideEndChoiceScreen => 'Pause Choice Screen';

  @override
  String get logicProblemNoVariable => 'Pick a variable.';

  @override
  String get logicProblemUnknownVariable => 'This variable was deleted.';

  @override
  String get logicProblemWrongOperation =>
      'This doesn’t work on this kind of variable.';

  @override
  String get logicProblemNoConditions => 'Add a condition.';

  @override
  String get logicProblemEmpty =>
      'Enter a value. Without one, nothing changes.';

  @override
  String get logicProblemExpression =>
      'This value can’t be read, or is the wrong kind (number or true/false).';

  @override
  String logicProblemUnknownName(String name) {
    return 'There is no variable called $name.';
  }

  @override
  String get prefAllowNoBrainers => 'Allow No-Brainers';

  @override
  String get prefAllowNoBrainersNote =>
      'Branched nodes may offer a single answer.';

  @override
  String get prefGroupAppearance => 'Appearance';

  @override
  String get prefGroupCanvas => 'Canvas';

  @override
  String get prefGroupStory => 'Story Logic';

  @override
  String get prefGroupMedia => 'Media';

  @override
  String get notifyExportSingleChoice =>
      'Exported, but some questions have a single answer. Allow them with Preferences > Allow No-Brainers.';

  @override
  String get notifyExportLogicIssues =>
      'Some logic nodes have problems; the Player will skip what they do';

  @override
  String get contextSimpleVideoNode => 'Simple Video';

  @override
  String get dialogUnsavedChanges => 'Save the changes to this project?';

  @override
  String get dialogSave => 'Save';

  @override
  String get dialogDontSave => 'Don\'t Save';

  @override
  String get essentialsCancel => 'Cancel';

  @override
  String get editDeleteSelectedNodes => 'Delete Selected Node(s)';

  @override
  String get editDisconnectNodes => 'Disconnect Selected Node(s)';

  @override
  String get editRenameNode => 'Rename Node';

  @override
  String get nodeRename => 'Rename';

  @override
  String get contextComment => 'Comment';

  @override
  String get nodeAddComment => 'Add Comment';

  @override
  String get commentEdit => 'Edit Comment';

  @override
  String get commentDetach => 'Detach from Node';

  @override
  String get commentHint => 'Comment…';

  @override
  String get nodeRenameHint => 'Node name';

  @override
  String get nodeOriginDefaultName => 'Origin Node';

  @override
  String get nodeQuestion => 'Question';

  @override
  String get nodeQuestionHint => 'Question';

  @override
  String get editRedo => 'Redo';

  @override
  String get editCopy => 'Copy';

  @override
  String get editCut => 'Cut';

  @override
  String get windowMinimize => 'Minimize';

  @override
  String get windowMaximize => 'Maximize';

  @override
  String get windowRestore => 'Restore';

  @override
  String get windowClose => 'Close';

  @override
  String get editPaste => 'Paste';

  @override
  String get editDuplicate => 'Duplicate';

  @override
  String get editSelectAll => 'Select All';

  @override
  String get editCollapseAll => 'Collapse All Nodes';

  @override
  String get editToggleGridSnapping => 'Toggle Grid Snapping';

  @override
  String get editUndo => 'Undo';

  @override
  String get essentialsNo => 'No';

  @override
  String get essentialsYes => 'Yes';

  @override
  String get fileExit => 'Exit';

  @override
  String get fileExportProject => 'Export Project';

  @override
  String get fileLoadProject => 'Load Project';

  @override
  String get fileNewProject => 'New Project';

  @override
  String get fileSaveProject => 'Save Project';

  @override
  String get fileSaveProjectAs => 'Save Project as';

  @override
  String get helpAbout => 'About Nutria FMV Maker';

  @override
  String get helpDocumentation => 'Documentation';

  @override
  String get helpGithub => 'Github';

  @override
  String get infoProjectDescription =>
      '«Nutria FMV Maker» is an in-the-making free/open-source Flutter project aiming to make the process of creating interactive movie experiences more accessible, published under the GPLv3 license.';

  @override
  String get menuBarEdit => 'Edit';

  @override
  String get menuBarFile => 'File';

  @override
  String get menuBarHelp => 'Help';

  @override
  String get menuBarView => 'View';

  @override
  String get menuBarPlay => 'Play';

  @override
  String get playFromStart => 'Play from Start';

  @override
  String get playFromSelected => 'Play from Selected Node';

  @override
  String get nodePlayFromHere => 'Play from Here';

  @override
  String get nodeMakeConditional => 'Make Answer Conditional';

  @override
  String get nodeRemoveCondition => 'Remove Condition';

  @override
  String get choiceConditionHint => 'Offered when… (e.g. coins > 2)';

  @override
  String get choiceConditionTooltip =>
      'The answer is offered only while this holds. Variables, and/or/not, and visited(\"node name\")';

  @override
  String logicProblemUnknownNode(String name) {
    return 'No node is called “$name” (or more than one is)';
  }

  @override
  String get playStop => 'Stop (Esc)';

  @override
  String get playRestart => 'Play Again';

  @override
  String get playFullScreen => 'Full Screen (F11)';

  @override
  String get playHideInfo => 'Hide the Node and Variables';

  @override
  String get playShowInfo => 'Show the Node and Variables';

  @override
  String get playMainMenu => 'Main menu';

  @override
  String get playNoVariables => 'No variables';

  @override
  String get notifyNothingToPlay =>
      'Nothing to play: connect a node to the origin node.';

  @override
  String get fileOpenRecent => 'Open Recent';

  @override
  String get fileNoRecent => 'No Recent Projects';

  @override
  String get fileClearRecent => 'Clear the List';

  @override
  String notifyRecentMissing(String fileName) {
    return '$fileName couldn\'t be opened, so it was taken off the recent projects.';
  }

  @override
  String get nodeConvertToBranching => 'Convert to Branching Node';

  @override
  String get nodeConvertToSimple => 'Convert to Simple Video Node';

  @override
  String get nodeNoVideo => 'No Video';

  @override
  String get nodeThumbnailError => 'No thumbnail';

  @override
  String notifyExportWarnings(int count) {
    return 'Exported with $count warnings (missing videos or unconnected choices)';
  }

  @override
  String notifyExported(String fileName) {
    return 'Exported $fileName';
  }

  @override
  String notifyFileError(String path) {
    return 'Could not access $path';
  }

  @override
  String get notifyInvalidProject => 'Not a valid project file';

  @override
  String get notifyNewerProject =>
      'This project was made with a newer version of Nutria FMV Maker';

  @override
  String get notifyOldProject =>
      'This project was made with an older version and can\'t be opened';

  @override
  String notifySaved(String fileName) {
    return 'Saved $fileName';
  }

  @override
  String get originProjectDescription => 'Project Description';

  @override
  String get originProjectTitle => 'Project Title';

  @override
  String get overrideDefaultSelection => 'Default Selection';

  @override
  String get overrideDefaultSelection_First => 'First';

  @override
  String get overrideDefaultSelection_Last => 'Last';

  @override
  String get overrideDefaultSelection_LastSelected => 'Last Selected';

  @override
  String get overrideDefaultSelection_Random => 'Random';

  @override
  String get overrideDefaultSelection_Specified => 'Specified';

  @override
  String get overridePauseOnEnd => 'Pause on End';

  @override
  String get overrideSelectionTime => 'Selection Time';

  @override
  String get overrideShowTimer => 'Show Timer';

  @override
  String get overrideShowQuestion => 'Show Question';

  @override
  String get overrideVideoFit => 'Video Fit';

  @override
  String get overrideVideoFit_Fill => 'Fill';

  @override
  String get overrideVideoFit_FillHeight => 'Fill Height';

  @override
  String get overrideVideoFit_FillWidth => 'Fill Width';

  @override
  String get overrideVideoFit_Fit => 'Fit';

  @override
  String get overrideVideoFit_Stretch => 'Stretch';

  @override
  String get prefDefaultNodeType => 'New Video Nodes';

  @override
  String get prefGridSize => 'Grid Size';

  @override
  String get prefGridSnapping => 'Grid Snapping';

  @override
  String get prefNoodleCurved => 'Curved';

  @override
  String get prefNoodleStraight => 'Straight';

  @override
  String get prefNoodleStyle => 'Connections';

  @override
  String get statusUnsavedFile => 'Unsaved File';

  @override
  String get statusShowNotifications => 'Show All Notifications…';

  @override
  String get statusNotificationsTitle => 'Notifications';

  @override
  String get statusNoNotifications => 'No notifications yet.';

  @override
  String get videoMetadataDateCreated => 'Date Created';

  @override
  String get videoMetadataDuration => 'Duration';

  @override
  String get videoMetadataFilePath => 'File Path';

  @override
  String get videoMetadataFileSize => 'File Size';

  @override
  String get videoMetadataFilename => 'Filename';

  @override
  String get videoMetadataFrameRate => 'Frame Rate';

  @override
  String get videoMetadataNamesBytes => 'Bytes';

  @override
  String get videoMetadataNamesFps => 'fps';

  @override
  String get videoMetadataNamesGigabytes => 'GB';

  @override
  String get videoMetadataNamesKilobytes => 'KB';

  @override
  String get videoMetadataNamesMegabytes => 'MB';

  @override
  String get videoMetadataResolution => 'Resolution';

  @override
  String get videoNodeChoice => 'Option';

  @override
  String get viewCustomTheme => 'Custom Theme';

  @override
  String get viewDarkTheme => 'Dark Theme';

  @override
  String get viewLanguage => 'Language';

  @override
  String get viewLightTheme => 'Light Theme';

  @override
  String get viewProperties => 'Properties Section';

  @override
  String get viewFrameAll => 'Frame All Nodes';

  @override
  String get viewFrameSelected => 'Frame Selected Nodes';

  @override
  String get viewTheme => 'Theme';

  @override
  String get viewVideoPlayer => 'Inspector Section';

  @override
  String get imageDimensions => 'Dimensions';

  @override
  String get imageChannels => 'Channels';

  @override
  String get imageChannelsGray => 'Grayscale';

  @override
  String get imageChannelsGrayAlpha => 'Grayscale + alpha';

  @override
  String get imageChannelsIndexed => 'Indexed (palette)';

  @override
  String get filterAllFiles => 'All files';

  @override
  String get filterSupportedFiles => 'Supported files';

  @override
  String get filterVideoFiles => 'Video files';

  @override
  String get filterAudioFiles => 'Audio files';

  @override
  String get filterImageFiles => 'Image files';

  @override
  String get filterSubtitleFiles => 'Subtitle files';

  @override
  String get filterFontFiles => 'Font files';

  @override
  String get editPlayPause => 'Play / Pause Video';

  @override
  String get tooltipPickVideo => 'Choose a video';

  @override
  String get tooltipNodeSettings => 'Node settings';

  @override
  String get tooltipImportVideos => 'Import media';

  @override
  String get tooltipBack5 => 'Back 5 seconds (Ctrl+←)';

  @override
  String get tooltipPlayPause => 'Play / pause (Space)';

  @override
  String get tooltipForward5 => 'Forward 5 seconds (Ctrl+→)';

  @override
  String get tooltipChoicesFromHere => 'Show the choices from this moment on';

  @override
  String get tooltipVolume => 'Volume (Ctrl+↑ / Ctrl+↓)';

  @override
  String get tooltipShowLeftPanel => 'Show the side panel (T)';

  @override
  String get tooltipShowRightPanel => 'Show the inspector (N)';

  @override
  String get tooltipResetOverride => 'Use the project setting';

  @override
  String tooltipNodeColor(int number) {
    return 'Color $number';
  }
}
