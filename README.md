# Nutria FMV Maker

**Nutria FMV Maker** is a free and open-source editor for interactive movies: branching video stories where the viewer chooses what happens. You connect videos in a node graph, design the menus and answer screens, and export a story for [Nutria FMV Player](https://github.com/k-pasta/Nutria_FMV_Player), or as a game of its own for Windows. It's published under the **GPLv3 license**.

Website, downloads and documentation: **[nutria.rigascg.com](https://nutria.rigascg.com)**

![The story graph: each video is a node, and the lines between them are the paths through the story](docs/screenshots/story-graph.png)

| | |
| --- | --- |
| ![The answer screen designer, over the video it follows](docs/screenshots/answer-designer.png) | ![The main menu, designed over a still from the film](docs/screenshots/menu-designer.png) |
| **Answer screens**: how the choices look over the video, designed without code. | **Menus**: main menu, pause, settings, saves and credits, in the story's own style. |
| ![An answer offered only once the viewer has picked an apple](docs/screenshots/conditions.png) | ![A Twine story imported: passages became video nodes, links became answers](docs/screenshots/twine-import.png) |
| **Choices that remember**: an answer can wait until the viewer has done something earlier. | **From Twine (beta)**: plan the story in Twine, then bring it in as a film. |

<sub>Footage: [Big Buck Bunny](https://peach.blender.org/) © Blender Foundation, [CC BY 3.0](https://creativecommons.org/licenses/by/3.0/).</sub>

## What it does

- **Branch your film on a graph.** Drop in your videos, connect them, and write the questions and answers the viewer picks from.
- **Design what the viewer sees.** Answer screens, menus, timers and fonts are laid out by hand, and look the same in the Player.
- **Play it at once.** F5 plays the story as it is, unsaved changes included, from the menu or from any node.
- **Share it.** Export a `.fmv` file for Nutria FMV Player, or a standalone game for Windows with its own name and icon.
- **Subtitles and music.** Link subtitle files to videos, and give scenes background music that carries across them.
- **Let a room vote.** With audience voting on, people in the room pick the answers on their phones, and the most votes decide.
- **Remember choices.** Variables and conditions, for stories that need them.
- **Import from Twine (beta).** SugarCube and Harlowe stories become nodes, answers and conditions.
- **Free software**, under the GPLv3, with no account and no tracking.

**This is an alpha.** Things can break and change. Keep backups: a newer alpha may not open projects exactly as you left them, and an older one can't open newer projects.

## Install

Download it from the [releases page](https://github.com/k-pasta/Nutria_FMV_Maker/releases).

- **Windows 10 or 11 (64-bit):** unzip it anywhere and start `nutria_fmv_maker.exe`.
  - Windows may say "Windows protected your PC", because the program isn't signed. Click **More info**, then **Run anyway**.
  - If it says a `VCRUNTIME` or `MSVCP` file is missing, install Microsoft's [Visual C++ Redistributable](https://aka.ms/vs/17/release/vc_redist.x64.exe).
- **Linux (experimental, built on Ubuntu 24.04):** install the libraries, unpack it and start `nutria_fmv_maker`:
  `sudo apt install libmpv2 libgtk-3-0t64 ffmpeg libtag1v5`

## Known limits

- Exporting a story as a game works on Windows only.
- Linux is barely tested.
- There are no automatic updates: download the next version here.

Found a bug? [Open an issue](https://github.com/k-pasta/Nutria_FMV_Maker/issues) with the version (Help > About), your system and what you did.

## More

- [Documentation](https://nutria.rigascg.com/docs/)
- Working on the code: [nutria_fmv_maker/README.md](nutria_fmv_maker/README.md)
