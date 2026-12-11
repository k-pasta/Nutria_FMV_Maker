# Nutria FMV Maker

**Nutria FMV Maker** is a free and open-source editor for interactive movies: branching video stories where the viewer chooses what happens. You connect videos in a node graph, design the menus and answer screens, and export a story for [Nutria FMV Player](https://github.com/k-pasta/Nutria_FMV_Player), or as a game of its own for Windows. It's published under the **GPLv3 license**.

Website, downloads and documentation: **[nutria.rigascg.com](https://nutria.rigascg.com)**

![The story graph: each video is a node, and the lines between them are the paths through the story](docs/screenshots/story-graph.png)

- **Make interactive movies, easily.** Drag in your videos. Draw lines. Done.
- **No coding required.** A video is a node, a choice is a line. Variables are a menu away.
- **Design your own menus.** Menus, answer screens, fonts, timers, effects: built by hand, shown exactly so.
- **More than branching videos.** Subtitles in any language. Music that flows between scenes. Choices that remember.
- **Press F5, watch it.** Play the story right in the editor, from the start or from any node.
- **Share it.** A standalone Windows game, a single `.fmvpack`, or a `.fmv` for the Player. More formats coming.
- **Play with friends (beta).** Open a room, and everyone votes from their phone. No app, no account, no setup.
- **Write in Twine, film in Nutria (beta).** SugarCube and Harlowe stories come in as nodes, answers and conditions.
- **Cross-platform.** Windows and Linux today, Android next. On the commute, in the classroom.
- **Free as in freedom.** Maker, Player, website and voting server: all GPLv3, nothing proprietary, no tracking.
- **Just want to play?** Get [Nutria FMV Player](https://github.com/k-pasta/Nutria_FMV_Player/releases).

| | |
| --- | --- |
| ![The answer screen designer, over the video it follows](docs/screenshots/answer-designer.png) | ![The main menu, designed over a still from the film](docs/screenshots/menu-designer.png) |
| **Answer screens**: how the choices look over the video, designed without code. | **Menus**: main menu, pause, settings, saves and credits, in the story's own style. |
| ![An answer offered only once the viewer has picked an apple](docs/screenshots/conditions.png) | ![A Twine story imported: passages became video nodes, links became answers](docs/screenshots/twine-import.png) |
| **Choices that remember**: an answer can wait until the viewer has done something earlier. | **From Twine (beta)**: plan the story in Twine, then bring it in as a film. |

<sub>Footage: [Big Buck Bunny](https://peach.blender.org/) © Blender Foundation, [CC BY 3.0](https://creativecommons.org/licenses/by/3.0/).</sub>

**This is an alpha.** Things can break and change. Keep backups: a newer alpha may not open projects exactly as you left them, and an older one can't open newer projects.

## Install

Download it from the [releases page](https://github.com/k-pasta/Nutria_FMV_Maker/releases).

- **Windows 10 or 11 (64-bit):** unzip it anywhere and start `nutria_fmv_maker.exe`.
  - Windows may say "Windows protected your PC", because the program isn't signed. Click **More info**, then **Run anyway**.
  - If it says a `VCRUNTIME` or `MSVCP` file is missing, install Microsoft's [Visual C++ Redistributable](https://aka.ms/vs/17/release/vc_redist.x64.exe).
- **Linux (experimental):** download the `.AppImage`, allow it to run (`chmod +x`, or Properties > Executable), and start it. Nothing to install; it needs a Linux at least as new as Ubuntu 24.04, Debian 13 or Fedora 40.
  - Or the `.tar.gz`, for Ubuntu 24.04 and its kin: install the libraries, unpack it and start `nutria_fmv_maker`:
    `sudo apt install libmpv2 libgtk-3-0t64 ffmpeg libtag1v5`

## Known limits

- Exporting a story as a game works on Windows only.
- Linux is barely tested.
- There are no automatic updates: download the next version here.

Found a bug? [Open an issue](https://github.com/k-pasta/Nutria_FMV_Maker/issues) with the version (Help > About), your system and what you did.

## More

- [Documentation](https://nutria.rigascg.com/docs/)
- Working on the code: [nutria_fmv_maker/README.md](nutria_fmv_maker/README.md)
