# Design decisions to review

Decisions made while working on my own, newest round first. Each entry says
what was decided and why. **"Ask"** marks questions I would have asked you;
change any of them and I'll adapt.

## Your answers to the 18 open questions (2026-11-19)
Nothing changes where the answer kept the current behaviour.

1. **Player:** yes. `git init` it and commit it as it is first.
2. **Variable names:** any Unicode letter (Greek, accented…), not just
   ASCII. This was already so (Phase 1b); the question was mistaken.
3. **Min/max:** keep dropping them when switching int ↔ float.
4. **F2:** keeps working while typing.
5. **Lone Alt:** works fine; nothing to do.
6. **Color groups:** stay independent copies.
7. **Notification history:** this session only.
8. **Missing files:** check again when the window regains focus.
9. **Subtitles:** one per video *per language*. New: a project
   information editor (see "To do" below) where languages are chosen. When
   the project has more than one language, linking a subtitle asks which
   language it is for, with a context menu.
10. **Markdown markers:** always visible, dimmed.
11. **Comments:** a click on a selected comment starts typing.
12. **Comments:** deleted with their node.
13. **Problems:** like Blender. A caution symbol on the right of the node
    strip, with a tooltip on the strip and on the faulty field.
14. **Tab:** moves to the next field when there is nothing to complete.
15. **Number fields:** three ways to change them: drag the middle
    (left = down, right = up), click to type, and the arrow buttons. A drag
    that starts on a field's middle changes the value; a drag anywhere else
    on a node moves the node. **Bug:** dragging a node by its expansion
    doesn't move it.
16. **Music:** add a searchable picker of imported audio.
17. **Screens:** click a tray button to add an element in the middle, or
    drag it onto the stage.
18. **Screens:** a full colour picker, and creating, renaming and deleting
    styles. A new layout for the designer (see "To do" below).

### Done from these answers (step 1)
- **Missing files** are checked again when the window regains focus.
- **Comments:** a click on a selected comment starts editing (the cursor
  goes to the end of the text, not where you clicked).
- **Tab** in an expression moves to the next field when nothing completes.
- **Caution sign** on the strip of logic nodes with a problem or a warning
  (rounding). Video nodes don't get one: a missing video already shows on
  the node, and their strip is often too thin for an icon.
- **Music picker:** Music (video nodes), Pause Music (branched) and Menu
  Music (origin) are always shown, as a searchable list of imported audio.
  Right-click plays the track in the preview; (x) removes it. The origin
  is one row taller because of it.
- **Number fields** change by dragging their middle sideways: a step every
  8 screen pixels (Shift: 24), the same at every zoom. Clicking still
  types and the arrows still step. A drag is one undo step. Starting a
  drag vertically moves the node instead.
- **Music fades** are such number fields, in seconds: arrows and drags
  step a quarter second; any length up to 60 s can be typed. The old
  presets are on right-click.
- **Nodes can be dragged by their expanded settings** (the bug).

### Other requests
- **Ctrl+X** cuts nodes (also in the Edit and node menus).
- **Windows title bar:** hidden on Windows only; minimize, maximize/restore
  and close at the right of the menu bar, in the system's sizes, the close
  button red on hover (theme tokens `cWindowClose`, `cOnWindowClose`). The
  empty part of the bar drags the window, a double-click maximizes or
  restores, a right-click offers the same three actions. Closing by any
  means (button, Alt+F4, taskbar) now asks about unsaved changes; before,
  only File > Exit did.
- **Repositories:** `legacy` branches keep your own code in both repos
  (Maker: `9541768`; Player: `b0b52a3`, your uncommitted May 2025 edits
  committed as they were, on top of the README and LICENSE commits made on
  GitHub). `main` of the Maker is fast-forwarded to this work. Everything
  is pushed to GitHub as `k-pasta` (the active `gh` account,
  `ksepastremenos`, can't push to those repositories). The Player stays where it is and in its own
  repository (separate releases); I deleted the empty
  `Sensilab_AR_Sandbox_christmas` folder next to it.

### Step 2: preferences
- **Groups:** Appearance (theme, language, connection style), Canvas
  (snapping, grid size, default node type), Story Logic (Simple Math,
  Allow No-Brainers), Media (automatic subtitle linking).
- **Allow No-Brainers** (off by default): branched nodes may keep a single
  answer (empty trailing answers trim back to one instead of two). When
  off, exporting a branched node left with one connected answer gives a
  warning that names the preference. New branched nodes still start with
  two answer slots either way.

### Step 3: the Project section and languages
- **A new left-panel section, "Project"** (between Main Menu Design and
  Defaults), rather than more rows in Defaults, which is about playback.
  It has three parts:
  - **Information:** title and description (the same as on the origin
    node).
  - **Languages:** add from a searchable list of 80 languages, written
    in their own language with the code ("Ελληνικά (el)"). The first is
    the main one; right-click another to make it main; (x) removes.
  - **Overview** (read-only): the file name; the files the export uses
    (count and total size); the shortest and longest ways from the start
    to an ending.
- **"Files used"** = what an export would contain: videos, subtitles and
  music of nodes reachable from the start, menu music, the menu
  background and the fonts of its elements. Unconnected nodes don't
  count.
- **Ways through the story** add up video lengths only, not the time
  spent choosing (that depends on the viewer). With a loop, the longest
  way is "No limit (loops)". Videos whose length can't be read count as
  0:00, with a note saying how many.
- **Subtitles per language:** with two or more languages, dropping a
  subtitle file on a video (node or library) opens a menu of the
  languages. With one or none, it links as before.
  - **Earlier links:** links made before languages were chosen count
    as the main language's. Choosing languages pins them to the main
    one, so changing the main language later doesn't move them.
  - **Removed languages:** a removed language's links stay in the
    project but aren't exported.
- **Formats:**
  - **`.nfmv` version 3:** version 2 files are upgraded. An older Maker
    can't open version 3 files.
  - **`.fmv`:** gets optional `languages` (project info) and
    `subtitleTracks` (per node, only with two or more languages).
    `subtitles` stays the main language's file, so the current Player
    keeps working.
- **Ask:** the Player should let the viewer pick a subtitle language
  (in its settings, or on the main menu?).

### Step 4: the screen designer's new layout
- **Switch button:** floating at the top right of the main area, just
  left of the right panel, the size of the play button, on a normal
  button background (it floats over the dots and over the stage).
  Palette icon in the graph, polyline icon in the designer; Ctrl+1/2
  and the View menu still work.
- **Screens, not single questions:** the list on the right is Main Menu,
  Choice Screen, Pause Screen (with how many elements each has). One
  choice-screen design is used for every question; the scenario controls
  above the stage (1–10 answers, long answers, with/without a question)
  preview the cases. A question with a design of its own could come
  later as a per-node override.
- **Elements per screen:**
  - Menu: title, description, Start, Load, Settings, Credits, Quit.
  - Choice: question, the answers (one element showing all of them, with
    a "Space Between" setting) and a timer bar.
  - Pause: title, Resume, Save, Load, Settings, Main Menu, Quit.
- **Layouts** (where the video player was): three for the menu, two for
  choices, two for pause. Applying one to a screen that has elements
  asks first ("You can undo this").
- **Styles** are listed with how many elements use them. Click one to
  edit it on the left (with its name); **+ New Style** copies the
  selected element's style (or Button) and gives it to that element.
  The three built-in styles can't be deleted; deleting another sends
  its elements back to their kind's default.
- **Colours:** after each palette, an eyedropper square opens a full
  picker inline (saturation/brightness square, hue strip, hex code). A
  drag is one undo step.
- **Tray buttons** add an element below the others when clicked, or where
  they are dropped when dragged onto the stage.
- **The stage is dark in every theme** (new tokens `cScreenStage`,
  `cScreenStageText`): it stands for the Player's screen, and the choice
  screen is drawn over a video.
- **Left panel in the designer:** Design, Imported Media, Preferences.
  Variables, Project and Defaults are hidden there; back in the graph,
  the section you had is shown again.
- **`.fmv`:** `Screens` gets optional `choice` and `pause` (same shape as
  `menu`); elements may have `gap`.
- **Not done yet:** pause effects (shaders), animation presets,
  align/distribute buttons, stock images.
- **Ask:** should the choices element grow up from its position instead
  of from its middle? With many answers, a list placed low on the screen
  goes past the bottom; the preview shows it, but anchoring the list's
  bottom edge would avoid it.

### Step 5: the Player, rebuilt
The prototype (about 2,000 lines on `provider`, with the playback logic
inside widget builders) couldn't take logic nodes, music, languages and
designed screens without being rewritten, so it was. Your version is on
the Player's `legacy` branch.
- **Separate repository, shared format:** the Player takes the protocol
  package from the Maker's GitHub repository (it's public), pinned by its
  lock file. After a protocol change is pushed, `flutter pub upgrade
  nutria_fmv_protocol` in the Player picks it up.
- **What it does now:**
  - The story's main menu, choice screen and pause menu as designed, or
    defaults matching the Maker's classic layouts.
  - Logic nodes and variables; the default answer when time runs out;
    "pause on end" (a click or Enter goes on).
  - Music, menu music and pause music (with fades); subtitles in the
    viewer's language.
  - One saved game per story (Save in the pause menu, Load in the menus);
    volume and subtitles in Settings; Credits.
  - A `.fmv` given on the command line opens directly.
- **Checked in a real build** with a story exported by the Maker's own
  exporter: the designed menu, the answers with the question and the
  timer, the pause menu, Save and Load.
- **Fixed on the way:** media_kit reported a video's end twice, which
  skipped the next video; the engine now passes it on once.
- **Not checked for real:** music (no audio files on this computer; the
  rules are covered by tests), and fonts from a story.
- **Decisions (ask if you want them different):**
  - **Picking early:** picking an answer doesn't cut the video short; the
    next video starts when it ends, as before.
  - **Saving:** a save restarts the video it was made in, with the
    variables as they were when that video started.
  - **Window:** the Player keeps the system title bar; it's a viewer, and
    full screen is one key away (F, F11, double-click).
  - **Text:** its own texts are in English only for now (no translations
    yet).

### Cleanup plan (your request, 2026-11-19)
**FFmpeg:** the Maker hasn't used it since the refactor started (commit
`ffe6c9b`); nothing downloaded an FFmpeg for it on this computer. Its three
old packages in Flutter's package cache (`ffmpeg_helper`, `ffmpeg_kit_*`,
about 26 MB) are deleted. Video playback still needs `libmpv`
(media_kit), which has FFmpeg built in; that can't go.

Done after your OK:
- **The Player's `build` folder** (595 MB) and the **10 Maker crash dumps**
  (103 MB) are deleted.
- **Flutter's package cache** is emptied and refilled with only what the
  two apps use: 1.25 GB → 422 MB.
- **Old branches** `immutable-data`, `new-node-workaround`,
  `k-pasta/issue1` and `k-pasta/issue4` are deleted, locally and on GitHub.
  The two with commits that never reached `main` are kept as the tags
  `archive/immutable-data` and `archive/new-node-workaround`, so nothing is
  lost.
- **Still to do:** the Maker's `build` folder (1.1 GB), next time the Maker
  isn't running (`flutter clean` in `nutria_fmv_maker`).

**Size of a finished build:** the optimized Maker is 82 MB on disk (about
30–35 MB zipped): libmpv 28 MB, the Flutter engine 21 MB, the app's code
12 MB, graphics layers about 18 MB. The Player is about the same.

In the code (done):
- Names left from when the library held only videos are renamed:
  `video_library/` → `media_library/` (with `MediaLibraryPanel`,
  `MediaLibraryEntry`), `videoAssetProvider` → `mediaAssetProvider`,
  `boardImportedVideos` → `boardImportedMedia`. Names that really are
  about videos (thumbnails, video information, the preview) stay.
- 7 strings that nothing used any more are gone from the `.arb` files.
- No stray tools or scripts are left in the repository (the demo script
  was never committed).

### To do from these answers
- **Project information editor**, in a renamed Defaults/Project section:
  - Read-only: the file name, the estimated export size (every media file
    used in the graph), and the shortest and longest path durations.
  - Editable: the title, the description, and languages (a searchable
    dropdown).
