# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project

Nutria FMV Maker is a GPLv3 Flutter **desktop** app (Windows is the main target) for authoring interactive movies (branching video stories) in a node-graph editor. It is one part of "Nutria FMV":
- **Maker** (this repo): the editor. It saves projects as `.nfmv` and exports playable `.fmv` files.
- **Player** (separate repo, `k-pasta/Nutria_FMV_Player`): plays `.fmv` files.
- **Protocol**: the `.fmv` JSON format shared by both apps.

The Flutter project lives in `nutria_fmv_maker/`, not at the repo root. Run every `flutter`/`dart` command from there; from the root they fail with misleading errors (for example "generate flag not turned on").

The `.fmv` format itself is the pure-Dart package `packages/nutria_fmv_protocol/` (no dependencies, SDK `^3.5` so the Player can use it), which the Maker depends on by path.

How designed screens are drawn is the Flutter package `packages/nutria_fmv_screens/` (`ScreenView` with a `ScreenContent`, answer layouts, timers, blur), shared with the Player so the designer shows exactly what viewers see. Answer input is shared too: `ChoiceInput` (arrows by layout, Enter/Space, 1 to 9; an `actions` stream for a future gamepad) and the fixed looks for hovered, focused, pressed and picked answers. It also ships the five built-in fonts (SIL OFL, with their licences; `builtInFontStyle`, `registerScreenFontLicences`).

Playing a story is the Flutter package `packages/nutria_fmv_playback/`: `PlayerHome` inside `PlayerKeys`, run by `playthroughProvider`. The app provides `storyFilesProvider` and `playerWindowProvider` (full screen and quitting). The Player app is a thin shell around it; the Maker's Play mode uses it too (and the Android app will).

The voting server is `server/` (pure Dart, no dependencies but the protocol; `server/README.md`): the Player opens a room on it, phones vote on the page it serves (`server/web/`, plain HTML and JavaScript). Render runs it from `render.yaml` and `server/Dockerfile`; a push to `main` that changes `server/` or the protocol redeploys it.

The Player gets all three packages from GitHub (`git:` with `path:`), so a push to `main` is what it builds against.

## Commands

```sh
cd nutria_fmv_maker
flutter pub get                    # also regenerates lib/l10n/generated (pubspec has generate: true)
flutter run -d windows
flutter analyze                    # or: dart analyze
flutter test                       # unit + widget tests
flutter test test/features/nodes/node_widgets_test.dart --plain-name "<test name>"
dart run build_runner build --delete-conflicting-outputs   # after changing @riverpod / @freezed / JSON models

# The shared packages (each from nutria_fmv_maker/)
cd ../packages/nutria_fmv_protocol && dart test
cd ../packages/nutria_fmv_screens && flutter test
cd ../packages/nutria_fmv_playback && flutter test
cd ../server && dart test            # the voting server (from the repository's root)

# The Player's runtime, which "Export as a game" copies: builds the Player and puts it
# in windows/runtime (git-ignored; installed next to the Maker's program as runtime/)
powershell -File tool/bundle_runtime.ps1

# New strings in all three languages (see the script for the JSON it takes)
python tool/add_l10n.py strings.json

# The sample projects in ../samples and their media (needs FFmpeg; see samples/README.md)
dart run tool/make_samples.dart

# The README's and website's screenshots (real fonts), into ../docs/screenshots.
# First cut their clips and stills from Big Buck Bunny (needs FFmpeg and the movie
# in ../samples/media; they go to ../samples/media/bbb, not committed):
dart run tool/make_screenshot_media.dart
flutter test integration_test/screenshots_test.dart -d windows

# Linux builds, from Ubuntu 24.04 under WSL2 (or a real machine): the tools and libraries,
# then Flutter and clones of the Maker and Player in ~/nutria (never build the Windows
# checkout from Linux: pub get would rewrite .dart_tool with Linux paths)
sudo bash tool/linux_dev_setup.sh packages && bash tool/linux_dev_setup.sh
# then, in ~/nutria/maker/nutria_fmv_maker after flutter build linux --release:
bash tool/make_appimage.sh 0.3-alpha     # into build/appimage; bundles libmpv, FFmpeg, GTK's modules, libjack

# Frame timings on a generated 300-node project, profile mode, both themes:
flutter drive --profile -d windows --driver=test_driver/perf_driver.dart --target=integration_test/drag_performance_test.dart
# results: build/integration_response_data.json
```

