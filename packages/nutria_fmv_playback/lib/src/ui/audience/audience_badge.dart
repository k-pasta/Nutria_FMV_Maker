// In a corner while a room is open: its code, how many phones are in it
// and whether it's connected; and, during a vote, how it's going.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutria_fmv_playback/src/app/audience.dart';
import 'package:nutria_fmv_playback/src/app/playthrough.dart';
import 'package:nutria_fmv_playback/src/services/voting_connection.dart';
import 'package:nutria_fmv_protocol/nutria_fmv_protocol.dart';

/// The corner of the screen for the audience: the button that opens a
/// room (in the menu of a story that allows voting), or the room's badge
/// and the vote in progress.
class AudienceCorner extends ConsumerWidget {
  const AudienceCorner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final audience = ref.watch(audienceProvider);
    final notifier = ref.read(audienceProvider.notifier);
    final playthrough = ref.read(playthroughProvider.notifier);
    final phase = ref.watch(playthroughProvider.select((p) => p.phase));
    if (!audience.isOn) {
      if (phase != Phase.menu ||
          playthrough.story?.project.voting == null ||
          !ref.watch(audienceAvailableProvider)) {
        return const SizedBox.shrink();
      }
      return _Pill(
        onTap: () => notifier.open(
          plainTextOf(playthrough.story?.project.info.title ?? ''),
        ),
        children: const [
          Icon(Icons.groups_outlined, color: Colors.white, size: 20),
          SizedBox(width: 8),
          Text('Play with an audience', style: TextStyle(color: Colors.white)),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        _Pill(
          onTap: () => notifier.showRoom(true),
          tooltip: 'Show the code',
          children: [
            _StatusDot(status: audience.status),
            const SizedBox(width: 8),
            Text(
              audience.room ?? '····',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(width: 12),
            const Icon(Icons.groups_outlined, color: Colors.white70, size: 18),
            const SizedBox(width: 4),
            Text(
              '${audience.count}',
              style: const TextStyle(color: Colors.white),
            ),
          ],
        ),
        const VoteStatus(),
      ],
    );
  }
}

/// During a vote: how many have voted, and what the person at the
/// computer can do (end the vote, settle a tie).
class VoteStatus extends ConsumerWidget {
  const VoteStatus({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(playthroughProvider);
    final audience = ref.watch(audienceProvider);
    final playthrough = ref.read(playthroughProvider.notifier);
    if (!p.voting || !p.choicesShown || p.picked != null) {
      return const SizedBox.shrink();
    }
    final decision = playthrough.story?.project.voting?.decision;
    final voted = audience.voteId == p.voteId ? audience.voted : 0;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: _Pill(
        children: [
          if (p.tie != null)
            const Text(
              'A tie: pick one of the answers still lit',
              style: TextStyle(color: Colors.white),
            )
          else ...[
            Text(
              '$voted of ${audience.count} voted',
              style: const TextStyle(color: Colors.white),
            ),
            if (decision == FmvVoteDecision.hostEndsVoting) ...[
              const SizedBox(width: 12),
              FilledButton(
                onPressed: playthrough.endVoting,
                style: FilledButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                ),
                child: const Text('End the vote (Enter)'),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

/// Green when connected, amber while (re)connecting, red when it failed.
class _StatusDot extends StatelessWidget {
  const _StatusDot({required this.status});

  final AudienceStatus status;

  @override
  Widget build(BuildContext context) => Container(
    width: 10,
    height: 10,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: switch (status) {
        AudienceStatus.open => const Color(0xFF4CD28A),
        AudienceStatus.failed => const Color(0xFFFF4E6A),
        _ => const Color(0xFFFFC14E),
      },
    ),
  );
}

class _Pill extends StatelessWidget {
  const _Pill({required this.children, this.onTap, this.tooltip});

  final List<Widget> children;
  final VoidCallback? onTap;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    Widget pill = Material(
      color: const Color(0xB3101014),
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(mainAxisSize: MainAxisSize.min, children: children),
        ),
      ),
    );
    if (tooltip case final message?) {
      pill = Tooltip(message: message, child: pill);
    }
    return pill;
  }
}