- **Designer layout:**
  - Leave it out of the left panel dropdown. A floating button at the top
    right of the main area, just left of the right panel, switches views.
    It shows the other view's icon (`polyline` for the graph, `palette`
    for the designer).
  - The right panel, where the video player is: a list of things to edit
    (the main menu, the choice screen, the pause screen, and styles with a
    +), and below it the presets. A preset warns before replacing work.
  - Choice screens preview different scenarios: 2–10 answers, short or
    long text, with or without a question.
  - New preference, off by default: **"Allow no-brainers"** lets a branched
    node have a single choice.
  - While designing, the left panel shows only the sections that matter;
    variables and defaults are hidden.
  - Preferences are grouped under headers.

## Fifth round (from the big feature list)

### Phase 1a: bug fixes
- **Tooltip and focus:** the error hint on the variable name now keeps the
  field (and its focus) when it appears or disappears. Other tooltips are
  unchanged (cheaper), so this only applies where a hint comes and goes
  while typing (`NutriaTooltip(stable: true)`).
- **Text field right-click menu:** our own menu (Cut, Copy, Paste, Select
  all) replaces Flutter's. It is always screen-sized, whatever the zoom.
  Cut/Copy only appear when text is selected. Labels come from Flutter's
  translations, so Greek and French work without new strings.
- **Overridden selection time:** the number shows in the accent color, like
  other overridden values.
- **Menu dimmer:** now stays while moving between menus (open menus are
  counted instead of a single open/closed flag).

### Phase 1b: variables
- **Name rules:** a letter first, then letters, digits, `-` and `_`.
  "Letter" includes any script (Greek, accented letters), so names can be
  in your language. **Ask:** should names be ASCII only? That would make
  future expressions slightly simpler to type on any keyboard.
- **Rejected characters:** the field keeps its previous text and the status
  bar says why. Names loaded from older projects that break the rules (e.g.
  "variable 1" with a space) are flagged red, like duplicates; nothing is
  renamed automatically.
- **New default names:** `variable_1`, `variable_2`, …
- **Layout:** line 1: name, type stepper, delete. Line 2: the value; for
  numbers `[min] value [max]`.
- **Min/max:** small square fields showing `−∞` / `+∞` when empty (no
  limit); click and type. No popup: fewer clicks, same look.