## Releases

- Version: the pubspec's (`0.3.0`) and `kAppVersion`/`kAppVersionSuffix` (`0.3-alpha`), the same in the Player's pubspec. Each alpha raises the number after the period.
- The release workflow (Actions > Release, in each repository) builds Windows and Linux (a `.tar.gz`, and an AppImage made by `tool/make_appimage.sh`, the same script in both repositories) and makes a **draft** release; publishing it is the author's. Release the Player first: the Maker's workflow builds its `main` for the game runtime.
- `NOTICE.txt` (next to the pubspec, in both repositories) and `LICENSE` are installed next to the program. When media_kit's libmpv changes, update the version in `NOTICE.txt`.

## Environment gotchas

- **Generated files are committed**: `*.g.dart`, `*.freezed.dart` (build_runner) and `lib/l10n/generated/` (gen-l10n). Never hand-edit them.
- **Localizations:** `.arb` files are in `lib/l10n/` (`app_en.arb` is the template; also `el`, `fr`). Add every new string to all three. Import `package:nutria_fmv_maker/l10n/generated/app_localizations.dart` (not the old `flutter_gen` synthetic package).
  - If `AppLocalizations` suddenly goes missing, run `flutter pub get`, which regenerates the files.
  - Two Flutter processes on the project at once (VS Code plus a terminal) can delete the folder mid-generation. They can also break Windows builds with "Cannot open source file ... ephemeral\cpp_client_wrapper"; just rerun.
- `MediaKit.ensureInitialized()`, `NativeWindowControls.instance.init()` and a preloaded `SharedPreferences` (overriding `sharedPreferencesProvider`) are required in `main()` before `runApp`.
- **Window frame:** on Windows only, the system title bar is hidden (`window_manager` 0.5; 0.7 pulls in a native C toolchain) and the menu bar acts as it (`services/window_service.dart`, `NutriaWindowButtons`). Closing by any means goes through `AppCommands.exitApp`. Tests get a `FakeWindowControls` (no custom frame unless asked).
- **Free software only** (an F-Droid release is planned): check every new dependency's licence and native parts. On Windows, `gamepads_windows` is pinned to 0.1.4+1 (winmm); later versions need Microsoft's proprietary GameInput SDK.
  - media_kit downloads Microsoft's `d3dcompiler_47.dll`; `windows/CMakeLists.txt` in both apps keeps it out (Windows has its own).
