// What the Player shows: the button to open a story, the story's main menu,
// or the video with its answers, subtitles and the pause menu; settings,
// saved games and credits over them, and the audience's room. Screens are drawn by the shared
// nutria_fmv_screens package, as the Maker's designer shows them.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutria_fmv_playback/src/app/audience.dart';
import 'package:nutria_fmv_playback/src/app/playthrough.dart';
import 'package:nutria_fmv_playback/src/ui/audience/audience_badge.dart';
import 'package:nutria_fmv_playback/src/ui/audience/audience_room.dart';
import 'package:nutria_fmv_playback/src/ui/screens/menu_screen.dart';
import 'package:nutria_fmv_playback/src/ui/screens/no_story_screen.dart';
import 'package:nutria_fmv_playback/src/ui/screens/playing_view.dart';
import 'package:nutria_fmv_playback/src/ui/screens/saves_screen.dart';
import 'package:nutria_fmv_playback/src/ui/screens/settings_screen.dart';

/// The whole Player window.
class PlayerHome extends ConsumerWidget {
  const PlayerHome({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final phase = ref.watch(playthroughProvider.select((p) => p.phase));
    final settingsOpen = ref.watch(
      playthroughProvider.select((p) => p.settingsOpen),
    );
    final savesOpen = ref.watch(playthroughProvider.select((p) => p.savesOpen));
    final creditsOpen = ref.watch(
      playthroughProvider.select((p) => p.creditsOpen),
    );
    final roomShown = ref.watch(audienceProvider.select((a) => a.roomShown));
    return ColoredBox(
      color: Colors.black,
      child: Stack(
        children: [
          Positioned.fill(
            child: switch (phase) {
              Phase.noStory => const NoStoryScreen(),
              Phase.menu => const MenuScreen(),
              Phase.playing => const PlayingView(),
            },
          ),
          if (savesOpen) const Positioned.fill(child: SavesScreen()),
          if (settingsOpen) const Positioned.fill(child: SettingsScreen()),
          // Playing with an audience: the room's badge, or its screen.
          if (roomShown)
            const Positioned.fill(child: AudienceRoom())
          else if (phase != Phase.noStory && !creditsOpen)
            const Positioned(top: 16, right: 16, child: AudienceCorner()),
        ],
      ),
    );
  }
}