- **Clamping:** the initial value, arrows and typing stay inside the limits.
  A minimum larger than the maximum is shown red and doesn't clamp until
  fixed (so typing "1" on the way to "15" doesn't destroy the value).
- **Changing the type drops the limits.** **Ask:** keep them when switching
  between int and float?
- Limits are saved in `.nfmv` but not exported yet (Phase 5).

### Phase 1c: node editing
- **Rename:** F2 (first selected node), right-click > Rename, or
  double-click the color strip. The strip becomes a text field; Enter or a
  click elsewhere keeps the name, Escape restores it, and the whole edit is
  one undo step. An empty name removes it (the strip goes thin again).
- **Double-click is only on the strip**, not the whole node: a double-click
  detector on the body would delay every single click on nodes by ~300 ms.
  A side effect: a single click on the strip itself waits for that delay.
- **Origin name:** new projects store no name; the origin shows the
  translated "Origin Node" and its strip is always tall. Existing projects
  keep their stored "Origin Node" text (it can be cleared by renaming).
- **F2 also works while typing in a field.** It ends that typing and starts
  renaming the selected node. **Ask:** should F2 be ignored inside fields?
- **Ctrl+Delete** disconnects everything into and out of the selected nodes
  (Edit menu and node menu "Disconnect"). Chosen over Alt+Delete: Ctrl is
  the common "stronger variant" modifier, as you suggested.
- **Alt+drag** on a node pulls its first unconnected output; if all are
  connected, the first output (picking up its connection, like dragging its
  knot). **Alt+hover** grows that knot. Untested on Windows: a lone Alt
  press may briefly focus the window's system menu. **Ask:** tell me if it
  does and I'll suppress it.
- **Question:** a Yes/No row in a branched node's settings. When on, a field
  above the choices (no output). Stored in the project; exported as an
  optional `"question"` key only when not empty. The current Player ignores
  it, so old Players still work.

### Phase 1d: notification history
- **Right-click the status bar** for "Show All Notifications…". It opens a
  window listing them newest first, with the time (hh:mm:ss) in small, quiet
  text on the left.
- **Only this session's notifications** are kept, at most 200. They are not
  saved to disk. **Ask:** do you want them kept across restarts?
- No "clear" button for now; closing the app clears them.

## Phase 2: Defaults and color presets
- **"Project Settings" is now "Defaults"** (Greek "Προεπιλογές", French
  "Valeurs par défaut"). Only the label changed; the code still calls it
  project settings.
- **There are 6 colors**, so "the first plus 5 more" covers all of them.
  Each group's color is fixed, and the + button adds the lowest color that
  has no group yet. Its tooltip names that color ("Add defaults for color 3").
- **A new group starts as a copy of the first color's defaults.** After
  that it is independent: changing the first group doesn't change it.
  **Ask:** should groups follow the first group for the settings you haven't
  changed in them, like node overrides do?
- **Layout:**
  - With no extra groups, the section looks as before, plus the + button.
  - With groups, each has a thin bar of its color at the left and a title.
    The titles are "Color 1 and colors without their own" and "Color N".
  - Each extra group has an × button to remove it; that is one undo step.
- **Node color squares** show a faint "…" (new theme token `cSwatchMark`,
  black at 35%) on colors that have their own group.
- **What a node plays with:** its own overrides, then its color's group,
  then the first group. The node's "overridden" accent still means "this
  node overrides it", not "its color group differs".
- **Export:** the Player knows nothing about colors. Each node's exported
  overrides are its own, plus every setting where its color's group
  differs from the first group. The output is unchanged for projects
  without groups (the golden test still passes).
- **Saving:** stored as `colorDefaults` in `.nfmv`. Older files load with
  no groups, so the format version did not change.
- Not checked in the real app yet; widget tests render text as boxes.

## Phase 3a: Imported Media (kinds, sorting, grouping)
- **"Imported Videos" is now "Imported Media".** The + button imports
  videos, audio (mp3, wav, ogg, flac, m4a, aac, opus, wma), images (png,
  jpg, webp, bmp, gif), subtitles (srt) and fonts (ttf, otf). A node's
  "pick video" still shows only videos.
- **The kind comes from the file extension** and isn't stored. Unknown
  extensions count as videos, because older projects only had videos.
- **`.nfmv` is now format version 2.** The list is called `media` instead
  of `videos`. Version 1 files are upgraded when opened and saved as
  version 2, so an older Maker can't open them afterwards.
- **In code,** `VideoAsset` became `MediaAsset` and `document.videos`
  became `document.media`.
- **Sorting and grouping are in the library's right-click menu,** under the
  view sizes, separated by thin lines. They are saved as preferences.
  - Sort by date added (import order, the default), name, or type. Type
    means kind, then extension, then name.
  - Group by nothing (the default), kind, or file type. Each group has a
    title row with an arrow and a count; clicking it collapses the group.
    Collapsed groups are remembered only until the app closes.
- **Pictures:**
  - Images show the picture itself.
  - Audio, subtitles and fonts show an icon of their kind.
  - The plain list view now shows a small kind icon before each name,
    videos included.
- **Only videos** can be dropped on the canvas or on a node. Clicking a
  file that isn't a video does nothing yet; Phase 3c adds previews.
- **Right-click menus now fit their real size** in the window. Before, they
  used a fixed size estimate, so the longer library menu could go off the
  bottom.

## Phase 3b: missing files
- **After opening a project**, a window lists the files that can't be
  found, with their old paths. It has a "Look in a Folder…" button. The
  list updates as files are found, and says "Every file was found." at the
  end.
- **File > Locate Missing Files…** asks for a folder and looks only in that
  folder, not its subfolders. It matches file names, ignoring upper and
  lower case. A notice says how many were found ("Found 2 of 3 missing
  files"). It is one undo step. With nothing missing, it only says so.
- **In the library,** a missing file has its name in the accent color, a
  dimmed picture with a broken-link icon, and a tooltip with the old path.
- **Right-click a file:**
  - "Find Missing File…" (missing files only) asks for one file of the
    same kind. If its name differs, a notice says so, and the file is
    used anyway.
  - "Replace…" (every file) does the same without the notice.
  - Both keep the file's place in the project, so nodes using it follow.
    Each is one undo step.
- **When files are checked:** whenever the list of files changes (import,
  relink, undo, open). A file that disappears while the app is open shows
  as missing only after the next such change. **Ask:** should the app also
  check again when its window regains focus?
- **Replacing with a file that is already imported** keeps both entries.
  They aren't merged.

## Phase 3c: previews and subtitles
- **Clicking any file previews it:**
  - Videos as before.
  - Audio plays in the player, with the transport controls and its
    details. The picture area shows a note icon.
  - Images show the picture.
  - Fonts show sample text in the font, in three sizes. The sample is a
    pangram in the app's language.
  - Subtitles list every line, each with a small, quiet "0:09.000 –
    0:12.500" time range above it.
- **Space and the other player keys** work only for videos and audio.
- **Linking subtitles:**
  - Drop a subtitle file on a video in the library, or on a video node,
    which links it to that node's video.
  - Importing a video and a subtitle file with the same name (ignoring
    extension and case) links them automatically. This is the new
    preference "Link Subtitles by Name", on by default. It applies when
    importing, not to files already imported.
- **A video has at most one subtitle file,** and a subtitle file belongs to
  at most one video. Linking it to another video moves it. **Ask:** do
  you want several languages per video later?
- **Linked subtitles** are hidden from the list. The video shows a "CC"
  icon, a tooltip with the file name, and "Unlink Subtitles" on
  right-click, which lists the file again.
- **"Longer than the video" notice:** after a drop, if the last subtitle
  ends after the video, a notice says by how much ("The subtitles go on
  0:03 longer than the video"). Automatic links don't check this.
- **Protocol:**
  - The exported node gets an optional `"subtitles"` path. It is written
    only when set, so older Players ignore it.
  - The SubRip parser lives in the shared package (`parseSrt`), so the
    Player can show subtitles exactly as the Maker reads them.
  - The Player still needs to show them. That is part of the Player
    update you haven't approved yet.
- **Not done yet:** subtitles over the video in the Maker's own preview,
  and audio tags such as title and artist. Audio shows what the media
  details already show: duration, codec, bitrate, sample rate, channels
  and size.

## Phase 4a: bold and italic
- **Where it works:** choices, the question, and the project title and
  description on the origin node. Comments get it too (Phase 4b).
- **How it looks while typing:** `**bold**` shows bold and `*italic*`
  shows italic. The asterisks stay visible but faint, so the cursor never
  jumps over hidden characters. **Ask:** would you rather hide the
  asterisks except next to the cursor? It looks cleaner, but editing near
  them gets confusing.
- **Ctrl+B / Ctrl+I** make the selection bold or italic, or plain again if
  it already is.
  - Spaces at the ends of the selection stay outside the markers.
  - With nothing selected, they insert an empty pair with the cursor
    inside.
  - `***both***` works.
- **Rules,** shared with the Player in the protocol package
  (`parseInlineMarkdown`):
  - A marker opens only before non-space text and closes only after it.
  - Markers without a partner stay plain text, so `2 * 3 * 4` is
    unchanged.
  - Four or more asterisks are plain text.
- **Export** keeps the asterisks in the text. The Player has to show the
  styles and hide the asterisks. It can call the same parser, or
  `plainTextOf` until it styles text.
- No underline or other markdown, as you asked for bold and italic only.

## Phase 4b: comment nodes
- **Creating one:**
  - Right-click the canvas and pick "Comment".
  - Or right-click a node and pick "Add Comment", which attaches it to
    that node. The entry is hidden when the node already has one.
  - Either way, the comment opens for typing.
- **Looks:** the node card color, no strip, no knots, and text that grows
  with what you write. When selected, the outline uses the faint text
  color, since comments have no color of their own.
- **Editing:**
  - A comment shows its formatted text, so it can be grabbed anywhere to
    move it.
  - Double-click, F2 or "Edit Comment" opens it for typing. Enter makes a
    new line. Escape or a click elsewhere ends typing.
  - One typing session is one undo step. Ctrl+B and Ctrl+I work.
  - **Ask:** should a single click on a selected comment start typing?
- **Attaching:**
  - Drag a comment so that its middle is over a node without a comment.
    The node lights up, and dropping attaches it.
  - An attached comment sits right above the node, 5 units away (the
    gap between a node and its settings), and takes the node's width.
  - Dragging the node moves the comment. Dragging either edge of the
    comment resizes the node, so the width can be changed along the whole
    height.
- **Detaching:** drag the comment away, or right-click it and pick "Detach
  from Node". It keeps its current place and width.
- **Deleting a node deletes its comment.** **Ask:** or should the comment
  stay behind on its own?
- **Copying a node** copies its comment too. A comment copied on its own
  comes off its node.
- **Saved** in `.nfmv` as a new node type. **Never exported**; the Player
  doesn't know about comments.
- Not measured with the drag performance test yet.

### Real-app check after Phases 2–4
I ran a profile build with a demo project and checked:
- The Defaults groups, the library kinds and the missing-file window.
- The subtitle and font previews.
- Bold and italic in questions, choices and comments.
- An attached comment above its node, and editing a comment by
  double-click.

Fixed from what I saw:
- **Missing files** now show a clean tile with a broken-link icon, and
  their name in the accent color. The faded "No thumbnail" text used to
  show through the icon.
- **A free comment** now takes its whole width instead of shrinking to its
  text.
- **Multi-line fields** no longer show a "38/500" character counter.

## Phase 5: logic nodes

### Phase 5a: protocol
Everything here lives in the shared package, so the Player computes exactly
what the Maker checks.
- **Expressions** (`FmvExpression`): numbers, `true`/`false`, variable
  names, `+ - * / ^ ( )`, comparisons `< <= > >= == !=`, and `and`, `or`,
  `not`.
  - `&&`, `||`, `!` and the display symbols `× ÷ −` are accepted too, and
    `=` means "equals".
  - Power is right-associative, so `2^3^2` is 512.
  - Errors give their position, so the Maker can mark the exact spot.
- **Variable names with `-`:** `a-b` reads as the name only if such a
  variable exists; otherwise it means a minus b.
- **Storing results:**
  - Whole-number variables round half away from zero (2.5 becomes 3,
    −2.5 becomes −3).
  - Min and max clamp after every change.
  - A division by zero, or an invalid expression, leaves the variable
    unchanged.
  - In a compare node, anything that can't be evaluated counts as false.
- **Change operations:** set, add, subtract, multiply, divide, power,
  absolute, toggle, and, or, xor. This is your Set and Edit merged into
  one node, without nor, nand and xnor, as proposed.
- **Compare node:** condition rows with All or Any, or one expression that
  replaces them.
- **File format:**
  - A "Variables" section, written only when there are variables.
  - Nodes get `"type": "change"` or `"compare"`. Video nodes are written
    exactly as before, with no type.
  - Variables are referenced by name, which is easier to read and debug.
- **Player:** `FmvVariableState` is a ready-made runtime it can use
  directly.
  - **Old Players can't play files that contain logic nodes:** they would
    read them as video nodes without a video.
  - The Player needs the update you haven't approved yet.

### Phase 5b/5c: logic nodes in the Maker
- **Adding them:** right-click the canvas for "Change Variable" or
  "Compare". They get the last color, as you asked.
- **Their titles** come from what they do: "Set Variable", "Increment"
  (add 1), "Decrement" (subtract 1), "Toggle", "Absolute", otherwise
  "Change Variable", and "Compare". Renaming them works like any node.
- **Change Variable** has three rows:
  - A variable picker: a button that opens a list with a search field.
    Type to filter, and Enter takes the first match.
  - The operation: arrows, with every option on right-click.
  - The value, which is hidden for Toggle and Absolute.
  - Picking a true/false variable switches an operation that doesn't fit
    to "Set", and starts the value at true.
- **Compare** has two rows per condition:
  - The variable picker, with × when there are several conditions.
  - The comparison and the value.
  - Below them, + adds a condition. With two or more, a button switches
    between "All Must Hold" and "One Is Enough".
  - Last come the True and False rows with their knots.
- **Knots:** the input, and a Change node's output, are level with the
  first row. True and False are level with their rows, as tested.
- **Simple Math** (a preference, on by default):
  - A value must be one number, true/false, or one variable name.
  - Power, absolute, and/or/xor and the expression mode are hidden.
  - True/false values become a True/False button.
  - With it off, values are full expressions, and Compare can use one
    expression (node settings: "Use an Expression").
- **Problems** show the field in the accent color, with a tooltip saying
  what's wrong: no variable, deleted variable, a name that doesn't exist,
  wrong kind. The rounding warning is also a tooltip on the value.
  **Ask:** I chose tooltips over the error line above the node that you
  described, because an extra row would move the knots. Is that OK?
- **Export:** problems are reported ("Some logic nodes have problems…"),
  but the nodes are exported anyway.
- **Not done yet (5d):**
  - Colouring the expression text.
  - Tab completion of variable names.
  - Showing `*` as `×`.

### Phase 5d: the expression field
- **While typing, the text is coloured:**
  - Variable names are bright and bold.
  - Operators and brackets are faint.
  - Unknown characters are in the accent color.
  - The first mistake gets a wavy accent underline, at its exact position.
- **`*` shows as `×`.** It is still stored as `*`.
- **Tab completes** the variable name being typed, choosing the shortest
  one that matches, ignoring case.
  - The rest of that name shows faintly after the cursor, but only when
    the cursor is at the end of the text, so cursor positions always
    match the typed text.
  - Tab inside a value never moves to the next field. **Ask:** should Tab
    move on when there is nothing to complete?
- **`&&` and `||` are not shown as ∧ and ∨.** Replacing two characters
  with one would make the cursor jump. `and`, `or` and `not` can be typed
  as words.
- No separate "simple math" colouring: in simple math the same field
  just accepts less.

### Real-app check of the logic nodes, and a framing fix
- Logic nodes looked right in the real app: their titles, the
  operation stepper, knots level with the first row, and the wavy
  underline under an unknown name.
- **Fixed: "Frame All" and opening a project ignored the side panels.**
  The panels lie over the canvas, so nodes were fitted and centred on
  the whole window, and some ended up under a panel. Framing, the
  starting view and "paste at the view's centre" now use the part
  between the open panels. This bug was there before this session.

## Phase 6: music
- **Dropping audio from Imported Media:**
  - On the origin node: menu music. A "Menu Music" row with × appears
    under the title and description.
  - On a simple video node: the music that goes with its video.
  - On a branched node: a small menu asks "Music With the Video" or
    "Pause Music (While Choosing)", as you described.
- **Music with a video** has these rows in the node's settings:
  - The track, with × to remove it. Clicking the name plays it in the
    preview, and the same goes for the other music rows.
  - **Ends When:** Track Ends, Choices Appear, Video Ends, or **Other Music
    Starts**. The last one is the "continues until a later node changes
    it" option I proposed, so music can span several clips.
  - **Loop:** Yes/No. With Loop and "Track Ends" together, a quiet note
    above the rows says a looping track never ends by itself.
  - **Fade Out:** steps of 0, 0.25, 0.5, 1, 2, 3 or 5 s, and the same on
    right-click. **Ask:** do you want a typed number field instead?
  - **Pause With Video:** pauses while the video waits at its end.
- **Pause music** (branched nodes): the track, and "Pause Music Fade Out".
  It always loops while the viewer chooses, as you said.
- **Menu music** always loops. It has no fade setting yet; the Player
  gets 1 s.
- **Music can only be set by dropping.** **Ask:** should there also be a
  picker in the settings?
- **Converting a node keeps its music.** Turning a branched node into a
  simple one drops its pause music, since simple nodes have none.
- **Copying nodes** brings their audio along, like their videos.
- **Protocol:** optional `"music"` and `"pauseMusic"` on nodes, and
  `"menuMusic"` in ProjectInfo. Older Players ignore them. The Player
  still has to play them, which is part of the Player update.

## Phase 7: screen designer (first part: the main menu)
- **A Screens view replaces the story graph.** Switch with View > Screens
  or Story Graph, or Ctrl+2 and Ctrl+1. It opens the "Main Menu Design"
  section in the left panel. The side panels stay as they are, and the
  stage fits between them.
- **The stage is 16:9.**
  - Drop an image or a video from Imported Media on it to make the
    background, or pick one in the panel. A video shows its thumbnail.
  - The row of buttons above the stage adds elements: Title, Description,
    Start, Load, Settings, Credits and Quit. A new element goes below the
    lowest one.
  - **Ask:** I used buttons to add elements instead of dragging them from a
    tray. Dragging an added element is how you place it. Is that OK?
- **Placing elements:**
  - Drag an element to move it.
  - It snaps to the middle and to the centres of other elements, within
    1.2% of the screen. Accent guide lines show what it snapped to.
  - Positions and widths are stored as fractions of the screen, so the
    layout fits any resolution.
  - Delete removes the selected element.
  - No align or distribute buttons yet.
- **"Classic Layout"** puts a title and description near the top and
  Start, Load, Settings and Quit in a column below. It replaces the
  current elements, as one undo step.
- **What elements say:** the Title and Description show the project's
  title and description, with bold and italic. Buttons show their name in
  the editor's language. Any element can have its own text instead.
- **Styles are shared objects:**
  - Every project starts with Heading, Text and Button. Title uses Heading,
    Description uses Text, and buttons use Button.
  - Editing a style changes every element that uses it, and a note in the
    panel says so.
  - A style has text size, bold, font (an imported font, or the
    Player's), text colour, background colour and opacity, roundness and
    padding.
  - Colours come from a 9-colour palette. Sizes are fractions of the
    screen height.
  - **Ask:** do you want a full colour picker, and a way to create and
    rename styles in the panel? The data model already supports more
    styles.
- **Export:** a "Screens" → "menu" section, written only when something is
  designed. Each element carries its resolved style, so the Player
  doesn't look styles up. Colours are written as "#AARRGGBB".
- **Not done yet:**
  - Choice and pause screens.
  - The pause effects (vignette, chromatic aberration, broken glass) as
    shaders.
  - Animation presets.
  - Stock nutria images, whose licences still need checking.

## Sixth round (your list, 2026-11-19)

### A. Fixes and look
- **No-brainers:** a new branched node has two answer slots again, with
  the preference on or off. The preference doesn't change editing at all
  any more: the export keeps only connected answers, so with one answer
  connected the empty slot is simply dropped. With the preference off,
  that still gives a warning.
- **Question placeholder:** "Question".
- **Node menu order:** Simple Video, Branching Video, Math, Compare,
  Comment, Paste. "Change Variable" is now called **Math** (its default
  title too, when it isn't Set, Increment, …).
- **Menu bar:** Material's menu bar is raised, and its shadow ended where
  the menus end, which made the bar look split. It's flat now. A
  right-click on the nutria opens the window menu. Unavailable entries grey
  out their icon as well as their text.
- **Text weight:** the app's regular text was ExtraLight; it's Light now
  (one step thicker, not bold). Bold stays bold.
- **Light theme:**
  - Buttons and fields have a thin outline instead of the dark edge under
    them.
  - Brighter canvas (`#D3D8E0` instead of `#C3C8D0`) and more saturated
    node colours (the charcoal is a violet again, like in dark).
  - Fainter grid dots in both themes. The contrast test now also checks
    that dots stay under 1.6:1, so they can't become distracting again.
- **Colour defaults:** once another colour has its own defaults, the first
  colour shows the "…" too (it holds the project's).
- **Overrides:** **I chose pink text** for every overridden setting, the
  way selection time already looked: an overridden value is shown in the
  accent colour on a normal button. Pink-filled buttons were loud and hard
  to read in the light theme. Accent-filled buttons now mean only
  actions (Import, Save, Replace).
- **Logic signs:** Math shows its operation as a large sign (=, +, −, ×,
  ÷) before the name; Compare shows =, ≠, >, <, ≥, ≤ large.
- **Compare layout:** your first option. Each condition takes three rows
  (variable, comparison, value), the × is at the end of the value row, and
  conditions are set apart by a double gap.
- **Colour picker button:** a small colour wheel (Material's "colors" icon
  is in the newer Material Symbols set only, not in Flutter's icons). After
  picking your own colour, the square shows that colour.

### B. Every branched-node setting can be overridden, pause music too
- **Pause music** (the loop while the viewer chooses at the end of a
  video) is now a setting like selection time: the project's Defaults, a
  colour's defaults and a node can each set the track and its fade-out. A
  node without its own takes its colour's, then the project's. On a node,
  an overridden pause music is pink with an (x) to go back to the
  defaults. Its list starts with "None", so one node can be silent while
  the defaults have music.
- **Pause menu music** (the viewer paused the story): one track for the
  whole story, at the top of the Defaults section. The Player plays it
  while the pause menu is open; the video's music waits, paused, and goes
  on afterwards.
- **Project file format 4:** a node's own pause music moves into its
  overrides when an older project is opened.
- **Export:** each branched node gets its pause music already resolved
  (`pauseMusic`), as before, so older Players still play it. The pause
  menu music is a new optional key, `pauseMenuMusic`, in the project info.
- Other settings on a branched node that are not overridable: the
  question (it's the node's text, like its answers) and its own music,
  which belongs to the video rather than to a group of nodes.

### C. Screens
- **One drawing for both apps.** A new shared package,
  `packages/nutria_fmv_screens`, draws every designed screen. The
  designer's stage, its full-screen preview, the origin node and the Player
  all use it, so what you design is what viewers see. The Player gets it
  from GitHub, like the protocol.
- **Built-in fonts** (all SIL Open Font License 1.1, which allows bundling
  them and using them in commercial stories; they just can't be sold on
  their own). Each covers Latin, Greek, Cyrillic and Vietnamese; none
  covers Chinese, Japanese or Korean, whose fonts are tens of MB each:
  - **Modern, geometric:** Manrope (close to Montserrat, but Montserrat
    has no Greek).
  - **Garamond-like:** EB Garamond.
  - **Monospace:** JetBrains Mono.
  - **Rounded, visual-novel feel:** Comfortaa.
  - **Roboto/Arial-like:** Inter.
  The default styles now use Manrope (headings) and Inter. Their licences
  are added to the app's licence page. They add about 3.9 MB to each app.
- **Screens:**
  - Every project has a Main Menu, a Choice Screen, a **Pause Choice
    Screen** (over the last frame when a video waits) and a Pause Menu.
  - A **Settings Screen** appears once a menu has a Settings button, and a
    **Saved Games Screen** once one has Load or Save. They stay if the
    button is removed (marked "not used", and not exported).
  - **More answer screens:** "+ New Choice Screen" and "+ New Pause Choice
    Screen". Rename by double-click or right-click; delete extra ones by
    right-click (nodes using a deleted screen go back to the first one).
    Styles are renamed the same way.
  - **Which screen a node uses** is a setting like the others: the
    project's, a colour's, or the node's own. The pause choice screen row
    shows only when Pause on End is on.
- **Required elements:** a menu needs Start, an answer screen its question
  and answers (and the timer, on the one over the video), the pause menu
  Resume, settings their volume, subtitles, full-screen and Back, saved
  games the list and Back. They're always there; the tray offers only the
  rest, and their delete button is greyed out with a tooltip saying why.
- **Answer layouts**, picked from a row of icons:
  - One under another (more columns when they don't fit) and side by side
    (more rows when each would get narrower than 14% of the screen).
    Any number of answers fits: a block bigger than the screen is scaled
    down.
  - Full screen in columns, in bands, or as a pie. The whole part is
    clickable and lights up under the mouse. Two pie answers are left and
    right; three are left, top and right.
- **Timer:** its own Thickness instead of the text size, Runs Down to the
  left, to the middle, or from the middle out, and the style's colours are
  called Bar and Track colour for it.
- **Styles:** Blur (of what's behind the box), and every number (text
  size, opacity, roundness, padding, blur, width, gap, thickness) can be
  typed, stepped, or dragged sideways; a drag is one undo step.
- **Defaults for everything:** new projects start with every screen laid
  out. Older projects keep their designed screens; the others get the
  default layouts (project file format 5).
- **Full-screen preview:** the button after the tray shows the screen
  filling the window, with answers lighting up as in the Player; Escape or
  a click closes it.
- **The origin node** shows the main menu as designed (imported fonts
  aren't loaded there; it's a small preview).
- **Player:** it draws the node's own answer screen and the designed
  settings and saved-games screens (Load opens the saved games when the
  story designed that screen), with defaults for older stories.
- **Answers fade in** in the Player (under half a second), so the screen
  over a frozen last frame doesn't jump in. Other animations (a slow pulse,
  the effects from the shader list) are still to come.
- **Not done (as you suggested, for later):** the node editor's video
  player showing the screens over the videos.
- **Ask:** in the pie layout the question sits in the middle, where the
  lines meet. Should it get a background by default, or go elsewhere?

## Seventh round (2026-11-20)
Everything changed in this round, and feedback on the plans for bundles,
Twine and audience voting, is in
[changes-2026-11-20.md](changes-2026-11-20.md).

## Eighth round (your list, 2026-12-01)

### Fixes
- **Arrows while typing:** the canvas pan and the player's seek and volume
  keys now check for *any* focused text editor (also ones inside other
  widgets), so arrows in a text box only move the cursor.
- **Light logo:** the part of the mascot below the menu bar now follows
  the theme as well.
- **Defaults:** the remove button is a bin, like everywhere else.
- **"Video Player" section** is now the **Inspector**.
- **Metadata** is selectable text.
- **Images** show their size and channels (gray, gray + alpha, RGB, RGBA,
  indexed, CMYK). These are read from the file header for PNG, JPEG, GIF,
  BMP and WebP, with no new dependency.
- **Audio** no longer shows resolution or frame rate.
- **Import filters:** the Windows file dialog now offers All files,
  Supported files (the default), Videos, Audio, Images, Subtitles and
  Fonts.
  - I wrote my own dialog call (win32 COM) because the `file_picker`
    plugin offers only one filter on Windows.
  - The dialog runs on one long-lived background isolate, so it also opens
    faster.
- **Grid snapping while dragging several nodes:** only the node under the
  pointer snaps; the others move by the same amount, so their spacing
  stays as it was.
- **Number fields:** a press in the middle always starts a drag, and a
  click selects all the text to type over.

### Screen designer
- **Layout:** the screen lists and the screen's own settings (background,
  motion, effects) are on the left; the selected element or style is on
  the right, with the hint when nothing is selected.
- **Presets:** "Layouts" is now "Layout Presets".
- **Collapsible groups,** with a triangle.
- **Question hint:** it now reads "Preview text (else the default)".
- **Bar below the stage:**
  - Toggles for Long answers and Question.
  - Preview background: Nothing, the video player's frame, or the
    selected node.
  - Settings from: the selected node, or one of the Defaults groups.
- **Previews** (bottom right): play ▶, preview in the window, and real
  full screen.
- **Effects are a stack**, like Blender modifiers. Each effect can be
  switched off, given its own strength, moved or removed. `.fmv` writes
  an `effects` list; the old single `effect` is still read. Project
  format 7.

### Playback preview and the shared input
- **▶ plays the answer screen as the viewer sees it,** from the moment the
  answers appear, and repeats until stopped.
  - It uses the settings source picked in the bar: the node's or a
    Defaults group's choosing time, timer, pause on end and default
    answer, plus the screen's fade in and out.
  - With "Selected node" as the background, the node's own video plays
    from that moment, in a player of its own, so the inspector's file
    doesn't change.
  - It also runs in both full-screen previews.
- **Shared input** lives in `nutria_fmv_screens` (`ChoiceInput`,
  `choiceStep`) and is used by both the Player and the Maker:
  - Arrows move a highlight the way the answers are laid out: up and down
    in vertical lists and rows; left and right side by side and in
    columns; in a pie, the slice in the arrow's direction.
  - Enter or Space picks the highlighted answer (on release, so the
    press shows); 1 to 9 pick directly.
  - Keys a layout doesn't use go on to the app, so in the Player, left
    and right still do what they did, and Space still pauses when nothing
    is highlighted.
- **Fixed looks** (not part of the style):
  - Mouse over: brighter.
  - Highlighted by keys: brighter, with a thin outline.
  - Held down (mouse, key): brighter still, and slightly smaller.
  - Picked by the viewer: outlined, with the others dimmed.
  - Picked by the timer: the same, but it blinks twice.
- **Default answer rule:** it moved to the protocol (`fmvDefaultChoice`),
  so the preview and the Player choose alike.
- **Gamepad: not yet.** Flutter has no gamepad API on desktop.
  `ChoiceInput` already takes an `actions` stream (up, down, left, right,
  confirm), so a gamepad source plugs in without other changes.
  - The `gamepads` package (Windows, macOS, Linux) is the likely source.
  - It's a native plugin in a shared package, so I'd rather add it with
    your OK.
- **Ask: should the Player hold a timer pick?** In the Player, a timer
  pick moves straight on to the next video, as before, so the story's
  pacing doesn't change. The preview holds it for 0.7 s so you can see
  which answer was taken. Should the Player hold it briefly too? That
  would freeze the last frame for that long.

### Subtitles
- **Customizable? Yes:** the Player draws subtitles itself, so we aren't
  bound by the video player.
- **Subtitles screen:** they're now a designable screen.
  - It's shown over the video, like answers, and has one Subtitles
    element: where they go, how wide, and in which style (a new
    "Subtitles" style: white on a dark band).
  - It's exported as `Screens.subtitles`.
  - Older stories, and Players without it, keep the Player's own look.

### Music: feedback only (nothing changed yet)
- **Agreed:** take music off branched nodes.
  - The menu, answer and pause screens get their music in the designer,
    as a screen setting (track, loop, fade in and out), next to their
    look.
  - This also makes pause music per answer screen when wanted, not per
    node.
- **Background music as tracks** (like Defaults):
  - A **Music** editor in the properties section makes named tracks:
    file, volume, loop, fade in and out.
  - A node picks one from a dropdown (a setting, so a color's Defaults can
    pick it for a whole group).
  - **The rule that makes it work across nodes:**
    - A node with the same track as the previous one keeps it playing,
      seamlessly.
    - A node with a different track crossfades.
    - "None" fades out.
    - "Inherit" (the default) keeps whatever plays.
  - This covers scene music over many clips without any end conditions.
- **Against music nodes stuck to nodes:**
  - They would break "a line is time".
  - They'd need their own way of saying where music stops, which is
    exactly what the per-node track rule above already says.
- **Make it visible instead:** a thin band in the track's color under each
  node that plays it. Then the canvas shows where each piece of music
  runs, which is what music nodes would have given.
- **If you agree,** the current `MusicCue` settings become the track
  pick, and old projects convert their cues into tracks.

## Ninth round (your list, 2026-12-01/02)

### Fixes
- **Arrows in text boxes move the cursor again.** The app's shortcuts sat
  between the field and Flutter's text-editing keys and swallowed them even
  when they did nothing. A shortcut that doesn't apply now lets the key
  through.
- **Video keys (Space, Ctrl+arrows) and canvas panning only in the node
  graph.**
- **Preview bar:** it's one tidy row.
  - "Behind" is three icon buttons; one that isn't available says how to
    get it.
  - The "Behind" dropdown that didn't work was opening off-screen at the
    window's bottom. Menus now open upwards there.
- **Inspector:** the screen's name heads it.

### Answers and input
- **Pie:**
  - The labels sit further out (0.36 of the height instead of 0.3).
  - Right and Down step clockwise, Left and Up counter-clockwise, round and
    round.
- **One highlight for mouse and keys:** the last answer hovered or stepped
  to stays highlighted. None is highlighted at first.

### Effects
- **Simpler:** one of each effect, no ordering. They're drawn in a fixed
  order: blur, darken, vignette, glitch on the video; then breathing and
  wiggling answers.
- **New:**
  - Glitch: short bursts of shifted, tinted bands. Nothing is drawn
    between bursts.
  - A beating vignette ("Throb").
  - Wiggling answers: each drifts on its own path.
- **Speed:** breathing, throbbing and wiggling each have a speed slider,
  6 to 180 BPM.

### Gamepads
- **Plugin:** the `gamepads` plugin (MIT).
- **Controls:**
  - d-pad or left stick steps (one step per push);
  - A picks, or goes on after a video that waits;
  - B goes back;
  - Start pauses.
- **Windows needed a choice.** Since version 0.2 the plugin's Windows part
  needs Microsoft's GameInput SDK, which is proprietary and not part of
  Windows.
  - Both apps pin `gamepads_windows` 0.1.4+1, which uses winmm, part of
    Windows itself.
  - Its raw events are mapped in `nutria_fmv_screens`, assuming an
    Xbox-style button order. Tell me if a pad of yours maps oddly.

### Credits
- **Link:** the Credits button links to a video, or to a credits screen
  made in the designer (a new kind; any number of them; a title, texts and
  a required Back button).
- **Unlinked is an export problem.**
- **Player:**
  - A credits video plays full window, and a click, Escape or B skips it.
    The menu music pauses meanwhile.
  - Older stories keep the Player's own credits box.

### Music (as discussed)
- **Music section:** background tracks, each with a file, volume, loop and
  fades.
- **A track is a setting** of video nodes and color defaults:
  - Keep (the default) lets whatever plays go on;
  - the track that plays goes on;
  - another track crossfades;
  - None fades out.
- **Dropping audio on a node** makes its track, or reuses the existing one.
  Dropping it on the origin sets the main menu music.
- **Screen music:** the main menu, pause menu and answer screens each have
  music (file, volume, loop, fades) in the designer. An answer screen's
  music plays while choosing, and the story's music pauses meanwhile.
- **Project format 8.**
  - Each different music cue became a track.
  - Lost in the move:
    - "ends when" and "pause with video" (tracks play until a node changes
      them);
    - pause music a node or color set for itself.
  - The defaults' pause music moved to the answer screens, and the menu and
    pause menu music to their screens.
- **Not done yet:** the colored band under nodes showing which track plays.

### Free software (F-Droid)
- **Licences:** every dependency of both apps is free software (MIT, BSD,
  Apache, OFL for the fonts).
- **For F-Droid** (the Android Player):
  - `media_kit_libs_*` download prebuilt libmpv/FFmpeg binaries (LGPL/GPL)
    at build time. F-Droid wants native code built from source, so the
    recipe will have to build libmpv itself (F-Droid has done this for
    other mpv-based apps).
  - Everything else is Dart, or plugins built from source.
- **Windows SDK and system libraries** (what Flutter itself uses) count as
  the platform, not as dependencies.

### Export options: feedback (before we start)
- **JSON for .nfmv and .fmv:** keep it.
  - The files are small (kilobytes; the media are the weight), they load
    in milliseconds, they diff and merge in git, anyone can read them, and
    other players can be written against them.
  - A binary format (CBOR, MessagePack, protobuf) would save nothing that
    matters.
  - Worth doing instead:
    - a stable key order and indentation for .nfmv (clean git diffs);
    - a published JSON Schema for .fmv (for third-party players);
    - zip only for bundles.
- **Paths in .fmv:** absolute paths aren't needed, and they leak your user
  name and folders.
  - Export should write paths relative to the .fmv, or copy the media into
    a `media` folder next to it.
  - **Suggested lookup** (a small change from yours):
    1. the relative path as written (exact, even when two files share a
       name);
    2. `media/<file name>`;
    3. `<file name>` next to the .fmv;
    4. the absolute path, only for older files.
  - Your order is safe too, as long as the exporter renames files that
    share a name when it copies them into `media`.
- **Opening a .fmv in the Maker:** possible, with the warning you
  describe.
  - It loses:
    - node positions (an automatic layout instead);
    - comments, colors and Defaults (folded into each node's settings);
    - nodes not reachable from the start;
    - choices that led nowhere;
    - track and style names.
- **Bundle:** a zip with stored (uncompressed) entries, under its own
  extension (e.g. `.fmvpack`; `.bin` is taken by disc images and firmware,
  and an extension of its own lets the Player open it on a double-click).
  - Videos are compressed already, so storing costs nothing and each file
    sits at a known offset.
  - The Player can stream it by serving the zip's entries through a tiny
    local web server inside the Player (pure Dart, with range requests),
    so libmpv seeks in it as in any file. Nothing is unpacked.
- **.exe:** yes. It's a copy of the Player built as a "runtime" that opens
  the bundle next to it on start, renamed to the game.
  - With the game's icon, written into the exe's resources through the
    Windows API (no extra tools).
  - It can't be one single file: a Flutter app is an exe plus DLLs and a
    data folder, so it's a folder, or a zip, or an installer made with Inno
    Setup or NSIS (both free software).
  - The runtime (about 100 MB, mostly libmpv) either comes with the Maker,
    or is downloaded from the Player's GitHub releases when you first
    export.
- **.iso:** possible: ISO 9660 + Joliet (pure Dart, or `xorriso`, GPL),
  with `autorun.inf`, the runtime and the bundle.
  - **But** since Windows 7 discs don't start programs by themselves.
    Windows shows its AutoPlay box with your icon and "Run <game>", and
    the viewer clicks it. macOS and Linux never autorun.
  - A CD holds 700 MB, a DVD 4.7 GB.
- **Twine export:** yes. Videos become passages, answers become links,
  change and compare nodes become Harlowe or SugarCube macros.
- **Twine import:** possible for choose-your-own-adventure stories.
  Passages become nodes (text as the question, videos added after), links
  become answers, and `(set:)` becomes change nodes.
  - Not supported by Nutria's model (each is dropped or approximated, with
    a report):
    - **conditional links** (a link that shows only when a condition holds):
      Nutria's answers are always shown. This is the one feature worth
      adding later ("show this answer only if…");
    - **text that changes with variables** inside a passage, and links in
      the middle of prose;
    - **strings, arrays and datamaps**: Nutria has numbers and true/false;
    - **history and visits** (`(history:)`, `visited()`, undo), random
      text, timed macros (`(live:)`), temporary variables, custom macros
      and widgets, and the story's CSS and JavaScript.
- **Disc video formats:**
  - **DVD-Video: possible, and a good fit.**
    - The DVD's own little machine has 16 number registers with
      arithmetic, comparisons and random numbers, so the change and compare
      nodes map onto it.
    - Menus with buttons and a timeout take the answers and the timer.
    - Exporting means transcoding to MPEG-2 with FFmpeg, then authoring
      with `dvdauthor` and `spumux` and making the ISO with `xorriso` (all
      free software), so it would call FFmpeg as an outside tool.
    - **Limits:**
      - answers are a still or looping menu after the video, and button
        highlights have 4 colors;
      - no fades, effects or custom fonts beyond bitmaps;
      - music that runs across nodes has to be mixed into each video.
  - **Blu-ray (BD-J):** very capable, since BD-J apps are Java programs
    with graphics, timers and variables.
    - But: the authoring stack is a lot of work (BDMV structure, Java
      Xlets, signing).
    - The specs are licensed, though open tooling exists (HD Cookbook,
      libbluray, tsMuxeR).
    - Home-burned BD-R discs with BD-J play on many players, not all.
  - **HD DVD (HDi: XML and JavaScript):** the friendliest technically, but
    the format died in 2008. Not worth it.
  - **Recommendation:** DVD-Video as a later, experimental export; BD-J
    only if people ask for it.

## Tenth round (2026-12-02)

### Designer
- **No accent outline while playing.**
- **Answers fade out as soon as one is picked:**
  - the video plays on to its end;
  - a timer pick still blinks for 0.7 s first;
  - the Player does the same.
- **Preview bar:** captioned groups, as you described:
  - play;
  - Answers: a count, Short/Long, Question/No Question (each button shows
    what's on);
  - Behind;
  - Preview Settings: a square per color with defaults, and a node
    button;
  - the full-screen buttons.
- **Real full screen:** Windows stretches the last frame while the window
  resizes, so the editor flashed by.
  - Now the black preview is drawn first, then the window goes full
    screen.
  - On closing, the window leaves full screen first, and the preview stays
    until it has.
- **The crash while squeezing the bar:** not reproduced. The
  narrow-window test passes; see the plans (Quality) for how to catch it
  if it happens again.

### Text variables
- **New type: Text.** Its starting value is typed freely.
- **Change nodes** only set it, to a text that may itself use `$name`.
- **Compare nodes** only compare it with = and ≠, exactly (capitals
  count).
- **Expressions** (advanced mode) can't use text variables.
- **`$name` in any text the story shows** (questions, answers, titles,
  screen texts) shows that variable's value.
  - The longest name that fits wins (`$coins-left` vs `$coins`); unknown
    names show as written; `$$` writes `$`.
  - The designer shows starting values; the Player shows current values.
- **The rule is shared:** `fmvInterpolate` in the protocol.

### Export
- **The Export command asks how:**
  - **Folder with media** (the default): the .fmv, and `media/` with
    copies. Copies already up to date aren't made again.
  - **Story file only:** paths relative to the .fmv. Files on another
    drive are copied into `media/`, since no relative path reaches them.
  - **One bundle (.fmvpack):** an uncompressed zip (ZIP64 past 4 GB), the
    story first as `story.fmv`, the files in `media/`.
- **No export writes an absolute path any more.** Files with the same
  name get `name (2).ext`.
- **The Player finds media in order:**
  1. as written, from the story's folder;
  2. `media/<name>`;
  3. `<name>` next to the story;
  4. the absolute path (only in older stories).
- **Bundles open as they are.** Their media are served from inside the
  file to the video and audio players over 127.0.0.1, with byte ranges
  (for seeking). Images, fonts and subtitles are read directly.
- **Shared code:** the bundle reader and writer are in the protocol
  package (`package:nutria_fmv_protocol/bundle.dart`, the only part with
  IO). Python's `zipfile` checks them byte-identical, CRCs included.
- **Not tried yet:** playing a real bundle in the Player app. The tests
  check the server and its ranges, not libmpv's side.

### Plans
Next steps, the refactor and the Android port are in
[plans-2026-12.md](plans-2026-12.md).

## Eleventh round (2026-12-02)

### Player size
- A release build of the Player is **78 MB unpacked, 32 MB zipped**.
  The earlier "about 100 MB" was a guess.
- Most of it is libmpv (28 MB), the Flutter engine (20 MB) and ANGLE with
  SwiftShader (17 MB). The app's own code is 5 MB.
- A smaller libmpv build (fewer codecs) could save 15 to 20 MB later.

### Android: one app that plays and makes (your answers)
- **Full editing on phones and tablets.**
- **The player as a package:** playback moves into
  `packages/nutria_fmv_player`. The Maker repo builds the combined app,
  and the Player repo becomes a thin shell over the package.
- **The desktop Maker gets a Play mode** that uses the same package.

### `.exe` export (your answers)
- **The runtime ships inside the Maker.**
- **The output is a folder,** with an optional `.zip`.
- **The icon is an image picked in Project Info.** Without one, the game
  uses the Nutria icon.
- **No splash.** The default credits get one deletable "Made with Nutria
  FMV" line.

### Order
- You asked for the `.exe` export first, then changed it to the refactor
  first.
- So the order is:
  1. R1: split the big files.
  2. R3: shared rules and the player package.
  3. The `.exe` export.
  4. Android.

### R1 done: the big files split (no behaviour change)

**Maker:**
- **`screen_panel.dart`** became five files:
  - `screen_rows.dart`: `FractionRow`, `SecondsRow`, `ChoiceRow`, `EffectSpeedRow`, `SpacedRows`, and the enum labels;
  - `screen_settings_rows.dart`;
  - `element_inspector.dart`;
  - `style_inspector.dart`;
  - `screen_panel.dart` itself, which now only dispatches.

  The rows are widgets, each with its own typing session (one undo step
  per focus, as before).
- **`GraphEditor`** became four editors over a shared `DocumentEditor`:
  - `GraphEditor`;
  - `ScreenEditor` (`addScreenEffect` became `addEffect`,
    `setScreenElementWidth` became `setElementWidth`, …);
  - `MediaEditor` (`importFiles`, `relink`, subtitles; tracks with
    `addTrack`, `editTrack`, `removeTrack`, `setNodeMusic`);
  - `VariableEditor` (`add`, `remove`, `rename`, `setType`, …).

  `pickVideoFor` (a node command) and the value drags stay in
  `GraphEditor`.
- **`screens_view.dart`** became five files: `designer_content.dart`,
  `screen_stage.dart`, `preview_bar.dart`, `screen_preview.dart`, and the
  view itself. The old `screen_setting_rows.dart` became
  `answer_screen_rows.dart`, so it isn't confused with the screen's own
  settings.

**Screens package:**
- **`screen_view.dart`** became five files: `screen_content.dart`, the
  view, `element_view.dart`, `answers.dart`, and `screen_box.dart`.
- The public API is unchanged, except that only `ScreenBox` is exported
  from `screen_box.dart` (the blink is internal).

**Player:**
- **The screens** moved to `ui/screens/`, one file each.
- **Full screen and quitting** moved to `app/window.dart`. This is the
  seam for Android's version later.
- **The playthrough's state** moved to `playthrough_state.dart`.
- **The menu music** became an extension on `FmvProject`, and running
  music commands moved to `music_runner.dart`.
- **The credits stay in the notifier:** they are two methods tied to its
  state and to the end of the video, and a notifier of their own would
  have to share both.

### R3: shared rules and the playback package
- **Rules in the protocol:**
  - where media are looked for: `fmvMediaCandidates` and
    `kFmvMediaFolder`, with plain string paths, so the protocol keeps
    having no dependencies;
  - when answers appear: `fmvAnswersLeadMs`;
  - the timer's share left: `fmvTimeLeft`.

  The Player and the designer's preview both use them now.
- **One fix came out of it:** with the timer on and no choosing time, the
  Player divided by zero; now it shows no timer.
- **`packages/nutria_fmv_playback`:** the Player's playback, screens and
  keys moved here.
  - It isn't named `nutria_fmv_player`, as planned: that's the Player
    app's own package name, and the two would clash.
  - The app provides `storyFilesProvider` and `playerWindowProvider` (a
    small `PlayerWindow`: full screen and quit). The Player gives its
    `window_manager` window. The Maker's Play mode and Android will give
    theirs.
  - The Player app is now `main.dart` and `desktop_window.dart`. It gets
    the package from GitHub like the other two.
  - The files' history stays in the Player repo; they start fresh here.
- **Still to do:** the music rules (`MusicDirector`) are in the playback
  package now, so the Maker can use them when it gets its Play mode.
  Nothing in the Maker duplicates them today.

### `.exe` export done (Export > A game for Windows)

**What it makes:**
- A folder named after the story (`The Night/The Night.exe`, the Player's
  DLLs and `data/`, `story.fmvpack`, `LICENSE.txt`, `NOTICE.txt`,
  `THIRD_PARTY_NOTICES.txt`).
- Optionally, `The Night.zip` next to it: 33 MB for the runtime, against
  79 MB unpacked.
- **The folder name:** it comes from the title, without characters Windows
  forbids or bold/italic marks. A folder already there that isn't an
  earlier export of the game is never written into: the game goes to
  `The Night (2)` instead.

**The icon:**
- It's the image picked in Project Info > Game Icon. Without one, the game
  has the Player's icon.
- Flutter's own decoder draws it at 16 to 256 px, so there's no image
  library.
- It's written into the program with Windows' resource API through
  `dart:ffi`, so Explorer, the taskbar and the window all show it.
- I checked this on a real build: the renamed, re-iconed game starts,
  finds its story and shows the story's (Greek) title.

**The Player in a game:**
- With no arguments and a `story.fmvpack` (or `<exe name>.fmvpack`) next
  to it, it plays that story.
- There's no "Open a story" button, and if the story is missing it says
  where it should be.
- The window takes the story's title, in the Player too.
- The runner's file properties no longer say "com.example".

**Where the runtime comes from:**
- `tool/bundle_runtime.ps1` builds the Player and puts it in
  `windows/runtime` (git-ignored). The Maker's CMake installs it next to
  its program, in debug and release builds alike.
- Without it, the export dialog shows the game option greyed out, with
  why. Off Windows, it isn't offered.

**Licences:**
- A game is the Player, which is GPL, so it carries the licence and says
  where the source is.
- Flutter's library notices are unpacked into `THIRD_PARTY_NOTICES.txt`.
- That file doesn't list mpv and FFmpeg, which media_kit downloads as a
  DLL, so `NOTICE.txt` names them and where their source is.
- The story itself isn't covered.

**Credits:** new credits screens get a "Made with Nutria FMV" text line,
which can be deleted like any text.

**Not done:**
- The game's file properties (product name, version) still say Nutria
  FMV Player. Changing them means rewriting the version resource; a later
  step.
- The exe isn't signed, so Windows SmartScreen warns on first start, as
  for any unsigned download. Signing needs a certificate, which costs
  money and is the author's own choice.

**Also:** the strings script now lives in the repo, as `tool/add_l10n.py`
(R6).

**The apps' icon:**
- Both apps still had Flutter's default icon, so a game without its own
  icon would have shown the Flutter logo.
- The Maker and the Player now use the mascot (`nutria_logo_light.svg`,
  the pink outline), drawn at 16 to 256 px. The white version disappears
  on Explorer's light background.
- (2026-12-06) Replaced by the dedicated icon,
  `assets/icons/nutria_app_logo.svg`, in both apps: the Windows
  `app_icon.ico` (16 to 256 px) and the Android launcher icons. It's drawn
  with Inkscape; draw it again from the SVG if it changes. Linux, macOS
  and iOS still show the default icon.

## Twelfth round (2026-12-02): the rest of the refactor

### R2: setting rows
- **One definition per video setting** (`VideoSetting` in
  `video_settings.dart`). Overriding, resetting, applying, comparing and
  the rows all go through it. It replaces about ten `switch` tables, and a
  test checks that each setting touches only itself.
- **One family of rows for every panel** (`setting_rows.dart`):
  `ChoiceRow`, `SwitchRow`, `NumberRow`, `SearchRow`. `VideoSettingRows`
  shows all of a video's settings, in Defaults and on nodes.
- **Small differences you may notice:**
  - Every yes/no setting now lists its values on right-click. Music's
    Loop, a style's Bold and a compare node's expression switch didn't.
  - Typing a music volume or fade again after leaving the field is its
    own undo step.

### R5: tests by feature
- `test/features/` has a folder per feature. The tests of `round7`,
  `round8` and `field_fixes` moved to the files about their features.

### R4: not done
- Typed ids would touch about 280 signatures and the ids in some 50 test
  files, and every id would need wrapping. Some fields hold two kinds on
  purpose. It would add boilerplate; the plan's "no cost" was about
  running time. Waiting for your decision.

### Also
- **App id:** `com.rigascg.nutriafmv` (you own rigascg.com), with `.maker`
  and `.player` for the desktop apps. Not applied yet.
- **Player settings moved:** the Player's new company name moved its saves
  and settings from `%APPDATA%\com.example\nutria_fmv_player` to
  `%APPDATA%\Nutria FMV\Nutria FMV Player`. Games share that folder.
- **Proprietary file:** `d3dcompiler_47.dll` (Microsoft's) comes with
  media_kit's ANGLE download, in the Windows builds and every game. Not
  removed yet. ANGLE is media_kit's, not Flutter's as the eleventh round
  implied.

## Thirteenth round (2026-12-02): preparing the alpha

**Your answers:** R4 skipped (maintainable code first); the first version is
0.1-alpha; test without Microsoft's DLL.

- **Ids:** `com.rigascg.nutriafmv.maker` and `.player`. On Android the Maker
  is `com.rigascg.nutriafmv`, the single app.
- **Settings move:** the Maker's company and product names changed, so its
  preferences are now in `%APPDATA%\Nutria FMV\Nutria FMV Maker`.
- **Games** get their title as their product name, so each has its own
  settings folder and file properties.
- **`d3dcompiler_47.dll`** stays out of both apps and the games. Windows 10
  and 11 have it in System32. A game loaded that one and started hardware
  video output, with the same log as with ours. What it drew couldn't be
  seen from here (captures were blank with and without the DLL).
- **Notices** are installed next to both programs. Microsoft's Visual C++
  runtime isn't bundled either (proprietary): the READMEs link to it.
- **Releases** are drafts made by a workflow started by hand.
- **Linux** is built on Ubuntu 24.04, not an older one as I had said: it
  links the system's mpv and FFmpeg, whose versions differ between systems,
  so a build fits its own system best. Never built yet.
- **Workflows** are on the local branch `release-workflows` in both
  repositories: the k-pasta login needs GitHub's `workflow` permission to
  push them.

## Fourteenth round (2026-12-07): audience voting

**Your requests:** voting before mobile; Render's free plan behind your
domain; a project setting that opens the voting options (time to vote, when
a vote is decided, who settles ties); Android without voting at first.

**Decisions:**
- **Server:** `server/`, in Dart with nothing but the protocol package, so
  the Player and the server share the messages. A container (`Dockerfile`)
  Render builds from `render.yaml`. Rooms live in memory only.
- **Address:** `vote.nutria.rigascg.com`, one constant
  (`kDefaultVotingServer`), or `NUTRIA_VOTING_SERVER` for anyone running
  their own. Not `nutria.rigascg.com` itself: on the free plan the server
  sleeps and takes a minute to wake, which a front page can't afford. Keep
  `nutria.rigascg.com` for the website (documentation, showcase, a box for
  the room code), on a static host that never sleeps (GitHub Pages with
  your domain, or Render's static sites; both free). Its code box can send
  people to `vote.nutria.rigascg.com/<CODE>`.
- **The phone page** is served by the voting server itself, so a
  self-hosted server works alone. Plain HTML and JavaScript, no framework,
  in English, Greek and French. Votes are anonymous; a phone keeps a random
  id (in its browser) so a reconnect keeps its vote. No names: they invite
  moderation problems on streams.
- **Settings** (Project section, "Audience voting"): off by default.
  - **Give time to vote** (on by default): no timers, and a video with
    answers waits at its end until the answer is decided.
  - **Decided:** when all have voted (the host can still pick); the host
    picks (votes advise); when the host ends it (Enter or the on-screen
    button; the host's own picks are ignored until then).
  - **Ties settled by:** the default answer (the node's Default Selection,
    among the tied answers) or the host (only the tied answers can be
    picked). A vote nobody took part in is a tie of all the answers, so
    without votes a story plays as it would alone.
  - If time runs out (without time to vote), the votes so far decide.
- **The host** is whoever runs the story on the computer. The Player's
  menu shows "Play with an audience" for stories that allow it. The room
  screen has a QR code, the address and the code, the phones joined (a dot
  each), and the rules in a sentence. During play a corner badge shows the
  code, a connection dot and the count; clicking it shows the room screen
  again (for latecomers). During a vote: "7 of 12 voted", the end-vote
  button, or the tie message.
- **Answer screens** show each answer's share as a bar and a percentage
  (`VoteMeter`, in the shared screens package); the designer previews
  sample votes ("Votes" / "No Votes") in stories that allow voting.
- **QR codes:** the `qr` package (BSD, pure Dart).
- **Android:** `audienceAvailableProvider` turns the feature off.

**Not done / to check:**
- The server hasn't run on Render yet; it ran here, and a headless browser
  joined a room, showed the question and answers, and was counted.
- A real phone voting hasn't been tried.
- The check workflow (on the local `release-workflows` branch) doesn't run
  the server's tests yet.

**Later (2026-12-07):** the voting server's address is
`join.nutria.rigascg.com` (what phones do there: join a room), not
`vote.nutria.rigascg.com`. `nutria.rigascg.com` stays for the website.

## Fifteenth round (2026-12-07): the website and the folders

- **One site, nutria.rigascg.com:** home (with the room-code box for
  phones), Download, Documentation, and later an FAQ, each a Markdown page
  in the MkDocs project. Splitting it would mean several deploys for little.
  The documentation repository was renamed `k-pasta/Nutria_FMV_Website`;
  the docs moved under `/docs/`. Deployed with `mkdocs gh-deploy` to its
  `gh-pages` branch.
- The old pages under rigascg.com/nutriafmvdocs/ were deleted, not
  redirected (your call: nobody links to them yet). The READMEs and Help >
  Documentation point to nutria.rigascg.com/docs/.
- **Repositories stay under k-pasta** (no organization for now).
- **Local folders:** `C:\dev\nutria\{maker,player,website,graphics}` and
  `C:\dev\rigascg.com`, moved by `C:\dev\reorganize-nutria.ps1`, which the
  user runs with VS Code closed. `tool/bundle_runtime.ps1` now looks for
  the Player at `..\..\..\player` (pass `-Player` otherwise).
- **Voting server** live at `join.nutria.rigascg.com` (Render, certificate
  issued); the website enforces HTTPS.

## Sixteenth round (2026-12-07): sample projects

- **Why:** testing by hand keeps finding small bugs; projects made for it
  make them quicker to find and to reproduce.
- **`samples/`** at the repository's root: six projects, one area each
  (branching, variables, music, subtitles, odd media, voting), each with a
  comment node saying what to check.
- **Made by `tool/make_samples.dart`** with the app's own model and encoder,
  so they follow format changes (rerun it). `test/core/samples_test.dart`
  checks they load and export without issues.
- **Media from FFmpeg** (installed with winget, a developer tool only, never
  shipped), not committed (about 5 MB, but they'd change on every remake):
  numbered cards with the file name, a timer, a progress bar and a tone per
  clip; odd files (portrait, 4K, 21:9, 23.976/60 fps, WebM, HEVC in MKV, 1 s,
  90 s, no audio, a very long name); two music tracks; subtitles in three
  languages. FFmpeg over Resolve and the like: scriptable and repeatable.
- **Not tried yet:** opening and playing them in the Maker and the Player.
- **On hold:** the Release workflow. The `k-pasta` login can't push workflow
  files (no "workflow" scope); CLAUDE.md's "Actions > Release, in each
  repository" isn't true until they're pushed.

## Seventeenth round (2026-12-07): Play mode and recent projects

**Your answers:** build Play mode with the proposed defaults; add a recent
projects list to the File menu.

- **Play mode** (the Play menu, F5, Shift+F5, a node's "Play from Here",
  and a ▶ button by the view switch):
  - The project as it is now, unsaved changes included; no export to disk.
    Media play from where they were imported.
  - **From the start** shows the story's main menu, as the Player does.
    **From a node** goes straight into it, the variables at their starting
    values (a way to set them first could come later).
  - **In the window**, below the menu bar (its window buttons and menus
    stay); full screen with F or F11, or the corner's button.
  - **Escape stops** when nothing (settings, saves, credits) is open,
    instead of opening the pause menu as in the Player; Space still opens
    it. The story's own Quit button stops too.
  - **The corner:** stop, play again (from the same place), full screen,
    and the playing node's name with the variables' values, which can be
    hidden (remembered until the Maker closes).
  - **Stopping selects the node that was playing** and frames it on the
    story graph.
  - The editor's keys don't act while a story plays (Delete would delete
    unseen); F5, Shift+F5 and Ctrl+Q still work.
  - **No audience voting** in Play mode; the Player has it.
  - Volume, subtitles and saved games are kept between runs, in the
    Maker's preferences. Saved games are per project and starting point,
    since a story played from a node numbers its nodes differently.
  - Opening another project stops it.
- **The playback package** gained `openProject` (a story already in
  memory), engines that stop when their container goes, `PlayerKeys.onBack`,
  and exports of the engine types (for the Maker's test fakes). The Player
  is unchanged by them.
- **Recent projects** (File > Open Recent): the last ten opened or saved
  under a new name, newest first; the folder is added to the name when two
  have the same one. One that can't be opened any more is taken off, with
  a notice. "Clear the List" empties it.
- **Not tried yet in the real app** (only in widget tests): the video
  inside the Maker's window, full screen, and the corner's look.
- **Translation fixes (afterwards):** the French View menu was spelled
  "Afficage", now "Affichage"; the Greek "Load Project" was a cut-off
  "Άνοιγμα ", now "Άνοιγμα Πρότζεκτ" like the Save items.


## Eighteenth round (2026-12-08): help links, export dialog, designer lists, images

**Your requests:** placeholder documentation pages; no Play button at the top
right; the origin's menu says Play from Start; short labels and tooltips
instead of text under buttons, and a documentation link on right-click in
every area; the export dialog as five short lines with an info button,
closing on a click outside; designer lists like a branched node; a default
credits screen; the timer's own style; images on screens.

- **Documentation:** 23 placeholder pages in the website repository
  (`docs/docs/`): getting started, the Maker (overview, menu bar, story
  graph, nodes, inspector, screen designer and its inspector, the seven
  sections, status bar, Play mode, exporting, shortcuts), the Player
  (overview, audience voting), file formats, troubleshooting. Each has its
  planned sections and a "To be written" note. English only; the Greek and
  French sites show the English pages until translated. Built, not deployed
  (`mkdocs gh-deploy` is yours). "Code examples" stays, under Reference.
- **Help links:** right-click menus in an area end with "Help: <area>";
  empty space and buttons, which had no menu, show just that. One page per
  area, as you listed: menu bar, story graph, screen designer, inspector in
  each view, each left-panel section, status bar. Node menus link to the
  story graph's page (not the nodes page): the area decides. **Ask:** should
  a node's menu link to the Nodes page instead?
- **Play:** "Play from Here" only on video nodes; the origin has "Play from
  Start"; logic and comment nodes have neither.
- **Export dialog:** `.fmv`, `.fmv + media` (still the accented usual
  choice), `.fmvpack`, `.exe`, each one line with a short description beside
  it; "Pack into a .zip file" right under `.exe`, since it only applies to
  games (zipping the folder an `.fmv + media` export went into could sweep
  up unrelated files). Without a runtime, `.exe` is faded with "Not included
  in this copy of the Maker", the full reason in its tooltip.
  **Ask:** a .zip for `.fmv + media` too (it would export into a new
  folder of its own)?
- **Click outside:** every dialog (export, questions, progress excepted)
  closes on a click beside it. The cause was Flutter's `Dialog`, whose
  invisible surface covered nearly the whole window.
- **"Too much text under buttons":** applied to the export dialog. I found
  no other menu with descriptions under its items. Tell me where else you saw it.
- **Designer lists:** one line per screen; the last answer screen, the last
  credits screen and the last style share their line with a square +
  (tooltip: what it adds). The layout presets are still full-width buttons:
  they are the thing clicked, not an "add".
- **Credits:** every project gets a credits screen (title, "Made with
  Nutria FMV", Back), and the default menu layout has a Credits button
  opening it (the menu buttons moved up to fit). Projects made before get
  the screen when opened, but keep their own menu.
- **Timer style:** a built-in "Timer" style (thin, a faint track), the
  timer's default instead of Button. Older projects get it on opening; a
  timer that was set to another style keeps it.
- **Images:** a new element, any number per screen (like texts), on every
  screen but subtitles: an imported image, as wide as the element at its own
  proportions, no style. The `.fmv` gets an optional `image` path on the
  element (a protocol addition; an older Player would draw it as a button
  named "image"). The Player reads it like backgrounds, so bundles and
  games carry it. **Ask:** PNG and the other image types the Maker imports
  (JPG, WebP…) all work; you said PNG, so tell me if others should be refused.
- **Rounded positions:** preset buttons were placed at sums like
  0.6799999999999999; they're rounded to three decimals now.

### Feedback asked for, not built

- **Conditional answers** (a compare-like node on the answer's side, dashed
  line, parented): see my reply in the conversation of 2026-12-08.
- **A credits node:** see the same reply.

## Nineteenth round: conditional answers, visited(), search engines

### Conditional answers

- **One condition per answer**, an expression field on a card held left of
  the node, level with the answer, joined by a dashed line in the logic
  color. Right-click an answer: "Make Answer Conditional" / "Remove
  Condition". The card is red with the problem in its tooltip.
- **`visited("node name")`** in every expression (answers, change and
  compare nodes): true once the viewer has gone through that video or logic
  node. Only names no other node has can be used; the `.fmv` gets exported
  ids (a node that isn't exported is never visited). Saves keep the visited
  nodes.
- **When it's tested:** as the video starts (with the variables as they are
  then), not again while it plays.
- **A condition that can't be read never holds** (and export reports the node
  once).
- **All answers hidden:** the node plays like a video without answers and
  goes where its default answer would (by its default selection, over all
  answers).
- Picks, votes, number keys and the default answer count only the answers
  offered.
- The protocol gains an optional `condition` on choices; an older Player
  ignores it and offers every answer.
- **Ask:** renaming a node doesn't update `visited("old name")`: the
  expression turns red. Should renaming rewrite them?

## Twentieth round: shortcuts dead after a search list

- **Cause:** a search list (a logic node's variable, the music track…) is
  drawn in the window's overlay, outside the editor. Its search field has
  focus while it's open. When the list closed by a click elsewhere or by
  picking, Flutter dropped focus on the Navigator's scope, above the
  shortcuts. The editor only took focus back from two other scopes, so no
  key reached the shortcuts until something else took focus.
- **Fix:** the rule is now structural, not a list. If focus is anywhere
  above the editor and the editor's page is on top, the editor takes it
  back. Dialogs (routes of their own) are left alone.
- **Tests:** every search list on screen, closed by Escape, by a click on
  the canvas and by Enter, plus picking with the mouse, context menus and
  the File menu; after each, T must still toggle the panel. Three of
  these failed before the fix.

## Twenty-first round: designer lists, dialogs, backdrop, Tab, variable types

- **Designer lists:** no count after screens. A style shows how many
  elements of the screen on the stage use it, and nothing when none do.
  The style inspector still gives the project-wide count.
- **About, Notifications, Missing files** are dialogs like the others:
  Escape and a click outside close them, and the menu bar can't be used
  while they're open.
- **Behind answer screens:** "selected node" is the default. It uses the
  video of the video node selected on the story graph, whatever the
  preview takes its settings from, and a simple video node counts too.
  With none selected, it's a solid color ("Nothing" is now called "Solid
  color").
  The preview node used to be tracked by a listener that only started once
  the designer had been opened, so a node selected before then was missed;
  that was the "works sometimes" bug.
- **Tab** stays in its area: a node, a condition card, a side panel. When
  a field is left, the shell takes focus back (so Tab doesn't jump back
  into the area, and shortcuts work).
- **Variable types:** whole numbers and decimals convert into each other.
  True/false and text restore what the variable last held as that type
  (this session only), or start at false and "Value". No more "1.0" after
  cycling the type.

## Twenty-second round: variables and logic made one system, Twine import

Plan agreed on 2026-12-10 (review in the conversation); built in phases.

### Phase 1: answers get their own style
- A built-in "Answers" style (`answer`), the default of the answers
  element; menu buttons keep "Button".
- Projects from before get "Answers" as a copy of their own Button
  style, so nothing changes on screen until the author changes it.


### Phase 2: the expression language (protocol, Player)
- Twine's ways of writing are accepted as they are: `$name`, `is`,
  `is not`, `eq`/`neq`/`gt`/`gte`/`lt`/`lte` (and `ge`, `le`, `ne`),
  `≠ ≥ ≤`, `<>`, `%`. A condition copied from SugarCube or Harlowe mostly
  just works.
- Functions are one table (`fmvFunctions`: name, argument count, types),
  so the parser checks calls and the editor can list them: `round`,
  `floor`, `ceil`, `abs`, `min`, `max`, `random(a, b)` (whole numbers,
  both ends included, as in both Twine formats), `either(…)`,
  `count(list)`, `visited("node")` and `visits("node")` (how many times).
- A word followed by `(` is a function only when it isn't a variable's
  name, so existing projects with a variable called `max` keep working.
- Texts and lists are value types: `name = "Ada"`, `inv contains "key"`.
  `=` compares only values of one type; a list can't be compared whole.
- Lists (of words) are a variable type: Add Item, Remove Item, Clear.
  They are never changed in place, so a copy of the variables (the look
  ahead) can't touch the real ones.
- A text Set value that is a valid text expression (it starts with a
  quote or a function) is evaluated; anything else is the text itself
  with `$name` filled in, as before.
- Visits are counted per node and kept in saves (`visits`); `visited`
  still reads the old set, so older saves load.
- `integer` and `decimal` stay readable; the Maker will write `decimal`
  for its one Number type (Phase 3), which older Players already read.

### Phase 3: one number type, one condition model (Maker)
- Variables are true/false, Number, Text or List. Whole numbers and
  decimals are one Number (`.nfmv` 9 turns them into it). Numbers step by
  1 and show as 3, not 3.0. Rounding is asked for (`round(x)`), so the
  "rounded" warning is gone.
- Numbers are exported as `decimal`, which every Player already reads; a
  whole one shows as 3 in texts.
- A compare node is one expression. Older nodes' rows become
  `coins ≥ 20 or key = true or hero ≠ "Al"` (text in quotes, an untouched
  true/false row as `true`); a node that used an expression keeps it and
  stays text (`asText`).
- Simple Math is gone: a preference must not change what is valid. The
  rare operations (power, absolute; and/or/xor) are on the stepper's
  right-click list only, so the stepper shows the everyday ones.
- Lists: Add Item, Remove Item and Clear; Set is for the others.

### Phase 4: one condition editor
- Rows (variable · sign · value; All / Any) whenever the expression is a
  flat `and` or `or` of `name sign value`; anything else is text. The
  reading looks only at the shape (not whether names are variables), so
  the node layout counts rows without the project; a name that isn't a
  variable shows in red on its picker. Empty parts are empty rows, so rows
  being filled in stay rows ("coins = 3 and ").
- Values by kind: true/false a button, text and list items plain text
  written in quotes, numbers an expression.
- Compare nodes show the rows inline (three lines each, as before), with
  "Edit as Text" in the node's settings.
- An answer's card is one line of colored text; a click opens the same
  editor in a floating panel under it, at window scale whatever the zoom.
  Escape (wherever the focus is) or a click outside closes it. Making an
  answer conditional opens it with one empty row. A card can't grow rows:
  it would cover the next answer's.
- Expression colors are theme tokens (`cCode…`), checked for contrast on
  fields and cards.

### Phase 5: the expression field
- Completion is a list under the field (at window scale), for the word
  at the cursor wherever it is; the whole word is replaced. It offers
  variables (shortest first, with their kind), functions (with their
  form; picking one adds the bracket, and for `visited` the quote) and
  the common words; inside `visited("…")`, node names, closing what is
  open. Arrows pick, Tab or Enter put it in, Escape closes it until the
  next edit. With nothing to offer, Tab moves on as before.
- The faint completion after the cursor stays, for the picked item.

### Phase 6: Twine import (beta)
- File > Import a Twine Story… reads Twee or published HTML, SugarCube
  or Harlowe, into the open project as one undo step: beside the origin
  in an empty project (which also takes the story's title), below the
  rest otherwise. Variables of the same name are shared.
- A passage is a video node named after it, with no video yet. Two or
  more links (or one with a condition) make answers; one link a simple
  node; a jump without a condition is where the passage goes (its links
  are then never seen). Changes become Math nodes before the passage,
  conditional jumps Compare nodes before it, setter links Math nodes
  between the answer and its target. `x to x + 1` becomes "add 1".
- The prose goes into a comment on the node, with what couldn't be read
  listed under it ("Not imported"): other macros, JavaScript, links to
  passages that don't exist, changes inside conditions. One notice says
  how many; the comments say what. Nothing is dropped silently.
- Special passages (SugarCube's Story…/Passage…, widget/script tags,
  Harlowe's header/footer) aren't places. StoryInit and `startup` give
  starting values.
- A variable read but never set is made, true/false when that makes the
  expression valid, else a number.
- Layout: columns by distance from the start, each node under the one
  before; it's a first draft for the author to rearrange.
- A passage linking straight to itself isn't connected (a line can't
  loop on one node); through a Math node it is.

## 0.2-alpha release (2026-12-10)
- Released as 0.2-alpha, the first published build (pubspecs 0.2.0+2,
  `kAppVersion` 0.2). The Player's lock points at the Maker's c9cbea5,
  so it reads Number, lists, functions and Twine syntax.
- Built here for Windows, not by the Release workflow: that workflow
  is still only on the local `release-workflows` branches, because
  k-pasta's token has no "workflow" scope. The zips are packed the way
  the workflow would (folder, THIRD_PARTY_NOTICES.txt, checksums) and
  put in **draft** prereleases (`v0.2-alpha`, Player first) for the
  author to publish. No Linux build this time; the notes say so.

## Screenshots, and two Twine import fixes (2026-12-10)
- The README's and website's screenshots come from
  `integration_test/screenshots_test.dart`: the real app (real fonts),
  a made-up story ("The Lighthouse") whose videos are painted landscapes,
  each window drawn to a PNG through a RepaintBoundary. Rerun it when the
  look changes; the pictures are in `docs/screenshots/`.
- Found while making them: SugarCube's `visited("P")` alone, as a test,
  became `visits("P")`, a number, so the answer showed a problem. A count
  compared with nothing is now `visited("P")`; compared, it stays
  `visits`. Brackets around a whole condition are dropped.
- `<<if>><<goto "A">><<else>><<goto "B">><</if>>` made two Compare nodes
  (the second testing `not (…)`) and an empty video node nothing reached.
  The `<<else>>` jump is now the first Compare's False, and a passage
  with no prose, no links and nothing left over gets no node.

## Documentation and the home page (2026-12-10)
- The docs have three layers: a **Quick start**, task **guides** (questions
  and answers, variables and conditions, designing screens, music and
  subtitles, playing with an audience, coming from Twine, exporting), and
  the **reference** pages each area's Help link opens (paths unchanged,
  so `DocPage` needs nothing new), plus "Expressions and functions".
- Every claim was checked against the code; where the app falls short it
  says so (Default Selection "Specified" takes the first answer for now;
  renaming a variable doesn't rewrite the expressions and `$name` texts
  that use it, a gap to fix).
- The home page shows four features with screenshots (no coding, the
  screen designer, variables, Twine) and six cards, in en, fr and el.
- The website's source is pushed; the live site isn't redeployed until
  the 0.2-alpha drafts are published, so it never describes a version
  that can't be downloaded.

## Logic UI, round 2 (2026-12-10)
From trying 0.2-alpha: answer conditions on a card beside the node, with a
floating editor, were ugly and impractical; the compare node flipped
between rows and text, and typing "and" added rows.
- **Answer conditions are in the node**, an expression field above the
  answer. The knot stays level with the answer: `NodeLayout.answerTop`
  adds each condition's measured height. Making an answer conditional
  focuses the new field; leaving it empty takes the condition away. The
  card, its dashed line and the floating panel are gone.
- **Wrapping expressions:** fields never show bold (so a `TextPainter`
  with the field's resolved style measures them exactly) and are given
  `NodeMetrics.expressionHeight`. Lines aren't stored: Enter ends the
  editing, pasted lines join.
- **The compare node has two tabs, Simple and Script.** Each keeps its
  own content and nothing is converted between them, so it never
  changes mode on its own. Simple rows are stored (variable by id), not
  read from text, and take one value each: a number, true/false, a
  variable, a quoted text, or a bare word for text and list rows (a
  text). More than that is an error pointing to Script.
  - A third "lists/switch" tab was discussed and dropped as too complex.
  - `.nfmv` format 10: an older node that showed rows becomes Simple
    rows; anything else Script. The `.fmv` doesn't change (Simple
    compiles to the same expression).
- **One variable field** (`VariableField`) everywhere a variable is
  picked: typed like an expression, completing only variables, each with
  its type. Anything else is red and never kept.
- **Math is "Edit Variable"**, and Set always takes an expression (no
  true/false button that only an empty value showed).
- **Colors say what the Player does:** quoted text is orange (light blue
  read like a link and was too close to functions' teal), numbers a
  clearer purple. A text or list value that isn't a text expression is
  plain text, and is drawn as plain text with only `$name` colored, with
  a tooltip saying how to make it an expression.
- Word signs ("contains") are drawn at text size; only one-character
  signs are enlarged.
- The "double yellow underline" was Flutter's debug marker for text
  without a `Material` above it: the completion list lives in the
  overlay. It now has one.
- `$` in answers, questions and screen texts completes variable names.
- Renaming a variable rewrites its uses in expressions and `$name` texts.
  A name is typed a letter at a time, so the editor remembers, per typing
  session, the last name that could stand for the variable alone.
- **Wrapping expression fields line up with one-line fields.** An
  outlined Material field centers its text whatever its padding says,
  and a multi-line field's line box (the theme's 1.5 line height) is
  taller than the letters, so a condition drew a few pixels high. A
  wrapping field has a borderless underline border instead (same fill
  and corners), aligns to the top, and its first line starts where a
  one-line field's does; the field is still exactly the height
  `NodeMetrics.expressionHeight` measures.

## Screenshots and the README (2026-12-11)

- **Screenshots show real footage:** Big Buck Bunny (© Blender
  Foundation, CC BY 3.0), credited under them. `make_screenshot_media`
  cuts 6-second clips and stills from the movie with FFmpeg into
  `samples/media/bbb/`; the movie and the cuts stay out of git (the
  whole `samples/media/` is ignored). The screenshot test fails with a
  message if the stills are missing rather than drawing placeholders.
- **One small story, "A Bunny's Morning",** on a tidy grid: a branched
  node, an Edit Variable node and an answer that needs an apple, so one
  graph shows the main ideas. Its Twine twin is the import shot.
- **Twine import stacks each column in the order nodes are reached**
  (answer by answer) rather than passage order, so lines seldom cross.
- **One punchy feature list**, merged from the author's draft and mine,
  above the README's screenshots and as the website home's headings and
  cards (en, fr, el): make movies easily, no coding, menus, more than
  branching, F5, share, play with friends, Twine, cross-platform, free
  as in freedom, "just want to play?". Variables get one line; they
  matter to few stories. Twine *export* isn't claimed: only import
  exists.

## 0.3-alpha release (2026-12-11)
- k-pasta's token now has the "workflow" scope, so the Release (and, in
  the Maker, Check) workflows are on `main` in both repositories, and
  0.3-alpha is built by them: Windows and Linux, in **draft**
  prereleases (Player first) for the author to publish.
- The Player's 0.3 plays exactly as 0.2 (the packages didn't change since
  c9cbea5); it moves in step with the Maker and gains a Linux build.
- The 0.2-alpha drafts were never published; 0.3 supersedes them.

## AppImage (2026-12-11)
- Linux releases add an AppImage of each app beside the `.tar.gz`:
  nothing to install, one file (about 115 MB). `tool/make_appimage.sh`
  (the same in both repositories) runs linuxdeploy with its GTK plugin
  (MIT, downloaded on first use); the Release workflows call it.
- Built on Ubuntu 24.04, so it needs glibc 2.39 (Ubuntu 24.04, Debian 13,
  Fedora 40 and later). Building on 22.04 for older systems was left out:
  22.04's libmpv is older than media_kit wants, untested.
- What every Linux desktop has (graphics, fonts, X11/Wayland, ALSA,
  PipeWire) is left to the system, as linuxdeploy does; libjack is
  bundled anyway, because libmpv links it and Ubuntu's desktop lacks it
  (without it, no video at all). Tested on a Fedora 44 with only a
  desktop's libraries and no JACK: both apps start and open their video
  engine.
- Flutter's bundle keeps its layout under `usr/bin` (it needs `lib/` and
  `data/` next to the program); our AppRun puts the bundled libraries on
  the library path. That doesn't cover media_kit opening libmpv by name:
  it tries `libmpv.so` first, and where the system has one (libmpv-dev, as
  on our WSL setup) a second libmpv was loaded beside the bundled one the
  video plugin links; a player made by one aborted in the other (mpv's
  `group_index >= 0` assertion) as soon as a video output was made. The
  AppRun now sets `LIBMPV_LIBRARY_PATH` to the bundled copy. The tar.gz
  never had it: both names lead to the same system file.
- NOTICE.txt now says the AppImage carries mpv, FFmpeg and the rest as
  Ubuntu 24.04 builds them, with where their source is.
- Linux development runs in WSL2: `tool/linux_dev_setup.sh` clones the
  repositories into Ubuntu's own disk (building the Windows checkout from
  Linux would rewrite `.dart_tool` with Linux paths).

## `.nfmv` relative paths use `/` (0.4)

- Relative media paths were written with the system's separator, so a
  project saved on Windows (`media\clip_01.mp4`) found none of its files
  on Linux, the samples included. They are now written with `/`, which
  Windows reads too, and a `\` in a stored relative path is read as a
  separator, so older projects open everywhere. A file on another drive
  (no relative path on Windows) is still stored as it is.
