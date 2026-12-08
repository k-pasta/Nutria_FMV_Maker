# Nutria FMV Maker

**Nutria FMV Maker** is a free and open-source editor for interactive movies: branching video stories where the viewer chooses what happens. You connect videos in a node graph, design the menus and answer screens, and export a story for [Nutria FMV Player](https://github.com/k-pasta/Nutria_FMV_Player), or as a game of its own for Windows. It's published under the **GPLv3 license**.

Website, downloads and documentation: **[nutria.rigascg.com](https://nutria.rigascg.com)**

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
