// The Player with no story: the button to open one, and why the last one
// couldn't be opened (in a game, only why).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutria_fmv_playback/src/app/playthrough.dart';
import 'package:nutria_fmv_playback/src/app/window.dart';

/// What shows while no story is loaded.
class NoStoryScreen extends ConsumerWidget {
  const NoStoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final problem = ref.watch(playthroughProvider.select((p) => p.problem));
    final canOpen = ref.watch(canOpenStoriesProvider);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!canOpen && problem == null)
            const Text(
              "This game's story is missing: it should be the file "
              'story.fmvpack, next to the game.',
              style: TextStyle(color: Colors.white70),
              textAlign: TextAlign.center,
            ),
          if (canOpen)
            FilledButton(
              onPressed: ref.read(playthroughProvider.notifier).openStory,
              child: const Padding(
                padding: EdgeInsets.all(12),
                child: Text('Open a Story…', style: TextStyle(fontSize: 18)),
              ),
            ),
          if (problem != null)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Couldn\'t open $problem: it isn\'t a story made with '
                'Nutria FMV Maker, or it can\'t be read.',
                style: const TextStyle(color: Colors.white70),
                textAlign: TextAlign.center,
              ),
            ),
        ],
      ),
    );
  }
}
