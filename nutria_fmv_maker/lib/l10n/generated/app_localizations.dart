import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_el.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('el'),
    Locale('en'),
    Locale('fr'),
  ];

  /// No description provided for @boardImportedMedia.
  ///
  /// In en, this message translates to:
  /// **'Imported Media'**
  String get boardImportedMedia;

  /// No description provided for @libraryLargeThumbnails.
  ///
  /// In en, this message translates to:
  /// **'Large Thumbnails'**
  String get libraryLargeThumbnails;

  /// No description provided for @libraryThumbnails.
  ///
  /// In en, this message translates to:
  /// **'Medium Thumbnails'**
  String get libraryThumbnails;

  /// No description provided for @librarySmallThumbnails.
  ///
  /// In en, this message translates to:
  /// **'Small Thumbnails'**
  String get librarySmallThumbnails;

  /// No description provided for @libraryListWithThumbnails.
  ///
  /// In en, this message translates to:
  /// **'List with Thumbnails'**
  String get libraryListWithThumbnails;

  /// No description provided for @libraryList.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get libraryList;

  /// No description provided for @librarySortDateAdded.
  ///
  /// In en, this message translates to:
  /// **'Sort by Date Added'**
  String get librarySortDateAdded;

  /// No description provided for @librarySortName.
  ///
  /// In en, this message translates to:
  /// **'Sort by Name'**
  String get librarySortName;

  /// No description provided for @librarySortType.
  ///
  /// In en, this message translates to:
  /// **'Sort by Type'**
  String get librarySortType;

  /// No description provided for @libraryGroupNone.
  ///
  /// In en, this message translates to:
  /// **'Don’t Group'**
  String get libraryGroupNone;

  /// No description provided for @libraryGroupKind.
  ///
  /// In en, this message translates to:
  /// **'Group by Kind'**
  String get libraryGroupKind;

  /// No description provided for @libraryGroupFileType.
  ///
  /// In en, this message translates to:
  /// **'Group by File Type'**
  String get libraryGroupFileType;

  /// No description provided for @fileLocateMissing.
  ///
  /// In en, this message translates to:
  /// **'Locate Missing Files…'**
  String get fileLocateMissing;

  /// No description provided for @fileImportTwine.
  ///
  /// In en, this message translates to:
  /// **'Import a Twine Story… (Beta)'**
  String get fileImportTwine;

  /// No description provided for @twineNotImported.
  ///
  /// In en, this message translates to:
  /// **'Not imported (check these):'**
  String get twineNotImported;

  /// No description provided for @twineMissingPassage.
  ///
  /// In en, this message translates to:
  /// **'A link to “{passage}”, a passage the story doesn’t have'**
  String twineMissingPassage(String passage);

  /// No description provided for @notifyTwineNotAStory.
  ///
  /// In en, this message translates to:
  /// **'This file isn’t a Twine story (Twee, or HTML published by Twine).'**
  String get notifyTwineNotAStory;

  /// No description provided for @notifyTwineImported.
  ///
  /// In en, this message translates to:
  /// **'Imported {count} passages.'**
  String notifyTwineImported(int count);

  /// No description provided for @notifyTwineImportedNotes.
  ///
  /// In en, this message translates to:
  /// **'Imported {count} passages; {notes} things weren’t understood (see the comments on the nodes).'**
  String notifyTwineImportedNotes(int count, int notes);

  /// No description provided for @mediaFindMissing.
  ///
  /// In en, this message translates to:
  /// **'Find Missing File…'**
  String get mediaFindMissing;

  /// No description provided for @mediaReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace…'**
  String get mediaReplace;

  /// No description provided for @tooltipMissingFile.
  ///
  /// In en, this message translates to:
  /// **'Not found: {path}'**
  String tooltipMissingFile(String path);

  /// No description provided for @missingFilesTitle.
  ///
  /// In en, this message translates to:
  /// **'Missing Files'**
  String get missingFilesTitle;

  /// No description provided for @missingFilesMessage.
  ///
  /// In en, this message translates to:
  /// **'These files can’t be found. They may have been moved or renamed.'**
  String get missingFilesMessage;

  /// No description provided for @missingFilesNone.
  ///
  /// In en, this message translates to:
  /// **'Every file was found.'**
  String get missingFilesNone;

  /// No description provided for @missingFilesLocate.
  ///
  /// In en, this message translates to:
  /// **'Look in a Folder…'**
  String get missingFilesLocate;

  /// No description provided for @notifyLocatedFiles.
  ///
  /// In en, this message translates to:
  /// **'Found {found} of {total} missing files'**
  String notifyLocatedFiles(int found, int total);

  /// No description provided for @notifyNoMissingFiles.
  ///
  /// In en, this message translates to:
  /// **'No files are missing'**
  String get notifyNoMissingFiles;

  /// No description provided for @notifyFileNameDiffers.
  ///
  /// In en, this message translates to:
  /// **'The chosen file has another name: {name}'**
  String notifyFileNameDiffers(String name);

  /// No description provided for @mediaUnlinkSubtitles.
  ///
  /// In en, this message translates to:
  /// **'Unlink Subtitles'**
  String get mediaUnlinkSubtitles;

  /// No description provided for @tooltipHasSubtitles.
  ///
  /// In en, this message translates to:
  /// **'Subtitles: {name}'**
  String tooltipHasSubtitles(String name);

  /// No description provided for @notifySubtitlesLonger.
  ///
  /// In en, this message translates to:
  /// **'The subtitles go on {time} longer than the video'**
  String notifySubtitlesLonger(String time);

  /// No description provided for @previewLinkedTo.
  ///
  /// In en, this message translates to:
  /// **'Linked to {name}'**
  String previewLinkedTo(String name);

  /// No description provided for @previewUnreadable.
  ///
  /// In en, this message translates to:
  /// **'This file can’t be read.'**
  String get previewUnreadable;

  /// No description provided for @previewNoCues.
  ///
  /// In en, this message translates to:
  /// **'No subtitles were found in this file.'**
  String get previewNoCues;

  /// No description provided for @previewFontSample.
  ///
  /// In en, this message translates to:
  /// **'The quick brown fox jumps over the lazy dog'**
  String get previewFontSample;

  /// No description provided for @prefAutoLinkSubtitles.
  ///
  /// In en, this message translates to:
  /// **'Link Subtitles by Name'**
  String get prefAutoLinkSubtitles;

  /// No description provided for @mediaKindVideo.
  ///
  /// In en, this message translates to:
  /// **'Videos'**
  String get mediaKindVideo;

  /// No description provided for @mediaKindAudio.
  ///
  /// In en, this message translates to:
  /// **'Audio'**
  String get mediaKindAudio;

  /// No description provided for @mediaKindImage.
  ///
  /// In en, this message translates to:
  /// **'Images'**
  String get mediaKindImage;

  /// No description provided for @mediaKindSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Subtitles'**
  String get mediaKindSubtitle;

  /// No description provided for @mediaKindFont.
  ///
  /// In en, this message translates to:
  /// **'Fonts'**
  String get mediaKindFont;

  /// No description provided for @boardPreferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get boardPreferences;

  /// No description provided for @boardProjectSettings.
  ///
  /// In en, this message translates to:
  /// **'Defaults'**
  String get boardProjectSettings;

  /// No description provided for @boardProject.
  ///
  /// In en, this message translates to:
  /// **'Project'**
  String get boardProject;

  /// No description provided for @projectInformation.
  ///
  /// In en, this message translates to:
  /// **'Information'**
  String get projectInformation;

  /// No description provided for @projectLanguages.
  ///
  /// In en, this message translates to:
  /// **'Languages'**
  String get projectLanguages;

  /// No description provided for @projectAddLanguage.
  ///
  /// In en, this message translates to:
  /// **'Add a Language…'**
  String get projectAddLanguage;

  /// No description provided for @projectMainLanguage.
  ///
  /// In en, this message translates to:
  /// **'Main'**
  String get projectMainLanguage;

  /// No description provided for @projectMakeMain.
  ///
  /// In en, this message translates to:
  /// **'Make Main Language'**
  String get projectMakeMain;

  /// No description provided for @projectRemoveLanguage.
  ///
  /// In en, this message translates to:
  /// **'Remove this language'**
  String get projectRemoveLanguage;

  /// No description provided for @projectLanguagesNote.
  ///
  /// In en, this message translates to:
  /// **'The first is the main language. With more than one, linking subtitles asks which language they are in.'**
  String get projectLanguagesNote;

  /// No description provided for @projectIcon.
  ///
  /// In en, this message translates to:
  /// **'Game Icon'**
  String get projectIcon;

  /// No description provided for @projectIconNone.
  ///
  /// In en, this message translates to:
  /// **'Nutria\'s icon'**
  String get projectIconNone;

  /// No description provided for @projectIconNote.
  ///
  /// In en, this message translates to:
  /// **'The icon of the story exported as a game. Square images look best.'**
  String get projectIconNote;

  /// No description provided for @projectVoting.
  ///
  /// In en, this message translates to:
  /// **'Audience voting'**
  String get projectVoting;

  /// No description provided for @votingAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow voting from phones'**
  String get votingAllow;

  /// No description provided for @votingNote.
  ///
  /// In en, this message translates to:
  /// **'The Player opens a room on the internet; the audience joins with a code or a QR code and votes on the answers from their phones. The host is whoever runs the story on the computer.'**
  String get votingNote;

  /// No description provided for @votingWait.
  ///
  /// In en, this message translates to:
  /// **'Give time to vote'**
  String get votingWait;

  /// No description provided for @votingWaitNote.
  ///
  /// In en, this message translates to:
  /// **'No timers: each video with answers waits at its end until the answer is decided.'**
  String get votingWaitNote;

  /// No description provided for @votingDecision.
  ///
  /// In en, this message translates to:
  /// **'Decided'**
  String get votingDecision;

  /// No description provided for @votingDecisionEveryone.
  ///
  /// In en, this message translates to:
  /// **'When all have voted'**
  String get votingDecisionEveryone;

  /// No description provided for @votingDecisionHost.
  ///
  /// In en, this message translates to:
  /// **'The host picks'**
  String get votingDecisionHost;

  /// No description provided for @votingDecisionHostEnds.
  ///
  /// In en, this message translates to:
  /// **'When the host ends it'**
  String get votingDecisionHostEnds;

  /// No description provided for @votingDecisionNoteEveryone.
  ///
  /// In en, this message translates to:
  /// **'The answer with the most votes is taken once every phone in the room has voted (or when time runs out). The host can still pick one.'**
  String get votingDecisionNoteEveryone;

  /// No description provided for @votingDecisionNoteHost.
  ///
  /// In en, this message translates to:
  /// **'The votes are shown on the answers; the host picks the answer.'**
  String get votingDecisionNoteHost;

  /// No description provided for @votingDecisionNoteHostEnds.
  ///
  /// In en, this message translates to:
  /// **'The host ends each vote (Enter, or the button on screen); the answer with the most votes is taken.'**
  String get votingDecisionNoteHostEnds;

  /// No description provided for @votingTies.
  ///
  /// In en, this message translates to:
  /// **'Ties settled by'**
  String get votingTies;

  /// No description provided for @votingTiesAutomatic.
  ///
  /// In en, this message translates to:
  /// **'Default answer'**
  String get votingTiesAutomatic;

  /// No description provided for @votingTiesHost.
  ///
  /// In en, this message translates to:
  /// **'The host'**
  String get votingTiesHost;

  /// No description provided for @votingTiesNote.
  ///
  /// In en, this message translates to:
  /// **'A tie (or a vote nobody took part in) goes to the node\'s Default Selection among the tied answers, or the host picks one of them.'**
  String get votingTiesNote;

  /// No description provided for @projectRemoveIcon.
  ///
  /// In en, this message translates to:
  /// **'Use Nutria\'s icon'**
  String get projectRemoveIcon;

  /// No description provided for @projectOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get projectOverview;

  /// No description provided for @projectProblems.
  ///
  /// In en, this message translates to:
  /// **'Problems'**
  String get projectProblems;

  /// No description provided for @projectNoProblems.
  ///
  /// In en, this message translates to:
  /// **'None in the part of the story the origin reaches.'**
  String get projectNoProblems;

  /// No description provided for @projectNodes.
  ///
  /// In en, this message translates to:
  /// **'Nodes'**
  String get projectNodes;

  /// No description provided for @projectNodeCounts.
  ///
  /// In en, this message translates to:
  /// **'{total} ({main} in the main branch, {inactive} not reached)'**
  String projectNodeCounts(int total, int main, int inactive);

  /// No description provided for @projectWay.
  ///
  /// In en, this message translates to:
  /// **'{time} · {count, plural, =1{1 video} other{{count} videos}}'**
  String projectWay(String time, int count);

  /// No description provided for @issueMissingVideo.
  ///
  /// In en, this message translates to:
  /// **'No video'**
  String get issueMissingVideo;

  /// No description provided for @issueUnconnectedChoice.
  ///
  /// In en, this message translates to:
  /// **'An answer with text leads nowhere'**
  String get issueUnconnectedChoice;

  /// No description provided for @issueInvalidLogic.
  ///
  /// In en, this message translates to:
  /// **'Logic that can\'t run'**
  String get issueInvalidLogic;

  /// No description provided for @issueSingleChoice.
  ///
  /// In en, this message translates to:
  /// **'Only one answer (Allow No-Brainers is off)'**
  String get issueSingleChoice;

  /// No description provided for @nodeUntitled.
  ///
  /// In en, this message translates to:
  /// **'Untitled node'**
  String get nodeUntitled;

  /// No description provided for @dialogExportProblems.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{One problem} other{{count} problems}} in the part of the story the origin reaches:\n{list}\n\nExport anyway?'**
  String dialogExportProblems(int count, String list);

  /// No description provided for @dialogExportAnyway.
  ///
  /// In en, this message translates to:
  /// **'Export Anyway'**
  String get dialogExportAnyway;

  /// No description provided for @exportHow.
  ///
  /// In en, this message translates to:
  /// **'How should the story be exported?'**
  String get exportHow;

  /// No description provided for @exportHelp.
  ///
  /// In en, this message translates to:
  /// **'The ways to export, explained (documentation)'**
  String get exportHelp;

  /// No description provided for @exportGameUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Not included in this copy of the Maker'**
  String get exportGameUnavailable;

  /// No description provided for @docsHelpOn.
  ///
  /// In en, this message translates to:
  /// **'Help: {area}'**
  String docsHelpOn(String area);

  /// No description provided for @docsMenuBar.
  ///
  /// In en, this message translates to:
  /// **'Menu Bar'**
  String get docsMenuBar;

  /// No description provided for @docsStoryGraph.
  ///
  /// In en, this message translates to:
  /// **'Story Graph'**
  String get docsStoryGraph;

  /// No description provided for @docsScreenDesigner.
  ///
  /// In en, this message translates to:
  /// **'Screen Designer'**
  String get docsScreenDesigner;

  /// No description provided for @docsInspector.
  ///
  /// In en, this message translates to:
  /// **'Inspector'**
  String get docsInspector;

  /// No description provided for @docsStatusBar.
  ///
  /// In en, this message translates to:
  /// **'Status Bar'**
  String get docsStatusBar;

  /// No description provided for @docsExporting.
  ///
  /// In en, this message translates to:
  /// **'Exporting'**
  String get docsExporting;

  /// No description provided for @exportFolder.
  ///
  /// In en, this message translates to:
  /// **'.fmv + media'**
  String get exportFolder;

  /// No description provided for @exportFolderDetail.
  ///
  /// In en, this message translates to:
  /// **'A folder containing the project settings and all used media'**
  String get exportFolderDetail;

  /// No description provided for @exportRelative.
  ///
  /// In en, this message translates to:
  /// **'.fmv'**
  String get exportRelative;

  /// No description provided for @exportRelativeDetail.
  ///
  /// In en, this message translates to:
  /// **'The project settings only'**
  String get exportRelativeDetail;

  /// No description provided for @exportBundle.
  ///
  /// In en, this message translates to:
  /// **'.fmvpack'**
  String get exportBundle;

  /// No description provided for @exportBundleDetail.
  ///
  /// In en, this message translates to:
  /// **'A single file bundling project settings and media'**
  String get exportBundleDetail;

  /// No description provided for @exportGame.
  ///
  /// In en, this message translates to:
  /// **'.exe'**
  String get exportGame;

  /// No description provided for @exportGameDetail.
  ///
  /// In en, this message translates to:
  /// **'A folder with a standalone player and the media'**
  String get exportGameDetail;

  /// No description provided for @exportGameNoRuntime.
  ///
  /// In en, this message translates to:
  /// **'This copy of the Maker doesn\'t include the Player\'s runtime, which games are made from.'**
  String get exportGameNoRuntime;

  /// No description provided for @exportGameZip.
  ///
  /// In en, this message translates to:
  /// **'Pack into a .zip file'**
  String get exportGameZip;

  /// No description provided for @notifyGameExported.
  ///
  /// In en, this message translates to:
  /// **'Game exported: {name}'**
  String notifyGameExported(String name);

  /// No description provided for @notifyGameBrandFailed.
  ///
  /// In en, this message translates to:
  /// **'Game exported, but its icon or name couldn\'t be written into its program'**
  String get notifyGameBrandFailed;

  /// No description provided for @exportProgress.
  ///
  /// In en, this message translates to:
  /// **'Exporting… {percent}%'**
  String exportProgress(Object percent);

  /// No description provided for @notifyExportMissing.
  ///
  /// In en, this message translates to:
  /// **'Exported, but {count} files weren\'t found and were left out'**
  String notifyExportMissing(Object count);

  /// No description provided for @editSelectOutsideMain.
  ///
  /// In en, this message translates to:
  /// **'Select Nodes Outside the Main Branch'**
  String get editSelectOutsideMain;

  /// No description provided for @projectFile.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get projectFile;

  /// No description provided for @projectFilesUsed.
  ///
  /// In en, this message translates to:
  /// **'Files Used'**
  String get projectFilesUsed;

  /// No description provided for @projectFilesSize.
  ///
  /// In en, this message translates to:
  /// **'{count} · {size}'**
  String projectFilesSize(int count, String size);

  /// No description provided for @projectUnreadable.
  ///
  /// In en, this message translates to:
  /// **'{count} of the files used can\'t be read, so the size is less than the real one.'**
  String projectUnreadable(int count);

  /// No description provided for @projectShortest.
  ///
  /// In en, this message translates to:
  /// **'Shortest Way'**
  String get projectShortest;

  /// No description provided for @projectLongest.
  ///
  /// In en, this message translates to:
  /// **'Longest Way'**
  String get projectLongest;

  /// No description provided for @projectNoEnding.
  ///
  /// In en, this message translates to:
  /// **'No ending'**
  String get projectNoEnding;

  /// No description provided for @projectLoops.
  ///
  /// In en, this message translates to:
  /// **'No limit (loops)'**
  String get projectLoops;

  /// No description provided for @projectReading.
  ///
  /// In en, this message translates to:
  /// **'Reading…'**
  String get projectReading;

  /// No description provided for @projectLengthNote.
  ///
  /// In en, this message translates to:
  /// **'Ways count the videos from the start to an ending, not the time spent choosing.'**
  String get projectLengthNote;

  /// No description provided for @projectUnknownLengths.
  ///
  /// In en, this message translates to:
  /// **'{count} videos of unknown length count as 0:00.'**
  String projectUnknownLengths(int count);

  /// No description provided for @defaultsFirstColor.
  ///
  /// In en, this message translates to:
  /// **'Color 1 and colors without their own'**
  String get defaultsFirstColor;

  /// No description provided for @defaultsColor.
  ///
  /// In en, this message translates to:
  /// **'Color {number}'**
  String defaultsColor(int number);

  /// No description provided for @tooltipAddColorDefaults.
  ///
  /// In en, this message translates to:
  /// **'Add defaults for color {number}'**
  String tooltipAddColorDefaults(int number);

  /// No description provided for @tooltipRemoveColorDefaults.
  ///
  /// In en, this message translates to:
  /// **'Remove the defaults of color {number}'**
  String tooltipRemoveColorDefaults(int number);

  /// No description provided for @variablesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No variables yet. Add one with +.'**
  String get variablesEmpty;

  /// No description provided for @variableDefaultName.
  ///
  /// In en, this message translates to:
  /// **'variable'**
  String get variableDefaultName;

  /// No description provided for @variableName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get variableName;

  /// No description provided for @variableNameError.
  ///
  /// In en, this message translates to:
  /// **'Names must be unique, start with a letter, use only letters, numbers, - and _, and not be a word expressions use (and, or, is…)'**
  String get variableNameError;

  /// No description provided for @variableNameRejected.
  ///
  /// In en, this message translates to:
  /// **'Variable names start with a letter and use only letters, numbers, - and _'**
  String get variableNameRejected;

  /// No description provided for @variableMin.
  ///
  /// In en, this message translates to:
  /// **'Minimum (empty: no limit)'**
  String get variableMin;

  /// No description provided for @variableMax.
  ///
  /// In en, this message translates to:
  /// **'Maximum (empty: no limit)'**
  String get variableMax;

  /// No description provided for @variableInitialValue.
  ///
  /// In en, this message translates to:
  /// **'Initial value'**
  String get variableInitialValue;

  /// No description provided for @variableTypeBool.
  ///
  /// In en, this message translates to:
  /// **'Bool'**
  String get variableTypeBool;

  /// No description provided for @variableTypeText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get variableTypeText;

  /// No description provided for @variableTypeNumber.
  ///
  /// In en, this message translates to:
  /// **'Number'**
  String get variableTypeNumber;

  /// No description provided for @variableTypeList.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get variableTypeList;

  /// No description provided for @variableListItems.
  ///
  /// In en, this message translates to:
  /// **'Items, separated by commas'**
  String get variableListItems;

  /// No description provided for @variableInitialText.
  ///
  /// In en, this message translates to:
  /// **'Initial text'**
  String get variableInitialText;

  /// No description provided for @logicTextHint.
  ///
  /// In en, this message translates to:
  /// **'Text (\$name shows a variable)'**
  String get logicTextHint;

  /// No description provided for @textVariablesHint.
  ///
  /// In en, this message translates to:
  /// **'Type \$name in any text of the story (questions, answers, screen texts) to show a variable\'s value; \$\$ writes a \$.'**
  String get textVariablesHint;

  /// No description provided for @variableType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get variableType;

  /// No description provided for @variableTrue.
  ///
  /// In en, this message translates to:
  /// **'True'**
  String get variableTrue;

  /// No description provided for @variableFalse.
  ///
  /// In en, this message translates to:
  /// **'False'**
  String get variableFalse;

  /// No description provided for @tooltipAddVariable.
  ///
  /// In en, this message translates to:
  /// **'Add a variable'**
  String get tooltipAddVariable;

  /// No description provided for @tooltipDeleteVariable.
  ///
  /// In en, this message translates to:
  /// **'Delete the variable'**
  String get tooltipDeleteVariable;

  /// No description provided for @boardVariables.
  ///
  /// In en, this message translates to:
  /// **'Variables'**
  String get boardVariables;

  /// No description provided for @contextBranchingVideoNode.
  ///
  /// In en, this message translates to:
  /// **'Branching Video'**
  String get contextBranchingVideoNode;

  /// No description provided for @contextChangeVariable.
  ///
  /// In en, this message translates to:
  /// **'Edit Variable'**
  String get contextChangeVariable;

  /// No description provided for @contextCompare.
  ///
  /// In en, this message translates to:
  /// **'Compare'**
  String get contextCompare;

  /// No description provided for @logicTitleSet.
  ///
  /// In en, this message translates to:
  /// **'Set Variable'**
  String get logicTitleSet;

  /// No description provided for @logicTitleIncrement.
  ///
  /// In en, this message translates to:
  /// **'Increment'**
  String get logicTitleIncrement;

  /// No description provided for @logicTitleDecrement.
  ///
  /// In en, this message translates to:
  /// **'Decrement'**
  String get logicTitleDecrement;

  /// No description provided for @logicTitleToggle.
  ///
  /// In en, this message translates to:
  /// **'Toggle'**
  String get logicTitleToggle;

  /// No description provided for @logicTitleAbsolute.
  ///
  /// In en, this message translates to:
  /// **'Absolute'**
  String get logicTitleAbsolute;

  /// No description provided for @logicTitleChange.
  ///
  /// In en, this message translates to:
  /// **'Edit Variable'**
  String get logicTitleChange;

  /// No description provided for @logicTitleCompare.
  ///
  /// In en, this message translates to:
  /// **'Compare'**
  String get logicTitleCompare;

  /// No description provided for @logicOpSet.
  ///
  /// In en, this message translates to:
  /// **'Set'**
  String get logicOpSet;

  /// No description provided for @logicOpAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get logicOpAdd;

  /// No description provided for @logicOpSubtract.
  ///
  /// In en, this message translates to:
  /// **'Subtract'**
  String get logicOpSubtract;

  /// No description provided for @logicOpMultiply.
  ///
  /// In en, this message translates to:
  /// **'Multiply'**
  String get logicOpMultiply;

  /// No description provided for @logicOpDivide.
  ///
  /// In en, this message translates to:
  /// **'Divide'**
  String get logicOpDivide;

  /// No description provided for @logicOpPower.
  ///
  /// In en, this message translates to:
  /// **'Power'**
  String get logicOpPower;

  /// No description provided for @logicOpAbsolute.
  ///
  /// In en, this message translates to:
  /// **'Absolute'**
  String get logicOpAbsolute;

  /// No description provided for @logicOpToggle.
  ///
  /// In en, this message translates to:
  /// **'Toggle'**
  String get logicOpToggle;

  /// No description provided for @logicOpAnd.
  ///
  /// In en, this message translates to:
  /// **'And'**
  String get logicOpAnd;

  /// No description provided for @logicOpOr.
  ///
  /// In en, this message translates to:
  /// **'Or'**
  String get logicOpOr;

  /// No description provided for @logicOpXor.
  ///
  /// In en, this message translates to:
  /// **'Either (Xor)'**
  String get logicOpXor;

  /// No description provided for @logicOpAddItem.
  ///
  /// In en, this message translates to:
  /// **'Add Item'**
  String get logicOpAddItem;

  /// No description provided for @logicOpRemoveItem.
  ///
  /// In en, this message translates to:
  /// **'Remove Item'**
  String get logicOpRemoveItem;

  /// No description provided for @logicOpClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get logicOpClear;

  /// No description provided for @logicPickVariable.
  ///
  /// In en, this message translates to:
  /// **'Pick a Variable…'**
  String get logicPickVariable;

  /// No description provided for @logicMissingVariable.
  ///
  /// In en, this message translates to:
  /// **'Deleted Variable'**
  String get logicMissingVariable;

  /// No description provided for @logicSearchVariables.
  ///
  /// In en, this message translates to:
  /// **'Search…'**
  String get logicSearchVariables;

  /// No description provided for @logicNewValueHint.
  ///
  /// In en, this message translates to:
  /// **'New value…'**
  String get logicNewValueHint;

  /// No description provided for @logicByValueHint.
  ///
  /// In en, this message translates to:
  /// **'By value…'**
  String get logicByValueHint;

  /// No description provided for @logicValueHint.
  ///
  /// In en, this message translates to:
  /// **'Value…'**
  String get logicValueHint;

  /// No description provided for @logicExpressionHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. coins > 3 and has_key'**
  String get logicExpressionHint;

  /// No description provided for @logicAddCondition.
  ///
  /// In en, this message translates to:
  /// **'Add a condition'**
  String get logicAddCondition;

  /// No description provided for @logicRemoveCondition.
  ///
  /// In en, this message translates to:
  /// **'Remove this condition'**
  String get logicRemoveCondition;

  /// No description provided for @logicMatchAll.
  ///
  /// In en, this message translates to:
  /// **'All Must Hold'**
  String get logicMatchAll;

  /// No description provided for @logicMatchAny.
  ///
  /// In en, this message translates to:
  /// **'One Is Enough'**
  String get logicMatchAny;

  /// No description provided for @logicTrue.
  ///
  /// In en, this message translates to:
  /// **'True'**
  String get logicTrue;

  /// No description provided for @logicFalse.
  ///
  /// In en, this message translates to:
  /// **'False'**
  String get logicFalse;

  /// No description provided for @logicOnlyVariable.
  ///
  /// In en, this message translates to:
  /// **'Only a variable\'s name here'**
  String get logicOnlyVariable;

  /// No description provided for @logicPlainTextTip.
  ///
  /// In en, this message translates to:
  /// **'Plain text: \$name shows a variable. Put text in quotes, or start with a function, to make it an expression.'**
  String get logicPlainTextTip;

  /// No description provided for @logicOneValue.
  ///
  /// In en, this message translates to:
  /// **'One value here: a number, a word, \"a text\" or a variable. For more, use the Script tab.'**
  String get logicOneValue;

  /// No description provided for @logicModeSimple.
  ///
  /// In en, this message translates to:
  /// **'Simple'**
  String get logicModeSimple;

  /// No description provided for @logicModeScript.
  ///
  /// In en, this message translates to:
  /// **'Script'**
  String get logicModeScript;

  /// No description provided for @logicModeSimpleTip.
  ///
  /// In en, this message translates to:
  /// **'Rows of variable, sign and value'**
  String get logicModeSimpleTip;

  /// No description provided for @logicModeScriptTip.
  ///
  /// In en, this message translates to:
  /// **'One expression, written freely'**
  String get logicModeScriptTip;

  /// No description provided for @logicProblemUnknownFunction.
  ///
  /// In en, this message translates to:
  /// **'There is no function called {name}.'**
  String logicProblemUnknownFunction(String name);

  /// No description provided for @logicProblemArguments.
  ///
  /// In en, this message translates to:
  /// **'{name} doesn’t take this many values.'**
  String logicProblemArguments(String name);

  /// No description provided for @musicTrack.
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get musicTrack;

  /// No description provided for @boardMusic.
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get boardMusic;

  /// No description provided for @musicKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep what plays'**
  String get musicKeep;

  /// No description provided for @musicVolume.
  ///
  /// In en, this message translates to:
  /// **'Volume (%)'**
  String get musicVolume;

  /// No description provided for @musicFadeIn.
  ///
  /// In en, this message translates to:
  /// **'Fade in (s)'**
  String get musicFadeIn;

  /// No description provided for @musicScreen.
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get musicScreen;

  /// No description provided for @musicFile.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get musicFile;

  /// No description provided for @musicTrackName.
  ///
  /// In en, this message translates to:
  /// **'Track name'**
  String get musicTrackName;

  /// No description provided for @musicTrackDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete the track (nodes that played it keep what plays)'**
  String get musicTrackDelete;

  /// No description provided for @tooltipAddMusicTrack.
  ///
  /// In en, this message translates to:
  /// **'New music track'**
  String get tooltipAddMusicTrack;

  /// No description provided for @musicTrackDefaultName.
  ///
  /// In en, this message translates to:
  /// **'Track {n}'**
  String musicTrackDefaultName(Object n);

  /// No description provided for @musicTracksHint.
  ///
  /// In en, this message translates to:
  /// **'Background music for the story. Each video node picks a track in its settings (or through its color\'s defaults): the same track as the one playing goes on, another track crossfades, None fades the music out, and Keep lets whatever plays go on. Drop an audio file on a node to make and pick its track.'**
  String get musicTracksHint;

  /// No description provided for @musicEndsWhen.
  ///
  /// In en, this message translates to:
  /// **'Ends When'**
  String get musicEndsWhen;

  /// No description provided for @musicEndTrack.
  ///
  /// In en, this message translates to:
  /// **'Track Ends'**
  String get musicEndTrack;

  /// No description provided for @musicEndChoices.
  ///
  /// In en, this message translates to:
  /// **'Choices Appear'**
  String get musicEndChoices;

  /// No description provided for @musicEndVideo.
  ///
  /// In en, this message translates to:
  /// **'Video Ends'**
  String get musicEndVideo;

  /// No description provided for @musicEndLater.
  ///
  /// In en, this message translates to:
  /// **'Other Music Starts'**
  String get musicEndLater;

  /// No description provided for @musicLoop.
  ///
  /// In en, this message translates to:
  /// **'Loop'**
  String get musicLoop;

  /// No description provided for @musicFadeOut.
  ///
  /// In en, this message translates to:
  /// **'Fade Out'**
  String get musicFadeOut;

  /// No description provided for @musicPauseWithVideo.
  ///
  /// In en, this message translates to:
  /// **'Pause With Video'**
  String get musicPauseWithVideo;

  /// No description provided for @musicPause.
  ///
  /// In en, this message translates to:
  /// **'Pause Music'**
  String get musicPause;

  /// No description provided for @musicPauseFadeOut.
  ///
  /// In en, this message translates to:
  /// **'Pause Music Fade Out'**
  String get musicPauseFadeOut;

  /// No description provided for @musicMenu.
  ///
  /// In en, this message translates to:
  /// **'Menu Music'**
  String get musicMenu;

  /// No description provided for @musicPauseMenu.
  ///
  /// In en, this message translates to:
  /// **'Pause Menu Music'**
  String get musicPauseMenu;

  /// No description provided for @musicRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove this music'**
  String get musicRemove;

  /// No description provided for @musicNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get musicNone;

  /// No description provided for @musicNoAudio.
  ///
  /// In en, this message translates to:
  /// **'No audio imported yet. Import audio files in Imported Media.'**
  String get musicNoAudio;

  /// No description provided for @musicPlayPreview.
  ///
  /// In en, this message translates to:
  /// **'Play in the Inspector'**
  String get musicPlayPreview;

  /// No description provided for @musicLoopNeverEnds.
  ///
  /// In en, this message translates to:
  /// **'A looping track never ends by itself: it plays until other music starts.'**
  String get musicLoopNeverEnds;

  /// No description provided for @musicDropAsMusic.
  ///
  /// In en, this message translates to:
  /// **'Music With the Video'**
  String get musicDropAsMusic;

  /// No description provided for @musicDropAsPause.
  ///
  /// In en, this message translates to:
  /// **'Pause Music (While Choosing)'**
  String get musicDropAsPause;

  /// No description provided for @viewStoryGraph.
  ///
  /// In en, this message translates to:
  /// **'Story Graph'**
  String get viewStoryGraph;

  /// No description provided for @viewScreens.
  ///
  /// In en, this message translates to:
  /// **'Screens'**
  String get viewScreens;

  /// No description provided for @screenTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get screenTitle;

  /// No description provided for @screenDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get screenDescription;

  /// No description provided for @screenStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get screenStart;

  /// No description provided for @screenLoad.
  ///
  /// In en, this message translates to:
  /// **'Load'**
  String get screenLoad;

  /// No description provided for @screenSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get screenSettings;

  /// No description provided for @screenCredits.
  ///
  /// In en, this message translates to:
  /// **'Credits'**
  String get screenCredits;

  /// No description provided for @screenQuit.
  ///
  /// In en, this message translates to:
  /// **'Quit'**
  String get screenQuit;

  /// No description provided for @screenQuestion.
  ///
  /// In en, this message translates to:
  /// **'Question'**
  String get screenQuestion;

  /// No description provided for @screenChoices.
  ///
  /// In en, this message translates to:
  /// **'Answers'**
  String get screenChoices;

  /// No description provided for @screenTimer.
  ///
  /// In en, this message translates to:
  /// **'Timer'**
  String get screenTimer;

  /// No description provided for @screenResume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get screenResume;

  /// No description provided for @screenSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get screenSave;

  /// No description provided for @screenMainMenu.
  ///
  /// In en, this message translates to:
  /// **'Main Menu'**
  String get screenMainMenu;

  /// No description provided for @screenKindMenu.
  ///
  /// In en, this message translates to:
  /// **'Main Menu'**
  String get screenKindMenu;

  /// No description provided for @screenKindChoice.
  ///
  /// In en, this message translates to:
  /// **'Choice Screen'**
  String get screenKindChoice;

  /// No description provided for @screenKindPause.
  ///
  /// In en, this message translates to:
  /// **'Pause Menu'**
  String get screenKindPause;

  /// No description provided for @screenScreens.
  ///
  /// In en, this message translates to:
  /// **'Screens'**
  String get screenScreens;

  /// No description provided for @screenStyles.
  ///
  /// In en, this message translates to:
  /// **'Styles'**
  String get screenStyles;

  /// No description provided for @screenNewStyle.
  ///
  /// In en, this message translates to:
  /// **'New Style'**
  String get screenNewStyle;

  /// No description provided for @screenNewStyleName.
  ///
  /// In en, this message translates to:
  /// **'Style {number}'**
  String screenNewStyleName(int number);

  /// No description provided for @screenStyleUses.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{unused} =1{1 element} other{{count} elements}}'**
  String screenStyleUses(int count);

  /// No description provided for @screenDeleteStyle.
  ///
  /// In en, this message translates to:
  /// **'Delete this style'**
  String get screenDeleteStyle;

  /// No description provided for @screenRenameHint.
  ///
  /// In en, this message translates to:
  /// **'Style name'**
  String get screenRenameHint;

  /// No description provided for @screenPresets.
  ///
  /// In en, this message translates to:
  /// **'Layout Presets'**
  String get screenPresets;

  /// No description provided for @screenPresetClassicMenu.
  ///
  /// In en, this message translates to:
  /// **'Classic'**
  String get screenPresetClassicMenu;

  /// No description provided for @screenPresetCenteredMenu.
  ///
  /// In en, this message translates to:
  /// **'Centered'**
  String get screenPresetCenteredMenu;

  /// No description provided for @screenPresetSideMenu.
  ///
  /// In en, this message translates to:
  /// **'On the Side'**
  String get screenPresetSideMenu;

  /// No description provided for @screenPresetBottomChoices.
  ///
  /// In en, this message translates to:
  /// **'Answers Below'**
  String get screenPresetBottomChoices;

  /// No description provided for @screenPresetSideChoices.
  ///
  /// In en, this message translates to:
  /// **'Answers on the Side'**
  String get screenPresetSideChoices;

  /// No description provided for @screenPresetClassicPause.
  ///
  /// In en, this message translates to:
  /// **'Classic'**
  String get screenPresetClassicPause;

  /// No description provided for @screenPresetCornerPause.
  ///
  /// In en, this message translates to:
  /// **'In the Corner'**
  String get screenPresetCornerPause;

  /// No description provided for @screenReplaceLayout.
  ///
  /// In en, this message translates to:
  /// **'Replace the elements of this screen with the \"{name}\" layout? You can undo this.'**
  String screenReplaceLayout(String name);

  /// No description provided for @screenReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get screenReplace;

  /// No description provided for @screenVideoBehind.
  ///
  /// In en, this message translates to:
  /// **'The video is behind this screen'**
  String get screenVideoBehind;

  /// No description provided for @screenPreviewAnswers.
  ///
  /// In en, this message translates to:
  /// **'Answers'**
  String get screenPreviewAnswers;

  /// No description provided for @screenPreviewLong.
  ///
  /// In en, this message translates to:
  /// **'Long Answers'**
  String get screenPreviewLong;

  /// No description provided for @screenPreviewQuestion.
  ///
  /// In en, this message translates to:
  /// **'With a Question'**
  String get screenPreviewQuestion;

  /// No description provided for @screenAnswersShort.
  ///
  /// In en, this message translates to:
  /// **'Short'**
  String get screenAnswersShort;

  /// No description provided for @screenAnswersLong.
  ///
  /// In en, this message translates to:
  /// **'Long'**
  String get screenAnswersLong;

  /// No description provided for @screenWithQuestion.
  ///
  /// In en, this message translates to:
  /// **'Question'**
  String get screenWithQuestion;

  /// No description provided for @screenNoQuestion.
  ///
  /// In en, this message translates to:
  /// **'No Question'**
  String get screenNoQuestion;

  /// No description provided for @screenWithVotes.
  ///
  /// In en, this message translates to:
  /// **'Votes'**
  String get screenWithVotes;

  /// No description provided for @screenNoVotes.
  ///
  /// In en, this message translates to:
  /// **'No Votes'**
  String get screenNoVotes;

  /// No description provided for @screenSampleAnswer.
  ///
  /// In en, this message translates to:
  /// **'Answer {number}'**
  String screenSampleAnswer(int number);

  /// No description provided for @screenSampleLongAnswer.
  ///
  /// In en, this message translates to:
  /// **'Answer {number}, which goes on long enough to need a second line'**
  String screenSampleLongAnswer(int number);

  /// No description provided for @screenSampleQuestion.
  ///
  /// In en, this message translates to:
  /// **'Which door do you open?'**
  String get screenSampleQuestion;

  /// No description provided for @screenGap.
  ///
  /// In en, this message translates to:
  /// **'Space Between'**
  String get screenGap;

  /// No description provided for @screenSwitchToDesigner.
  ///
  /// In en, this message translates to:
  /// **'Screen Designer (Ctrl+2)'**
  String get screenSwitchToDesigner;

  /// No description provided for @screenSwitchToGraph.
  ///
  /// In en, this message translates to:
  /// **'Story Graph (Ctrl+1)'**
  String get screenSwitchToGraph;

  /// No description provided for @screenDesign.
  ///
  /// In en, this message translates to:
  /// **'Design'**
  String get screenDesign;

  /// No description provided for @screenStyleHint.
  ///
  /// In en, this message translates to:
  /// **'Click a style in the list to change it, or an element on the screen to change it and its style.'**
  String get screenStyleHint;

  /// No description provided for @screenPickColor.
  ///
  /// In en, this message translates to:
  /// **'Pick a Color'**
  String get screenPickColor;

  /// No description provided for @screenDropBackground.
  ///
  /// In en, this message translates to:
  /// **'Drop an image or a video here for the background'**
  String get screenDropBackground;

  /// No description provided for @screenBackground.
  ///
  /// In en, this message translates to:
  /// **'Background'**
  String get screenBackground;

  /// No description provided for @screenNoBackground.
  ///
  /// In en, this message translates to:
  /// **'No Background'**
  String get screenNoBackground;

  /// No description provided for @screenRemoveBackground.
  ///
  /// In en, this message translates to:
  /// **'Remove the background'**
  String get screenRemoveBackground;

  /// No description provided for @screenRemoveElement.
  ///
  /// In en, this message translates to:
  /// **'Remove this element'**
  String get screenRemoveElement;

  /// No description provided for @screenTextHint.
  ///
  /// In en, this message translates to:
  /// **'Own text (else the default)…'**
  String get screenTextHint;

  /// No description provided for @screenPreviewTextHint.
  ///
  /// In en, this message translates to:
  /// **'Preview text (else the default)…'**
  String get screenPreviewTextHint;

  /// No description provided for @screenWidth.
  ///
  /// In en, this message translates to:
  /// **'Width'**
  String get screenWidth;

  /// No description provided for @screenStyle.
  ///
  /// In en, this message translates to:
  /// **'Style'**
  String get screenStyle;

  /// No description provided for @screenStyleNote.
  ///
  /// In en, this message translates to:
  /// **'Changes below apply to every element in the {name} style.'**
  String screenStyleNote(String name);

  /// No description provided for @screenTextSize.
  ///
  /// In en, this message translates to:
  /// **'Text Size'**
  String get screenTextSize;

  /// No description provided for @screenBold.
  ///
  /// In en, this message translates to:
  /// **'Bold'**
  String get screenBold;

  /// No description provided for @screenDefaultFont.
  ///
  /// In en, this message translates to:
  /// **'Default Font'**
  String get screenDefaultFont;

  /// No description provided for @screenTextColor.
  ///
  /// In en, this message translates to:
  /// **'Text color'**
  String get screenTextColor;

  /// No description provided for @screenBackColor.
  ///
  /// In en, this message translates to:
  /// **'Background color'**
  String get screenBackColor;

  /// No description provided for @screenBackOpacity.
  ///
  /// In en, this message translates to:
  /// **'Background Opacity'**
  String get screenBackOpacity;

  /// No description provided for @screenRoundness.
  ///
  /// In en, this message translates to:
  /// **'Roundness'**
  String get screenRoundness;

  /// No description provided for @screenPadding.
  ///
  /// In en, this message translates to:
  /// **'Padding'**
  String get screenPadding;

  /// No description provided for @screenSelectHint.
  ///
  /// In en, this message translates to:
  /// **'Click an element on the screen to change it. Drag elements to move them; they snap to the middle and to each other.'**
  String get screenSelectHint;

  /// No description provided for @screenKindEndChoice.
  ///
  /// In en, this message translates to:
  /// **'Pause Choice Screen'**
  String get screenKindEndChoice;

  /// No description provided for @screenKindSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings Screen'**
  String get screenKindSettings;

  /// No description provided for @screenKindSaves.
  ///
  /// In en, this message translates to:
  /// **'Saved Games Screen'**
  String get screenKindSaves;

  /// No description provided for @screenKindSubtitles.
  ///
  /// In en, this message translates to:
  /// **'Subtitles'**
  String get screenKindSubtitles;

  /// No description provided for @screenCaption.
  ///
  /// In en, this message translates to:
  /// **'Subtitles'**
  String get screenCaption;

  /// No description provided for @screenSampleCaption.
  ///
  /// In en, this message translates to:
  /// **'This is how the *subtitles* look.'**
  String get screenSampleCaption;

  /// No description provided for @screenPresetClassicSubtitles.
  ///
  /// In en, this message translates to:
  /// **'At the Bottom'**
  String get screenPresetClassicSubtitles;

  /// No description provided for @screenKindEndChoiceHint.
  ///
  /// In en, this message translates to:
  /// **'Shown over the last frame when a video waits for an answer (Pause on End).'**
  String get screenKindEndChoiceHint;

  /// No description provided for @screenBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get screenBack;

  /// No description provided for @screenVolume.
  ///
  /// In en, this message translates to:
  /// **'Volume'**
  String get screenVolume;

  /// No description provided for @screenSubtitles.
  ///
  /// In en, this message translates to:
  /// **'Subtitles'**
  String get screenSubtitles;

  /// No description provided for @screenFullScreen.
  ///
  /// In en, this message translates to:
  /// **'Full Screen'**
  String get screenFullScreen;

  /// No description provided for @screenSaves.
  ///
  /// In en, this message translates to:
  /// **'Saved Games'**
  String get screenSaves;

  /// No description provided for @screenOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get screenOn;

  /// No description provided for @screenOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get screenOff;

  /// No description provided for @screenNoSaves.
  ///
  /// In en, this message translates to:
  /// **'No saved games'**
  String get screenNoSaves;

  /// No description provided for @screenSampleSave.
  ///
  /// In en, this message translates to:
  /// **'Saved game, today 21:14'**
  String get screenSampleSave;

  /// No description provided for @screenPresetRowChoices.
  ///
  /// In en, this message translates to:
  /// **'Answers in a Row'**
  String get screenPresetRowChoices;

  /// No description provided for @screenPresetSplitChoices.
  ///
  /// In en, this message translates to:
  /// **'Split Screen'**
  String get screenPresetSplitChoices;

  /// No description provided for @screenPresetPieChoices.
  ///
  /// In en, this message translates to:
  /// **'Pie'**
  String get screenPresetPieChoices;

  /// No description provided for @screenPresetStackedChoices.
  ///
  /// In en, this message translates to:
  /// **'Stacked Bands'**
  String get screenPresetStackedChoices;

  /// No description provided for @screenPresetClassicSettings.
  ///
  /// In en, this message translates to:
  /// **'Classic Settings'**
  String get screenPresetClassicSettings;

  /// No description provided for @screenPresetClassicSaves.
  ///
  /// In en, this message translates to:
  /// **'Classic Saved Games'**
  String get screenPresetClassicSaves;

  /// No description provided for @screenNewChoiceScreen.
  ///
  /// In en, this message translates to:
  /// **'New Choice Screen'**
  String get screenNewChoiceScreen;

  /// No description provided for @screenNewCreditsScreen.
  ///
  /// In en, this message translates to:
  /// **'New Credits Screen'**
  String get screenNewCreditsScreen;

  /// No description provided for @screenKindCredits.
  ///
  /// In en, this message translates to:
  /// **'Credits'**
  String get screenKindCredits;

  /// No description provided for @screenPresetClassicCredits.
  ///
  /// In en, this message translates to:
  /// **'Title and Back'**
  String get screenPresetClassicCredits;

  /// No description provided for @screenCreditsOpens.
  ///
  /// In en, this message translates to:
  /// **'Opens'**
  String get screenCreditsOpens;

  /// No description provided for @screenCreditsNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing yet: pick a video or a credits screen'**
  String get screenCreditsNothing;

  /// No description provided for @issueCreditsUnlinked.
  ///
  /// In en, this message translates to:
  /// **'The Credits button opens nothing (link a video or a credits screen)'**
  String get issueCreditsUnlinked;

  /// No description provided for @screenNewEndChoiceScreen.
  ///
  /// In en, this message translates to:
  /// **'New Pause Choice Screen'**
  String get screenNewEndChoiceScreen;

  /// No description provided for @screenNewScreenName.
  ///
  /// In en, this message translates to:
  /// **'{kind} {number}'**
  String screenNewScreenName(String kind, int number);

  /// No description provided for @screenRename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get screenRename;

  /// No description provided for @screenDeleteScreen.
  ///
  /// In en, this message translates to:
  /// **'Delete Screen'**
  String get screenDeleteScreen;

  /// No description provided for @screenNotUsed.
  ///
  /// In en, this message translates to:
  /// **'not used'**
  String get screenNotUsed;

  /// No description provided for @screenNameHint.
  ///
  /// In en, this message translates to:
  /// **'Screen name'**
  String get screenNameHint;

  /// No description provided for @screenRequiredElement.
  ///
  /// In en, this message translates to:
  /// **'This screen needs it, so it can\'t be removed.'**
  String get screenRequiredElement;

  /// No description provided for @screenLayout.
  ///
  /// In en, this message translates to:
  /// **'Layout'**
  String get screenLayout;

  /// No description provided for @screenLayoutVertical.
  ///
  /// In en, this message translates to:
  /// **'One under another'**
  String get screenLayoutVertical;

  /// No description provided for @screenLayoutHorizontal.
  ///
  /// In en, this message translates to:
  /// **'Side by side'**
  String get screenLayoutHorizontal;

  /// No description provided for @screenLayoutColumns.
  ///
  /// In en, this message translates to:
  /// **'Full screen, in columns'**
  String get screenLayoutColumns;

  /// No description provided for @screenLayoutRows.
  ///
  /// In en, this message translates to:
  /// **'Full screen, in bands'**
  String get screenLayoutRows;

  /// No description provided for @screenLayoutRadial.
  ///
  /// In en, this message translates to:
  /// **'Full screen, as a pie'**
  String get screenLayoutRadial;

  /// No description provided for @screenTimerMode.
  ///
  /// In en, this message translates to:
  /// **'Runs Down'**
  String get screenTimerMode;

  /// No description provided for @screenTimerToStart.
  ///
  /// In en, this message translates to:
  /// **'To the left'**
  String get screenTimerToStart;

  /// No description provided for @screenTimerToMiddle.
  ///
  /// In en, this message translates to:
  /// **'To the middle'**
  String get screenTimerToMiddle;

  /// No description provided for @screenTimerFromMiddle.
  ///
  /// In en, this message translates to:
  /// **'From the middle'**
  String get screenTimerFromMiddle;

  /// No description provided for @screenThickness.
  ///
  /// In en, this message translates to:
  /// **'Thickness'**
  String get screenThickness;

  /// No description provided for @screenBarColor.
  ///
  /// In en, this message translates to:
  /// **'Bar colour'**
  String get screenBarColor;

  /// No description provided for @screenTrackColor.
  ///
  /// In en, this message translates to:
  /// **'Track colour'**
  String get screenTrackColor;

  /// No description provided for @screenBlur.
  ///
  /// In en, this message translates to:
  /// **'Blur'**
  String get screenBlur;

  /// No description provided for @screenFont.
  ///
  /// In en, this message translates to:
  /// **'Font'**
  String get screenFont;

  /// No description provided for @screenBuiltInFonts.
  ///
  /// In en, this message translates to:
  /// **'Fonts that come with Nutria FMV'**
  String get screenBuiltInFonts;

  /// No description provided for @screenImportedFonts.
  ///
  /// In en, this message translates to:
  /// **'Imported fonts'**
  String get screenImportedFonts;

  /// No description provided for @screenFullScreenPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview in the window (Esc closes it)'**
  String get screenFullScreenPreview;

  /// No description provided for @screenPlayback.
  ///
  /// In en, this message translates to:
  /// **'Play the answers as the viewer sees them, from when they appear (pick with the mouse, the arrows and Enter, or 1 to 9)'**
  String get screenPlayback;

  /// No description provided for @screenStopPlayback.
  ///
  /// In en, this message translates to:
  /// **'Stop playing'**
  String get screenStopPlayback;

  /// No description provided for @screenRealFullScreenPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview in full screen (Esc closes it)'**
  String get screenRealFullScreenPreview;

  /// No description provided for @screenBackdropNode.
  ///
  /// In en, this message translates to:
  /// **'Selected node'**
  String get screenBackdropNode;

  /// No description provided for @screenPreviewSettings.
  ///
  /// In en, this message translates to:
  /// **'Preview Settings'**
  String get screenPreviewSettings;

  /// No description provided for @screenPercentNote.
  ///
  /// In en, this message translates to:
  /// **'Numbers are percentages of the screen: widths of its width, other sizes of its height.'**
  String get screenPercentNote;

  /// No description provided for @screenText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get screenText;

  /// No description provided for @screenImage.
  ///
  /// In en, this message translates to:
  /// **'Image'**
  String get screenImage;

  /// No description provided for @screenPicture.
  ///
  /// In en, this message translates to:
  /// **'Image file'**
  String get screenPicture;

  /// No description provided for @screenNoPicture.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get screenNoPicture;

  /// No description provided for @screenBackdrop.
  ///
  /// In en, this message translates to:
  /// **'Behind'**
  String get screenBackdrop;

  /// No description provided for @screenBackdropNone.
  ///
  /// In en, this message translates to:
  /// **'Solid color'**
  String get screenBackdropNone;

  /// No description provided for @screenBackdropFrame.
  ///
  /// In en, this message translates to:
  /// **'Video player\'s frame'**
  String get screenBackdropFrame;

  /// No description provided for @screenBackdropFrameMissing.
  ///
  /// In en, this message translates to:
  /// **'open the designer while the video player shows a video'**
  String get screenBackdropFrameMissing;

  /// No description provided for @screenBackdropNodeMissing.
  ///
  /// In en, this message translates to:
  /// **'select a video node on the story graph first'**
  String get screenBackdropNodeMissing;

  /// No description provided for @screenOverlayNote.
  ///
  /// In en, this message translates to:
  /// **'On a choice screen the background goes over the video: an image with see-through parts can frame it.'**
  String get screenOverlayNote;

  /// No description provided for @screenFadeIn.
  ///
  /// In en, this message translates to:
  /// **'Fade In (s)'**
  String get screenFadeIn;

  /// No description provided for @screenFadeInNote.
  ///
  /// In en, this message translates to:
  /// **'When a video waits for an answer with no time to choose before its end, the fade starts this long before the end.'**
  String get screenFadeInNote;

  /// No description provided for @screenFadeOut.
  ///
  /// In en, this message translates to:
  /// **'Fade Out (s)'**
  String get screenFadeOut;

  /// No description provided for @screenEntrance.
  ///
  /// In en, this message translates to:
  /// **'Comes In'**
  String get screenEntrance;

  /// No description provided for @screenEntranceFade.
  ///
  /// In en, this message translates to:
  /// **'Fading'**
  String get screenEntranceFade;

  /// No description provided for @screenEntranceSlideUp.
  ///
  /// In en, this message translates to:
  /// **'Rising'**
  String get screenEntranceSlideUp;

  /// No description provided for @screenEntranceZoom.
  ///
  /// In en, this message translates to:
  /// **'Growing'**
  String get screenEntranceZoom;

  /// No description provided for @screenEffect.
  ///
  /// In en, this message translates to:
  /// **'Effect'**
  String get screenEffect;

  /// No description provided for @screenEffects.
  ///
  /// In en, this message translates to:
  /// **'Effects (applied from the top)'**
  String get screenEffects;

  /// No description provided for @screenAddEffect.
  ///
  /// In en, this message translates to:
  /// **'Add Effect'**
  String get screenAddEffect;

  /// No description provided for @screenEffectAmount.
  ///
  /// In en, this message translates to:
  /// **'Strength'**
  String get screenEffectAmount;

  /// No description provided for @screenEffectToggle.
  ///
  /// In en, this message translates to:
  /// **'Turn on or off'**
  String get screenEffectToggle;

  /// No description provided for @screenEffectRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove effect'**
  String get screenEffectRemove;

  /// No description provided for @screenEffectNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get screenEffectNone;

  /// No description provided for @screenEffectDarken.
  ///
  /// In en, this message translates to:
  /// **'Darken the video'**
  String get screenEffectDarken;

  /// No description provided for @screenEffectBlur.
  ///
  /// In en, this message translates to:
  /// **'Blur the video'**
  String get screenEffectBlur;

  /// No description provided for @screenEffectVignette.
  ///
  /// In en, this message translates to:
  /// **'Dark edges'**
  String get screenEffectVignette;

  /// No description provided for @screenEffectPulse.
  ///
  /// In en, this message translates to:
  /// **'Answers breathe'**
  String get screenEffectPulse;

  /// No description provided for @screenEffectGlitch.
  ///
  /// In en, this message translates to:
  /// **'Glitch'**
  String get screenEffectGlitch;

  /// No description provided for @screenEffectWiggle.
  ///
  /// In en, this message translates to:
  /// **'Answers wiggle'**
  String get screenEffectWiggle;

  /// No description provided for @screenEffectThrob.
  ///
  /// In en, this message translates to:
  /// **'Throb'**
  String get screenEffectThrob;

  /// No description provided for @screenEffectSpeed.
  ///
  /// In en, this message translates to:
  /// **'Speed: {bpm} BPM'**
  String screenEffectSpeed(Object bpm);

  /// No description provided for @screenRotation.
  ///
  /// In en, this message translates to:
  /// **'Rotation (°)'**
  String get screenRotation;

  /// No description provided for @overrideChoiceScreen.
  ///
  /// In en, this message translates to:
  /// **'Choice Screen'**
  String get overrideChoiceScreen;

  /// No description provided for @overrideEndChoiceScreen.
  ///
  /// In en, this message translates to:
  /// **'Pause Choice Screen'**
  String get overrideEndChoiceScreen;

  /// No description provided for @logicProblemNoVariable.
  ///
  /// In en, this message translates to:
  /// **'Pick a variable.'**
  String get logicProblemNoVariable;

  /// No description provided for @logicProblemUnknownVariable.
  ///
  /// In en, this message translates to:
  /// **'This variable was deleted.'**
  String get logicProblemUnknownVariable;

  /// No description provided for @logicProblemWrongOperation.
  ///
  /// In en, this message translates to:
  /// **'This doesn’t work on this kind of variable.'**
  String get logicProblemWrongOperation;

  /// No description provided for @logicProblemNoConditions.
  ///
  /// In en, this message translates to:
  /// **'Add a condition.'**
  String get logicProblemNoConditions;

  /// No description provided for @logicProblemEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter a value. Without one, nothing changes.'**
  String get logicProblemEmpty;

  /// No description provided for @logicProblemExpression.
  ///
  /// In en, this message translates to:
  /// **'This value can’t be read, or is the wrong kind (number or true/false).'**
  String get logicProblemExpression;

  /// No description provided for @logicProblemUnknownName.
  ///
  /// In en, this message translates to:
  /// **'There is no variable called {name}.'**
  String logicProblemUnknownName(String name);

  /// No description provided for @prefAllowNoBrainers.
  ///
  /// In en, this message translates to:
  /// **'Allow No-Brainers'**
  String get prefAllowNoBrainers;

  /// No description provided for @prefAllowNoBrainersNote.
  ///
  /// In en, this message translates to:
  /// **'Branched nodes may offer a single answer.'**
  String get prefAllowNoBrainersNote;

  /// No description provided for @prefGroupAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get prefGroupAppearance;

  /// No description provided for @prefGroupCanvas.
  ///
  /// In en, this message translates to:
  /// **'Canvas'**
  String get prefGroupCanvas;

  /// No description provided for @prefGroupStory.
  ///
  /// In en, this message translates to:
  /// **'Story Logic'**
  String get prefGroupStory;

  /// No description provided for @prefGroupMedia.
  ///
  /// In en, this message translates to:
  /// **'Media'**
  String get prefGroupMedia;

  /// No description provided for @notifyExportSingleChoice.
  ///
  /// In en, this message translates to:
  /// **'Exported, but some questions have a single answer. Allow them with Preferences > Allow No-Brainers.'**
  String get notifyExportSingleChoice;

  /// No description provided for @notifyExportLogicIssues.
  ///
  /// In en, this message translates to:
  /// **'Some logic nodes have problems; the Player will skip what they do'**
  String get notifyExportLogicIssues;

  /// No description provided for @contextSimpleVideoNode.
  ///
  /// In en, this message translates to:
  /// **'Simple Video'**
  String get contextSimpleVideoNode;

  /// No description provided for @dialogUnsavedChanges.
  ///
  /// In en, this message translates to:
  /// **'Save the changes to this project?'**
  String get dialogUnsavedChanges;

  /// No description provided for @dialogSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get dialogSave;

  /// No description provided for @dialogDontSave.
  ///
  /// In en, this message translates to:
  /// **'Don\'t Save'**
  String get dialogDontSave;

  /// No description provided for @essentialsCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get essentialsCancel;

  /// No description provided for @editDeleteSelectedNodes.
  ///
  /// In en, this message translates to:
  /// **'Delete Selected Node(s)'**
  String get editDeleteSelectedNodes;

  /// No description provided for @editDisconnectNodes.
  ///
  /// In en, this message translates to:
  /// **'Disconnect Selected Node(s)'**
  String get editDisconnectNodes;

  /// No description provided for @editRenameNode.
  ///
  /// In en, this message translates to:
  /// **'Rename Node'**
  String get editRenameNode;

  /// No description provided for @nodeRename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get nodeRename;

  /// No description provided for @contextComment.
  ///
  /// In en, this message translates to:
  /// **'Comment'**
  String get contextComment;

  /// No description provided for @nodeAddComment.
  ///
  /// In en, this message translates to:
  /// **'Add Comment'**
  String get nodeAddComment;

  /// No description provided for @commentEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit Comment'**
  String get commentEdit;

  /// No description provided for @commentDetach.
  ///
  /// In en, this message translates to:
  /// **'Detach from Node'**
  String get commentDetach;

  /// No description provided for @commentHint.
  ///
  /// In en, this message translates to:
  /// **'Comment…'**
  String get commentHint;

  /// No description provided for @nodeRenameHint.
  ///
  /// In en, this message translates to:
  /// **'Node name'**
  String get nodeRenameHint;

  /// No description provided for @nodeOriginDefaultName.
  ///
  /// In en, this message translates to:
  /// **'Origin Node'**
  String get nodeOriginDefaultName;

  /// No description provided for @nodeQuestion.
  ///
  /// In en, this message translates to:
  /// **'Question'**
  String get nodeQuestion;

  /// No description provided for @nodeQuestionHint.
  ///
  /// In en, this message translates to:
  /// **'Question'**
  String get nodeQuestionHint;

  /// No description provided for @editRedo.
  ///
  /// In en, this message translates to:
  /// **'Redo'**
  String get editRedo;

  /// No description provided for @editCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get editCopy;

  /// No description provided for @editCut.
  ///
  /// In en, this message translates to:
  /// **'Cut'**
  String get editCut;

  /// No description provided for @windowMinimize.
  ///
  /// In en, this message translates to:
  /// **'Minimize'**
  String get windowMinimize;

  /// No description provided for @windowMaximize.
  ///
  /// In en, this message translates to:
  /// **'Maximize'**
  String get windowMaximize;

  /// No description provided for @windowRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get windowRestore;

  /// No description provided for @windowClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get windowClose;

  /// No description provided for @editPaste.
  ///
  /// In en, this message translates to:
  /// **'Paste'**
  String get editPaste;

  /// No description provided for @editDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get editDuplicate;

  /// No description provided for @editSelectAll.
  ///
  /// In en, this message translates to:
  /// **'Select All'**
  String get editSelectAll;

  /// No description provided for @editCollapseAll.
  ///
  /// In en, this message translates to:
  /// **'Collapse All Nodes'**
  String get editCollapseAll;

  /// No description provided for @editToggleGridSnapping.
  ///
  /// In en, this message translates to:
  /// **'Toggle Grid Snapping'**
  String get editToggleGridSnapping;

  /// No description provided for @editUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get editUndo;

  /// No description provided for @essentialsNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get essentialsNo;

  /// No description provided for @essentialsYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get essentialsYes;

  /// No description provided for @fileExit.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get fileExit;

  /// No description provided for @fileExportProject.
  ///
  /// In en, this message translates to:
  /// **'Export Project'**
  String get fileExportProject;

  /// No description provided for @fileLoadProject.
  ///
  /// In en, this message translates to:
  /// **'Load Project'**
  String get fileLoadProject;

  /// No description provided for @fileNewProject.
  ///
  /// In en, this message translates to:
  /// **'New Project'**
  String get fileNewProject;

  /// No description provided for @fileSaveProject.
  ///
  /// In en, this message translates to:
  /// **'Save Project'**
  String get fileSaveProject;

  /// No description provided for @fileSaveProjectAs.
  ///
  /// In en, this message translates to:
  /// **'Save Project as'**
  String get fileSaveProjectAs;

  /// No description provided for @helpAbout.
  ///
  /// In en, this message translates to:
  /// **'About Nutria FMV Maker'**
  String get helpAbout;

  /// No description provided for @helpDocumentation.
  ///
  /// In en, this message translates to:
  /// **'Documentation'**
  String get helpDocumentation;

  /// No description provided for @helpGithub.
  ///
  /// In en, this message translates to:
  /// **'Github'**
  String get helpGithub;

  /// No description provided for @infoProjectDescription.
  ///
  /// In en, this message translates to:
  /// **'«Nutria FMV Maker» is an in-the-making free/open-source Flutter project aiming to make the process of creating interactive movie experiences more accessible, published under the GPLv3 license.'**
  String get infoProjectDescription;

  /// No description provided for @menuBarEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get menuBarEdit;

  /// No description provided for @menuBarFile.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get menuBarFile;

  /// No description provided for @menuBarHelp.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get menuBarHelp;

  /// No description provided for @menuBarView.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get menuBarView;

  /// No description provided for @menuBarPlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get menuBarPlay;

  /// No description provided for @playFromStart.
  ///
  /// In en, this message translates to:
  /// **'Play from Start'**
  String get playFromStart;

  /// No description provided for @playFromSelected.
  ///
  /// In en, this message translates to:
  /// **'Play from Selected Node'**
  String get playFromSelected;

  /// No description provided for @nodePlayFromHere.
  ///
  /// In en, this message translates to:
  /// **'Play from Here'**
  String get nodePlayFromHere;

  /// No description provided for @nodeMakeConditional.
  ///
  /// In en, this message translates to:
  /// **'Make Answer Conditional'**
  String get nodeMakeConditional;

  /// No description provided for @nodeRemoveCondition.
  ///
  /// In en, this message translates to:
  /// **'Remove Condition'**
  String get nodeRemoveCondition;

  /// No description provided for @choiceConditionHint.
  ///
  /// In en, this message translates to:
  /// **'Offered when… (e.g. coins > 2)'**
  String get choiceConditionHint;

  /// No description provided for @choiceConditionTooltip.
  ///
  /// In en, this message translates to:
  /// **'The answer is offered only while this holds. Variables, and/or/not, and visited(\"node name\")'**
  String get choiceConditionTooltip;

  /// No description provided for @logicProblemUnknownNode.
  ///
  /// In en, this message translates to:
  /// **'No node is called “{name}” (or more than one is)'**
  String logicProblemUnknownNode(String name);

  /// No description provided for @playStop.
  ///
  /// In en, this message translates to:
  /// **'Stop (Esc)'**
  String get playStop;

  /// No description provided for @playRestart.
  ///
  /// In en, this message translates to:
  /// **'Play Again'**
  String get playRestart;

  /// No description provided for @playFullScreen.
  ///
  /// In en, this message translates to:
  /// **'Full Screen (F11)'**
  String get playFullScreen;

  /// No description provided for @playHideInfo.
  ///
  /// In en, this message translates to:
  /// **'Hide the Node and Variables'**
  String get playHideInfo;

  /// No description provided for @playShowInfo.
  ///
  /// In en, this message translates to:
  /// **'Show the Node and Variables'**
  String get playShowInfo;

  /// No description provided for @playMainMenu.
  ///
  /// In en, this message translates to:
  /// **'Main menu'**
  String get playMainMenu;

  /// No description provided for @playNoVariables.
  ///
  /// In en, this message translates to:
  /// **'No variables'**
  String get playNoVariables;

  /// No description provided for @notifyNothingToPlay.
  ///
  /// In en, this message translates to:
  /// **'Nothing to play: connect a node to the origin node.'**
  String get notifyNothingToPlay;

  /// No description provided for @fileOpenRecent.
  ///
  /// In en, this message translates to:
  /// **'Open Recent'**
  String get fileOpenRecent;

  /// No description provided for @fileNoRecent.
  ///
  /// In en, this message translates to:
  /// **'No Recent Projects'**
  String get fileNoRecent;

  /// No description provided for @fileClearRecent.
  ///
  /// In en, this message translates to:
  /// **'Clear the List'**
  String get fileClearRecent;

  /// No description provided for @notifyRecentMissing.
  ///
  /// In en, this message translates to:
  /// **'{fileName} couldn\'t be opened, so it was taken off the recent projects.'**
  String notifyRecentMissing(String fileName);

  /// No description provided for @nodeConvertToBranching.
  ///
  /// In en, this message translates to:
  /// **'Convert to Branching Node'**
  String get nodeConvertToBranching;

  /// No description provided for @nodeConvertToSimple.
  ///
  /// In en, this message translates to:
  /// **'Convert to Simple Video Node'**
  String get nodeConvertToSimple;

  /// No description provided for @nodeNoVideo.
  ///
  /// In en, this message translates to:
  /// **'No Video'**
  String get nodeNoVideo;

  /// No description provided for @nodeThumbnailError.
  ///
  /// In en, this message translates to:
  /// **'No thumbnail'**
  String get nodeThumbnailError;

  /// No description provided for @notifyExportWarnings.
  ///
  /// In en, this message translates to:
  /// **'Exported with {count} warnings (missing videos or unconnected choices)'**
  String notifyExportWarnings(int count);

  /// No description provided for @notifyExported.
  ///
  /// In en, this message translates to:
  /// **'Exported {fileName}'**
  String notifyExported(String fileName);

  /// No description provided for @notifyFileError.
  ///
  /// In en, this message translates to:
  /// **'Could not access {path}'**
  String notifyFileError(String path);

  /// No description provided for @notifyInvalidProject.
  ///
  /// In en, this message translates to:
  /// **'Not a valid project file'**
  String get notifyInvalidProject;

  /// No description provided for @notifyNewerProject.
  ///
  /// In en, this message translates to:
  /// **'This project was made with a newer version of Nutria FMV Maker'**
  String get notifyNewerProject;

  /// No description provided for @notifyOldProject.
  ///
  /// In en, this message translates to:
  /// **'This project was made with an older version and can\'t be opened'**
  String get notifyOldProject;

  /// No description provided for @notifySaved.
  ///
  /// In en, this message translates to:
  /// **'Saved {fileName}'**
  String notifySaved(String fileName);

  /// No description provided for @originProjectDescription.
  ///
  /// In en, this message translates to:
  /// **'Project Description'**
  String get originProjectDescription;

  /// No description provided for @originProjectTitle.
  ///
  /// In en, this message translates to:
  /// **'Project Title'**
  String get originProjectTitle;

  /// No description provided for @overrideDefaultSelection.
  ///
  /// In en, this message translates to:
  /// **'Default Selection'**
  String get overrideDefaultSelection;

  /// No description provided for @overrideDefaultSelection_First.
  ///
  /// In en, this message translates to:
  /// **'First'**
  String get overrideDefaultSelection_First;

  /// No description provided for @overrideDefaultSelection_Last.
  ///
  /// In en, this message translates to:
  /// **'Last'**
  String get overrideDefaultSelection_Last;

  /// No description provided for @overrideDefaultSelection_LastSelected.
  ///
  /// In en, this message translates to:
  /// **'Last Selected'**
  String get overrideDefaultSelection_LastSelected;

  /// No description provided for @overrideDefaultSelection_Random.
  ///
  /// In en, this message translates to:
  /// **'Random'**
  String get overrideDefaultSelection_Random;

  /// No description provided for @overrideDefaultSelection_Specified.
  ///
  /// In en, this message translates to:
  /// **'Specified'**
  String get overrideDefaultSelection_Specified;

  /// No description provided for @overridePauseOnEnd.
  ///
  /// In en, this message translates to:
  /// **'Pause on End'**
  String get overridePauseOnEnd;

  /// No description provided for @overrideSelectionTime.
  ///
  /// In en, this message translates to:
  /// **'Selection Time'**
  String get overrideSelectionTime;

  /// No description provided for @overrideShowTimer.
  ///
  /// In en, this message translates to:
  /// **'Show Timer'**
  String get overrideShowTimer;

  /// No description provided for @overrideShowQuestion.
  ///
  /// In en, this message translates to:
  /// **'Show Question'**
  String get overrideShowQuestion;

  /// No description provided for @overrideVideoFit.
  ///
  /// In en, this message translates to:
  /// **'Video Fit'**
  String get overrideVideoFit;

  /// No description provided for @overrideVideoFit_Fill.
  ///
  /// In en, this message translates to:
  /// **'Fill'**
  String get overrideVideoFit_Fill;

  /// No description provided for @overrideVideoFit_FillHeight.
  ///
  /// In en, this message translates to:
  /// **'Fill Height'**
  String get overrideVideoFit_FillHeight;

  /// No description provided for @overrideVideoFit_FillWidth.
  ///
  /// In en, this message translates to:
  /// **'Fill Width'**
  String get overrideVideoFit_FillWidth;

  /// No description provided for @overrideVideoFit_Fit.
  ///
  /// In en, this message translates to:
  /// **'Fit'**
  String get overrideVideoFit_Fit;

  /// No description provided for @overrideVideoFit_Stretch.
  ///
  /// In en, this message translates to:
  /// **'Stretch'**
  String get overrideVideoFit_Stretch;

  /// No description provided for @prefDefaultNodeType.
  ///
  /// In en, this message translates to:
  /// **'New Video Nodes'**
  String get prefDefaultNodeType;

  /// No description provided for @prefGridSize.
  ///
  /// In en, this message translates to:
  /// **'Grid Size'**
  String get prefGridSize;

  /// No description provided for @prefGridSnapping.
  ///
  /// In en, this message translates to:
  /// **'Grid Snapping'**
  String get prefGridSnapping;

  /// No description provided for @prefNoodleCurved.
  ///
  /// In en, this message translates to:
  /// **'Curved'**
  String get prefNoodleCurved;

  /// No description provided for @prefNoodleStraight.
  ///
  /// In en, this message translates to:
  /// **'Straight'**
  String get prefNoodleStraight;

  /// No description provided for @prefNoodleStyle.
  ///
  /// In en, this message translates to:
  /// **'Connections'**
  String get prefNoodleStyle;

  /// No description provided for @statusUnsavedFile.
  ///
  /// In en, this message translates to:
  /// **'Unsaved File'**
  String get statusUnsavedFile;

  /// No description provided for @statusShowNotifications.
  ///
  /// In en, this message translates to:
  /// **'Show All Notifications…'**
  String get statusShowNotifications;

  /// No description provided for @statusNotificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get statusNotificationsTitle;

  /// No description provided for @statusNoNotifications.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet.'**
  String get statusNoNotifications;

  /// No description provided for @videoMetadataDateCreated.
  ///
  /// In en, this message translates to:
  /// **'Date Created'**
  String get videoMetadataDateCreated;

  /// No description provided for @videoMetadataDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get videoMetadataDuration;

  /// No description provided for @videoMetadataFilePath.
  ///
  /// In en, this message translates to:
  /// **'File Path'**
  String get videoMetadataFilePath;

  /// No description provided for @videoMetadataFileSize.
  ///
  /// In en, this message translates to:
  /// **'File Size'**
  String get videoMetadataFileSize;

  /// No description provided for @videoMetadataFilename.
  ///
  /// In en, this message translates to:
  /// **'Filename'**
  String get videoMetadataFilename;

  /// No description provided for @videoMetadataFrameRate.
  ///
  /// In en, this message translates to:
  /// **'Frame Rate'**
  String get videoMetadataFrameRate;

  /// No description provided for @videoMetadataNamesBytes.
  ///
  /// In en, this message translates to:
  /// **'Bytes'**
  String get videoMetadataNamesBytes;

  /// No description provided for @videoMetadataNamesFps.
  ///
  /// In en, this message translates to:
  /// **'fps'**
  String get videoMetadataNamesFps;

  /// No description provided for @videoMetadataNamesGigabytes.
  ///
  /// In en, this message translates to:
  /// **'GB'**
  String get videoMetadataNamesGigabytes;

  /// No description provided for @videoMetadataNamesKilobytes.
  ///
  /// In en, this message translates to:
  /// **'KB'**
  String get videoMetadataNamesKilobytes;

  /// No description provided for @videoMetadataNamesMegabytes.
  ///
  /// In en, this message translates to:
  /// **'MB'**
  String get videoMetadataNamesMegabytes;

  /// No description provided for @videoMetadataResolution.
  ///
  /// In en, this message translates to:
  /// **'Resolution'**
  String get videoMetadataResolution;

  /// No description provided for @videoNodeChoice.
  ///
  /// In en, this message translates to:
  /// **'Option'**
  String get videoNodeChoice;

  /// No description provided for @viewCustomTheme.
  ///
  /// In en, this message translates to:
  /// **'Custom Theme'**
  String get viewCustomTheme;

  /// No description provided for @viewDarkTheme.
  ///
  /// In en, this message translates to:
  /// **'Dark Theme'**
  String get viewDarkTheme;

  /// No description provided for @viewLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get viewLanguage;

  /// No description provided for @viewLightTheme.
  ///
  /// In en, this message translates to:
  /// **'Light Theme'**
  String get viewLightTheme;

  /// No description provided for @viewProperties.
  ///
  /// In en, this message translates to:
  /// **'Properties Section'**
  String get viewProperties;

  /// No description provided for @viewFrameAll.
  ///
  /// In en, this message translates to:
  /// **'Frame All Nodes'**
  String get viewFrameAll;

  /// No description provided for @viewFrameSelected.
  ///
  /// In en, this message translates to:
  /// **'Frame Selected Nodes'**
  String get viewFrameSelected;

  /// No description provided for @viewTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get viewTheme;

  /// No description provided for @viewVideoPlayer.
  ///
  /// In en, this message translates to:
  /// **'Inspector Section'**
  String get viewVideoPlayer;

  /// No description provided for @imageDimensions.
  ///
  /// In en, this message translates to:
  /// **'Dimensions'**
  String get imageDimensions;

  /// No description provided for @imageChannels.
  ///
  /// In en, this message translates to:
  /// **'Channels'**
  String get imageChannels;

  /// No description provided for @imageChannelsGray.
  ///
  /// In en, this message translates to:
  /// **'Grayscale'**
  String get imageChannelsGray;

  /// No description provided for @imageChannelsGrayAlpha.
  ///
  /// In en, this message translates to:
  /// **'Grayscale + alpha'**
  String get imageChannelsGrayAlpha;

  /// No description provided for @imageChannelsIndexed.
  ///
  /// In en, this message translates to:
  /// **'Indexed (palette)'**
  String get imageChannelsIndexed;

  /// No description provided for @filterAllFiles.
  ///
  /// In en, this message translates to:
  /// **'All files'**
  String get filterAllFiles;

  /// No description provided for @filterSupportedFiles.
  ///
  /// In en, this message translates to:
  /// **'Supported files'**
  String get filterSupportedFiles;

  /// No description provided for @filterVideoFiles.
  ///
  /// In en, this message translates to:
  /// **'Video files'**
  String get filterVideoFiles;

  /// No description provided for @filterAudioFiles.
  ///
  /// In en, this message translates to:
  /// **'Audio files'**
  String get filterAudioFiles;

  /// No description provided for @filterImageFiles.
  ///
  /// In en, this message translates to:
  /// **'Image files'**
  String get filterImageFiles;

  /// No description provided for @filterSubtitleFiles.
  ///
  /// In en, this message translates to:
  /// **'Subtitle files'**
  String get filterSubtitleFiles;

  /// No description provided for @filterFontFiles.
  ///
  /// In en, this message translates to:
  /// **'Font files'**
  String get filterFontFiles;

  /// No description provided for @editPlayPause.
  ///
  /// In en, this message translates to:
  /// **'Play / Pause Video'**
  String get editPlayPause;

  /// No description provided for @tooltipPickVideo.
  ///
  /// In en, this message translates to:
  /// **'Choose a video'**
  String get tooltipPickVideo;

  /// No description provided for @tooltipNodeSettings.
  ///
  /// In en, this message translates to:
  /// **'Node settings'**
  String get tooltipNodeSettings;

  /// No description provided for @tooltipImportVideos.
  ///
  /// In en, this message translates to:
  /// **'Import media'**
  String get tooltipImportVideos;

  /// No description provided for @tooltipBack5.
  ///
  /// In en, this message translates to:
  /// **'Back 5 seconds (Ctrl+←)'**
  String get tooltipBack5;

  /// No description provided for @tooltipPlayPause.
  ///
  /// In en, this message translates to:
  /// **'Play / pause (Space)'**
  String get tooltipPlayPause;

  /// No description provided for @tooltipForward5.
  ///
  /// In en, this message translates to:
  /// **'Forward 5 seconds (Ctrl+→)'**
  String get tooltipForward5;

  /// No description provided for @tooltipChoicesFromHere.
  ///
  /// In en, this message translates to:
  /// **'Show the choices from this moment on'**
  String get tooltipChoicesFromHere;

  /// No description provided for @tooltipVolume.
  ///
  /// In en, this message translates to:
  /// **'Volume (Ctrl+↑ / Ctrl+↓)'**
  String get tooltipVolume;

  /// No description provided for @tooltipShowLeftPanel.
  ///
  /// In en, this message translates to:
  /// **'Show the side panel (T)'**
  String get tooltipShowLeftPanel;

  /// No description provided for @tooltipShowRightPanel.
  ///
  /// In en, this message translates to:
  /// **'Show the inspector (N)'**
  String get tooltipShowRightPanel;

  /// No description provided for @tooltipResetOverride.
  ///
  /// In en, this message translates to:
  /// **'Use the project setting'**
  String get tooltipResetOverride;

  /// No description provided for @tooltipNodeColor.
  ///
  /// In en, this message translates to:
  /// **'Color {number}'**
  String tooltipNodeColor(int number);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['el', 'en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'el':
      return AppLocalizationsEl();
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