- **No FFmpeg** of our own (on Linux, `fc_native_video_thumbnail` links the system's).
  - Thumbnails come from `fc_native_video_thumbnail` (background thread, queued two at a time).
  - Metadata comes from `media_metadata`.
  - Don't use `media_metadata` for thumbnails: on Windows it runs on the UI thread and freezes the app.
- **Known Flutter Windows engine bug:** a `Tooltip` wrapped around a `Slider` crashes `flutter_windows.dll` when the window is resized. Put tooltips on plain widgets only.
- **Windows clipboard:** it can be "busy" (another app has it open). `SystemClipboardService` retries and never throws; keep it that way.
- **Imports:** use `package:material_ui/material_ui.dart`, not `package:flutter/material.dart` (deprecated in 3.47), and `package:` imports only.

## Architecture

Layers, each depending only on those above it:

```
lib/
  core/       pure Dart (no Flutter, no Riverpod, no IO): the document model and all edit logic
  services/   IO behind small interfaces, each provided by a Riverpod provider (tests override them)
  features/   Riverpod notifiers/selectors (providers/) and the widgets that use them (widgets/)
  ui/         presentational design system: values in, callbacks out. Never imports Riverpod
              (test/ui/ui_widgets_test.dart enforces this) or features/
  app/        app.dart (MaterialApp), app_commands.dart, app_menus.dart, app_shortcuts.dart
```

### Document and undo (`core/`, `features/project/providers/`)
- `ProjectDocument` (freezed, immutable) holds:
  - `nodes` (`Map<String, Node>`) and `edges` (connections are `Edge(from: PortRef, to: PortRef)`, not stored on nodes)
  - `media` (`MediaAsset`, `core/document/media.dart`): imported videos, audio, images, subtitles and fonts, by absolute path. The kind comes from the extension. A video can link a subtitle file (`subtitleId`); linked subtitles aren't listed on their own.
  - `musicTracks` (`MusicTrack`, the Music section): background music nodes pick. The same track goes on across nodes, another crossfades, none fades out. Menus and answer screens have their own `ScreenMusic`.
  - `info` (title and description), `settings` (`VideoSettings`, the defaults of the first color), `colorDefaults` (other colors' defaults), `variables`
  - `Variable` (`core/document/variable.dart`): true/false, number (one type, with optional min and max; rounding is `round(x)` in an expression), text or list (of words). It is exported as `boolean`, `decimal` (every Player reads it), `string` or `list`.
- `Node` is a sealed freezed union:
  - `OriginNode` (exactly one, can't be deleted or copied), `SimpleVideoNode` and `BranchedVideoNode` (a branched node's `question` text shows only while its Show Question setting is on).
  - `ChangeVariableNode` ("Edit Variable"; its value is always an expression) and `CompareNode` (logic nodes; outputs `next`, or `true`/`false`). Their problems come from `core/graph/logic_check.dart`, which uses the protocol's expression parser.
  - A compare node has two tabs (`CompareMode`), each keeping its own content and never converted into the other:
    - Simple: `rows` of `CompareRow` (variable id · `ConditionSign` · one value; `isSingleValue`), all or `matchAny`, edited by `compareRowLines` (`condition_editor.dart`);
    - Script: one `expression`.

    `compareExpressionOf` (`core/graph/condition_rows.dart`) gives what it tests as one expression, for checks, export and play. A bare word in a text or list row is a text (`isBareWordText`). `compareRowsFrom` reads an expression as rows (older projects, Twine) when it can.
  - Text and list values (Set, Add Item) that aren't a text expression (`fmvTextExpression`: quoted, or a function) are plain text with `$name`, as the Player takes them; the field draws them so (`textValue`).
  - The expression language takes Twine's ways of writing too (`$name`, `is`, `gte`, `≥`, `%`) and the functions in the protocol's `fmvFunctions`.
  - `CommentNode` (never exported). With `attachedTo` it is drawn above that node by `CommentFrame` and takes its width; its own position is then unused.
  - A branched node has `choices`; each choice's `id` is also its output port key.
  - A choice can have a `condition` (an expression, offered only while true; `null` means always). It is a field above the answer, in the node (`NodeLayout.answerTop` counts its measured height). Making the answer conditional (its right-click menu) focuses it through `openConditionProvider`; leaving it empty takes the condition away. Expressions can say `visited("node name")` for video and logic nodes with unique names (`visitableNodes`); the exporter rewrites the names to exported ids (`fmvRenameVisited`).
  - Each video setting is defined once, as a `VideoSetting` (`core/document/video_settings.dart`): to add one, add its fields, its enum value, its `VideoSetting` and its row (`VideoSettingRows`); overriding, comparing and exporting per node follow.
  - Per-node `VideoSettingsOverride` overrides the project settings (or the node's color's defaults). Everything a video node can set is a setting: playback, Show Question, its music track (`musicTrackId`: a track, `kKeepMusic` or `kNoMusicTrack`), the answer screen. `kFmvSettingTypes` are the ones written as `.fmv` overrides; the exporter resolves the rest per node.
- All edits are pure functions in `core/graph/`:
  - `graph_ops.dart`: nodes, edges, choices, media, color defaults
  - `fragment.dart`: copy/paste
  - `variable_ops.dart`: variables
  - `screen_ops.dart`: the designed screens and their shared `styles`
- `documentProvider` (`DocumentNotifier`) is the **only** way to change the document: `apply(label, (doc) => newDoc, {mergeKey})`, or `beginTransaction`, several `apply` calls, then `commit` for a whole gesture.
  - History is snapshot-based (`core/history/document_timeline.dart`).
  - Text fields pass a per-focus `mergeKey`, so one typing session is one undo step.
  - `isDirty` compares document identity with the saved one.
- The editors have one method per user command; each is one undo step. They share `DocumentEditor` (`features/project/providers/document_editor.dart`):
  - `GraphEditor` (`graphEditorProvider`): nodes, edges, the clipboard, overrides, the project, value drags;
  - `ScreenEditor` (`screenEditorProvider`): screens, elements, styles, effects;
  - `MediaEditor` (`mediaEditorProvider`): import, relink, subtitles, music tracks;
  - `VariableEditor` (`variableEditorProvider`).

  Gestures that need state live in their own notifiers (`nodeGestureProvider`, `connectionDragProvider`, `marqueeProvider`).
- **Selectors** (`document_selectors.dart`) give widgets narrow slices: `nodeProvider(id)`, `nodeContentProvider(id)` (the node without its position), `projectDocumentProvider`, and others.
  - Compare documents **by identity**, never with `==`: a freezed deep compare on every frame of a drag is what made dragging slow.
- **Editor-only state** is never saved and never undone: selection, canvas view, connection drag, overlays, panel layout, preferences (persisted in `SharedPreferences`), clipboard state.
- **Recent projects** (`recentProjectsProvider`, File > Open Recent): the last ten opened or saved under a new name, kept in `SharedPreferences`; one that can't be opened is taken off.

### Canvas and nodes
- `CanvasView` is an `InteractiveViewer` with pan and scale turned off, over a 2,000,000px `SizedBox`.
  - Zoom, middle-drag/Shift-drag panning, box selection and animated framing (`CanvasViewController.frame`, `canvas_framing.dart`) are handled by the app.
  - Node positions are relative to `kCanvasCenter`; `CanvasSpace` converts screen positions to canvas positions.
- **Performance-critical node rendering** (`node_layer.dart`):
  - Moving a node rebuilds only its `Positioned`: the content is a cached widget that watches `nodeContentProvider`.
  - Each node is behind a `RepaintBoundary`.
  - Don't add blurred shadows or animated decorations per node or per control. Themes with elevation use `RaisedEdge` (a painted 1px edge) for controls.
  - Check changes with the perf test above; a drag frame should stay well under 16ms build and raster.
- **Geometry** (`features/nodes/node_layout.dart`): `NodeMetrics` and `NodeLayout` compute knot positions from fixed row heights and a cached measurement of the wrapped file name. Widgets and the pure `noodlesFor` (connection lines) both use them, so knots and lines always agree.
- Laid-out node sizes are recorded in `NodeBounds` (no rebuilds) for box selection and framing.
- **To add a node type:** add a variant to `Node`; handle it in the switches the compiler flags (`ports.dart`, `node_registry.dart`, `node_layout.dart`, `fmv_exporter.dart`, `fragment.dart`, `graph_ops.dart`); add a body widget.
- **Screen designer:** `editorViewProvider` swaps the canvas for `ScreensView` (Ctrl+1 / Ctrl+2, or the floating button at the top right) and the right panel for `ScreensSidePanel` (screens, styles, layouts). The left panel then offers only Design, Imported Media and Preferences.
  - `ProjectDocument.screens` is a list of `ScreenDesign`s (id, `ScreenKind`, name). One main menu, pause menu, settings and saves screen; any number of answer screens (`choice`), picked per node by the `choiceScreen` setting, and of credits screens (every project has one, "Made with Nutria FMV", which the default menu's Credits button opens). Answer screens also have fade-in/out, an entrance and an effect.
  - A screen has at most one element of each kind (`canAddScreenElement`), except free `text` and `image` elements (`screenElementRepeats`). An image shows an imported picture (`imageId`; the `.fmv` writes its path, and `ScreenView.imageOf` draws it).
  - Built-in styles (`kDefaultScreenStyles`, the timer's included) can't be deleted; `withRequiredScreens()` adds those an older project lacks.
  - `withRequiredScreens()` keeps what a project must have: the screens (settings and saves once a menu has their buttons) and each screen's `kRequiredScreenElements`, which can't be removed. New projects and loaded files get it.
  - The stage draws with the shared `ScreenView` (`fmvScreenOf` converts a design, `designerContent` gives sample content); `decorate` adds selection and dragging. Element ids are unique across screens, so element ops (`screen_ops.dart`) find the screen themselves.
  - Element positions and sizes are fractions of the screen; style sizes are fractions of its height.
  - `selectedScreenProvider`, `selectedScreenStyleProvider`, `choiceScenarioProvider` (the preview's answer count, long answers, question) and `designerBackdropProvider` (what's shown behind answer screens) are editor-only.
  - The backdrop defaults to the video of the node selected on the story graph (`backdropVideoProvider`); `shownBackdropProvider` falls back to a solid color while there's none. `previewNodeProvider` is read from the selection as it is (the single selected branched node), not tracked by a listener.

### Playback (`packages/nutria_fmv_playback`)
- `PlaythroughNotifier` is the `VideoListener` of the video engine.
  - Positions decide when the answers appear (`fmvAnswersLeadMs` before the end, the rule the designer's preview uses too).
  - The end of a video takes the picked answer (or the default one, or waits with "pause on end"), and `Story.resolve` follows change/compare nodes to the next video.
  - The engine reports a video's end once, and only for the video playing.
- **Ahead of time:** after a video starts, the videos that can come next (`Story.upcoming`, which looks through logic nodes on a copy of the variables) are loaded, so they start without a gap.
- **Saves** store the video node playing and the variables as they were when it started; loading plays that video again.
- **Media** are found by the protocol's `fmvMediaCandidates`, or served from inside a `.fmvpack` over 127.0.0.1 with byte ranges.
- No codegen: providers are plain `Provider`/`NotifierProvider`. The app overrides `storyFilesProvider` and `playerWindowProvider`.

### Play mode (`features/play/`)
- F5 plays the open project (unsaved changes included) from its main menu; Shift+F5, or a node's "Play from Here", straight from that node with the variables at their starting values. The Play menu and the origin's right-click menu ("Play from Start") do the same.
- `PlayModeNotifier.start` exports in memory (`exportFmv(from:)`: the node played from is `001`; `ids` maps editor ids to exported ones) and gives each run its **own `ProviderContainer`** of the playback package's providers, shown by `PlayLayer` through an `UncontrolledProviderScope`. Ending the run disposes it, which stops the engines (`ref.onDispose`). Tests put fake engines in `playOverridesProvider`.
- Media play from their imported paths (`ImportedMedia`); volume, subtitles and saved games are kept in the Maker's preferences (saves per project and starting point).
- While a story plays, the story has the keys (`PlayerKeys`, whose `onBack` makes Escape stop) and the app only `playShortcuts`; `_KeyGuard` stops the rest reaching the editor. The menu bar stays above it unless full screen.
- Stopping selects (and frames) the node that was playing. The corner shows that node's name and the variables (hideable).
- Opening another project ends the run.

### Audience voting
- `ProjectDocument.voting` (`VotingSettings`, the Project section's "Audience voting"): allowed or not, time to vote, when a vote is decided (`VoteDecision`), who settles ties (`VoteTies`). Exported as the optional `"Voting"` key (`FmvVoting`) only when allowed.
- The protocol's `voting.dart` has the rules both sides share (`fmvVoteLeaders`, `fmvBreakTie`, room codes and links) and the messages (`VoteMessage`).
- In the playback package, `audienceProvider` keeps the room (connection, code, phones, counts; reconnects with the room's key), and `PlaythroughNotifier` decides: `settingsOf(node)` drops timers and waits when the story gives time to vote, `_closeVote` takes the most votes or settles a tie, `canPick` says when the host may pick. The UI is `ui/audience/` (the corner badge, the room screen with its QR code, the vote status); answer screens draw `ScreenContent.votes` as `VoteMeter`s, and the designer previews sample votes.
- The server's address is `kDefaultVotingServer` (or `NUTRIA_VOTING_SERVER`); `audienceAvailableProvider` turns the feature off (Android, for now).

### File formats
- **`.nfmv`** (`core/serialization/nfmv_codec.dart`): the `ProjectDocument` JSON with `formatVersion` (`kNfmvFormatVersion`), plus media paths relative to the project file.
  - New fields need defaults so older files still load.
  - Older formats are rejected, not migrated, unless an upgrade step is added in `decode` (version 1 to 2 renames `videos` to `media`).
- **`.fmv`**: the format (`FmvProject`: `{ProjectInfo, ProjectSettings, Nodes}`), writing it and lenient reading live in `packages/nutria_fmv_protocol`, shared with the Player.
  - `core/protocol/fmv_exporter.dart` only maps a `ProjectDocument` to an `FmvProject`: nodes reachable from the origin, with sequential ids from `001` (playback starts at the first node), and only connected choices.
  - Any change to the package is a protocol change for both apps; `test/core/golden/` pins the Maker's output.
  - Keep the package Dart 3.5-compatible.
  - Newer optional keys (`question`, `subtitles`, `musicTrack`, "MusicTracks", screen `music`, "Screens", "Variables"; older files' `music`, `pauseMusic`, `menuMusic` are still read by the Player) are written only when set; older Players ignore them. Color defaults are folded into each node's `overrides`.
  - Logic nodes (`"type": "change"`/`"compare"`) need a Player that knows them; `FmvVariableState` is the shared runtime (with `visited` and `visits`, the nodes gone through, and `allows(condition)` for answers), and `parseInlineMarkdown` the shared bold/italic reader. Compare nodes are exported as an `expression` only.
  - The package also has the SubRip parser (`parseSrt`), so both apps read subtitles alike.
  - Variables are exported by name.

### Twine import (File > Import a Twine Story, beta)
- `core/import/twine/`: `readTwineStory` reads Twee (3 and older) or the HTML Twine publishes; `readPassageScript` reads a SugarCube or Harlowe passage (sets, links with their conditions and setters, jumps, prose, what it can't read); `importTwineStory` makes the nodes and `withTwineImport` adds them (one undo step, `GraphEditor.importTwine`).
- A passage is a video node named after it: two or more links (or a conditional one) make a branched node, one a simple node. Its prose and what wasn't understood go into an attached comment. Its changes are Edit Variable nodes in front of it, its conditional jumps Compare nodes (Simple when they read as rows); setter links put Edit Variable nodes between the answer and the target. StoryInit (SugarCube) and `startup` passages (Harlowe) give the variables' starting values.
- `convertTwineExpression` turns Twine's expressions into ours (`$x.includes("a")` → `x contains "a"`, `(round: x)` → `round(x)`, SugarCube's `visited("P")` → `visits("P")` when compared, `visited("P")` when tested alone); `null` when there's no equivalent. Fixtures are in `test/core/twine/`.

### Games (Export > A game for Windows)
- The Player's runtime folder is copied next to the story's bundle (`story.fmvpack`), its program renamed after the story (`gameFileName`). The Player plays a bundle found next to it, and has no "Open a story" button then.
- **The icon** is the image picked in Project Info (`ProjectInfo.iconId`).
  - It is drawn at `kGameIconSizes` by `IconRenderer` (dart:ui) and written, with the story's name, into the program by `WindowsExeResourceWriter` (kernel32 `UpdateResource` over `dart:ffi`; the runner's icon group is 101, US English).
- **The name** goes into the program's version info (`versionResource`). Windows apps keep settings and saves in `%APPDATA%\<CompanyName>\<ProductName>`, so each game has its own folder; changing either name in a `Runner.rc` moves people's settings.
- **The optional `.zip`** is written by the protocol's zip writer, compressed except for the bundle.
- **Without a runtime** (`gameRuntimeProvider`, `runtime/` next to the program), the export dialog explains why games can't be made. It isn't offered off Windows.
- The runtime carries `LICENSE.txt`, `NOTICE.txt` (where the source is) and `THIRD_PARTY_NOTICES.txt`; the GPL requires them.

### UI, theme, shortcuts
- **Theme:** `AppTheme` (`ui/theme/app_theme.dart`) is a `ThemeExtension` holding every color (`c…`) and size (`d…`); widgets read it with `context.appTheme`. Presets are in `app_theme_presets.dart` (dark is the default, light, and "custom", the seed of a future accessible theme).
  - Never hard-code colors or sizes.
  - Node colors are per theme: `theme.swatch(node.swatch)`.
  - Expressions are colored by kind (`cCode…`: variables yellow, signs light green, numbers and true/false purple, quoted text orange, functions teal) by `expressionSpans` (`ui/text/expression_text.dart`), never bold, so they wrap as `NodeMetrics.expressionHeight` measures. Fields that wrap (Script, answer conditions, Edit Variable values) are given exactly that height, so knots below agree; Enter ends the editing, and lines are never stored.
  - Expression fields list what completes the word at the cursor (`completionsAt`: variables with their type, functions, words, node names inside `visited("…")`) in a `CompletionList` overlay: arrows pick, Tab or Enter put it in, Escape closes it. A `completer` swaps what is offered: `VariableField` (one variable's name, `variableNameCompletionsAt`; anything else is an error and is never kept) and story texts after `$` (`dollarCompleter`).
  - Renaming a variable rewrites its uses (`withVariableUsesRenamed`): expressions and `$name` in texts. `VariableEditor.rename` remembers, per typing session, the last usable name, so an empty or taken name on the way loses nothing.
  - `dElevation > 0` turns on shadows on nodes and raised controls.
  - `test/ui/theme_contrast_test.dart` enforces WCAG contrast minimums for each preset.
  - Adding a token means touching the constructor default, the field and `copyWith` in `AppTheme`.
- **Components:** use the `Nutria*` widgets in `ui/widgets/`:
  - `NutriaButton` (give icon-only buttons a `tooltip`; a test checks this) and `NutriaTextField`
  - `NutriaNumberField` (arrows, typing, and dragging its middle sideways; accepts a comma as decimal point; a drag is one undo step via `GraphEditor.beginValueDrag`/`endValueDrag`) and `NutriaSettingRow` (`options` gives a right-click menu of all values)
  - `NutriaContextMenuArea`, `showNutriaChoiceDialog`, and others
  - Dialogs go through `showNutriaModal` (a click outside closes them; a `Dialog` would swallow that click). About, Notifications and Missing files too (`AppCommands._showWindow`): as routes they block the menu bar and close on Escape. There's no in-window modal layer.
  - `NutriaTabArea` (a `FocusScope`) keeps Tab inside one area: each node, each side panel.
- **Help links:** each area of the window (menu bar, story graph, screen designer, both inspectors, each left-panel section, status bar) is a `DocsArea` with its `DocPage` (`app/app_info.dart`): every right-click menu in it ends with "Help: <area>", and empty space offers just that (`NutriaMenuExtras`). The pages are in the website repository (`../website`, `docs/docs/`); a new page there needs its path in `DocPage`.
  - For a setting in any panel, use the rows in `features/project_settings/widgets/setting_rows.dart` (`ChoiceRow`, `SwitchRow`, `NumberRow`, `SearchRow`, `SpacedRows`), which bring the right-click list, undo sessions and override look; the designer's `FractionRow` and `SecondsRow` build on them.
- **Shortcuts:** all commands go through `AppCommands`. The key table is in `app_shortcuts.dart`; the menus show the same activators.
  - `NutriaTextField` swallows every character key and keeps Ctrl+C/X/V/A for its own text, so single-key app shortcuts (T, N, F, Space, …) never fire while typing.
  - `AppShell` takes focus back whenever it falls onto anything enclosing the shell (null, the root, the Navigator's scope, the page's scope) while its page is the top route. Flutter picks which scope depending on where the vanished widget was, e.g. a search list in the overlay drops it on the Navigator's scope; don't go back to listing scopes. Dialogs are routes, so they keep their focus. `test/features/shell/shortcut_focus_test.dart` closes every search list on screen every way and checks a shortcut still works.

## Conventions
- **Comments:** each file starts with a one-line `//` header saying what it's for. Public types and notifier methods get `///` docs. Comment the *why*. No commented-out code or `print`.
- **Widgets:** feature widgets are `ConsumerWidget`s that `ref.watch(...select(...))` narrowly. Each gesture callback calls one notifier or `GraphEditor` method; rules and algorithms belong in `core/` or a notifier.
- **Lints:** `flutter_lints` plus `riverpod_lint` (analyzer plugin), `always_use_package_imports`, `avoid_print`, `directives_ordering`, `prefer_const_constructors`, `prefer_final_locals`, `unawaited_futures`. Keep `flutter analyze` clean.

## Tests
- `test/core/`: pure unit tests. `fixtures.dart` has `storyFixture()` and `sequentialIds()`.
- `test/features/`: widget and provider tests in a folder per feature (`canvas/`, `nodes/`, `project/`, `media/`, `settings/`, `music/`, `screens/`, `variables/`, `shell/`). Name a file after what it tests, and add to an existing one first.
- `test/features/harness.dart`: `Harness.create()` gives a `ProviderContainer` with in-memory fakes (`MemoryProjectFiles`, `FakePlayer`, `FakeMediaFiles`, where every file exists unless listed as missing).
- `test/features/app_tester.dart`: `pumpApp(tester, {overrides, mediaInfo, player, startView})` pumps the whole app in a 1600x900 window with fake services.
  - It resets the view so canvas (0, 0) is centered at 100%; pass `startView: true` to keep the startup framing.
  - Video file names on nodes contain zero-width spaces (so they wrap anywhere): find them with `NodeMetrics.wrappable(name)` or `kNoVideo`.
- `test/features/shell/narrow_window_test.dart` shrinks the window for every left-panel section and fails on any overflow.
- Widget tests use the test font, so text renders as boxes. Check the real look with `flutter run`.
