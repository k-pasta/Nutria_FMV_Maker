# Sample projects

Small projects for trying the Maker and the Player by hand. Each one tests
one area and has a comment node saying what to check.

| Project | What it tests |
| --- | --- |
| `01_branching` | answers, the question, timers, default answers, a loop, pause on end |
| `02_variables` | change and compare nodes, saving and loading with variables |
| `03_music` | music tracks: keep, crossfade, fade out, start again |
| `04_subtitles` | subtitles in three languages, formatting, wrapping, missing languages |
| `05_odd_media` | portrait, 4K, 21:9, 23.976 and 60 fps, WebM, HEVC, 1 s and 90 s clips, no audio, a long file name |
| `06_voting` | audience voting, ties |

## Making the media

The media aren't committed: they are made by FFmpeg. Install it
(`winget install ffmpeg`), then, from `nutria_fmv_maker/`:

```sh
dart run tool/make_samples.dart          # makes what's missing, rewrites the projects
dart run tool/make_samples.dart --force  # remakes every media file too
```

Every clip shows its number, its file name, a timer and a progress bar, and
beeps once a second in a tone of its own, so it's always clear which clip is
playing and where.

The six projects above are built in `tool/make_samples.dart`: change them
there, not in the Maker, or the next run overwrites them. Projects you add
here yourself (a bug to reproduce, say) are left alone; put their media in
`media/` too, or next to them. `test/core/samples_test.dart`
checks that they still load and export cleanly.

## Screenshots

The README's screenshots use Big Buck Bunny (© Blender Foundation, CC BY
3.0). Put `big_buck_bunny_1080p_h264.mov` in `media/`, then run
`dart run tool/make_screenshot_media.dart`, which cuts the clips and
stills the screenshot test shows into `media/bbb/`.
