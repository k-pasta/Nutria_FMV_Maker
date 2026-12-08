// The answers over the video, on the node's answer screen.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutria_fmv_playback/src/app/audience.dart';
import 'package:nutria_fmv_playback/src/app/playthrough.dart';
import 'package:nutria_fmv_playback/src/ui/default_screens.dart';
import 'package:nutria_fmv_playback/src/ui/screens/player_screen.dart';
import 'package:nutria_fmv_protocol/nutria_fmv_protocol.dart';
import 'package:nutria_fmv_screens/nutria_fmv_screens.dart';

/// The answers over the video, once it's time to choose, on the node's
/// answer screen.
class ChoicesOverlay extends ConsumerWidget {
  const ChoicesOverlay({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(playthroughProvider);
    final notifier = ref.read(playthroughProvider.notifier);
    final story = notifier.story!;
    final node = notifier.currentNode;
    if (node == null || !p.choicesShown) return const SizedBox.shrink();
    final settings = notifier.settingsOf(node);
    // The audience's votes on these answers, if it votes.
    final votes = ref.watch(
      audienceProvider.select((a) => a.voteId == p.voteId ? a.counts : null),
    );
    final hostPicks =
        p.tie != null ||
        !p.voting ||
        story.project.voting?.decision != FmvVoteDecision.hostEndsVoting;
    final remaining = p.duration - p.position;
    final timeLeft = fmvTimeLeft(
      showTimer: settings.showTimer,
      selectionTimeMs: settings.selectionTimeMs,
      remainingMs: remaining.inMilliseconds,
      picked: p.picked != null,
      waiting: p.waitingAtEnd,
    );
    final design = designedOr(
      story.project.choiceScreenOf(node),
      kDefaultChoiceScreen,
    );
    final layout = design.elements
        .where((e) => e.kind == 'choices')
        .firstOrNull;
    // Only the answers whose condition holds.
    final answers = [for (final c in notifier.offeredChoices) c.text];
    // The screen comes in over its fade-in (once per video), and fades out
    // after a pick while the video waits; its own background goes over the
    // video.
    return TweenAnimationBuilder<double>(
      key: ValueKey(p.nodeId),
      tween: Tween(begin: 0, end: p.leaving ? 0 : 1),
      duration: Duration(
        milliseconds: p.leaving ? design.fadeOutMs : design.fadeInMs,
      ),
      curve: Curves.easeOut,
      // The keys (shared with the Maker's preview) highlight and pick.
      builder: (context, visibility, _) => ChoiceInput(
        key: ValueKey(p.nodeId),
        count: answers.length,
        layout: layout?.layout ?? FmvChoiceLayout.vertical,
        rotation: layout?.rotation ?? 0,
        aspect: MediaQuery.sizeOf(context).aspectRatio,
        enabled: p.picked == null && hostPicks,
        onPick: notifier.pick,
        actions: gamepadActions(),
        builder: (context, highlight) => PlayerScreen(
          screen: design,
          visibility: visibility,
          content: ScreenContent(
            question: node.question,
            answers: answers,
            picked: p.picked,
            pickedByDefault: p.pickedByDefault,
            focused: highlight.focused,
            pressed: highlight.pressed,
            onFocus: highlight.focus,
            timeLeft: timeLeft,
            onAnswer: hostPicks ? notifier.pick : null,
            votes: p.voting ? votes : null,
            votable: p.tie?.toSet(),
          ),
        ),
      ),
    );
  }
}
