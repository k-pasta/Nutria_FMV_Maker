// The room's screen: how phones join (a QR code, the address and the
// code), who has joined, and starting the story or closing the room.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutria_fmv_playback/src/app/audience.dart';
import 'package:nutria_fmv_playback/src/app/playthrough.dart';
import 'package:nutria_fmv_playback/src/services/voting_connection.dart';
import 'package:nutria_fmv_playback/src/ui/audience/qr_view.dart';
import 'package:nutria_fmv_protocol/nutria_fmv_protocol.dart';

/// How the story's votes are decided, in a sentence for the room screen.
String votingRules(FmvVoting voting) {
  final decided = switch (voting.decision) {
    FmvVoteDecision.everyoneVoted =>
      'The answer is decided once everyone has voted.',
    FmvVoteDecision.host => 'The votes are shown; you pick the answer here.',
    FmvVoteDecision.hostEndsVoting =>
      'You end each vote here (Enter); the most votes win.',
  };
  final ties = voting.decision == FmvVoteDecision.host
      ? ''
      : switch (voting.ties) {
          FmvVoteTies.automatic => ' Ties go to the story\'s default answer.',
          FmvVoteTies.host => ' You settle ties.',
        };
  return '$decided$ties';
}

/// The room's screen, over the menu or the paused story.
class AudienceRoom extends ConsumerWidget {
  const AudienceRoom({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final audience = ref.watch(audienceProvider);
    final notifier = ref.read(audienceProvider.notifier);
    final playthrough = ref.read(playthroughProvider.notifier);
    final phase = ref.watch(playthroughProvider.select((p) => p.phase));
    final voting = playthrough.story?.project.voting;
    final server = ref.watch(votingServerProvider);
    final room = audience.room;
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(color: Colors.white70);

    final status = switch (audience.status) {
      AudienceStatus.connecting =>
        'Starting the voting server… This can take up to a minute.',
      AudienceStatus.reconnecting =>
        'Connection lost. Reconnecting… Phones keep their votes.',
      AudienceStatus.failed =>
        'The voting server couldn\'t be reached. Check the internet '
            'connection and try again.',
      _ => null,
    };

    final join = room == null
        ? const SizedBox(
            width: 280,
            height: 280,
            child: Center(child: CircularProgressIndicator()),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: QrView(data: '${fmvRoomLink(server, room)}', size: 280),
              ),
              const SizedBox(width: 40),
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Scan the code, or go to', style: muted),
                  const SizedBox(height: 4),
                  SelectableText(
                    server.host,
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text('and enter', style: muted),
                  Text(
                    room,
                    style: theme.textTheme.displayLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 12,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _Joined(count: audience.count),
                ],
              ),
            ],
          );

    return ColoredBox(
      color: const Color(0xE6101014),
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Play with an audience',
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: Colors.white,
                ),
              ),
              if (voting != null) ...[
                const SizedBox(height: 8),
                Text(votingRules(voting), style: muted),
              ],
              const SizedBox(height: 32),
              join,
              if (status != null) ...[
                const SizedBox(height: 24),
                Text(
                  status,
                  style: muted?.copyWith(
                    color: audience.status == AudienceStatus.connecting
                        ? Colors.white70
                        : const Color(0xFFFF8095),
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: 32),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                alignment: WrapAlignment.center,
                children: [
                  if (audience.status == AudienceStatus.failed)
                    FilledButton(
                      onPressed: () => notifier.open(
                        plainTextOf(
                          playthrough.story?.project.info.title ?? '',
                        ),
                      ),
                      child: const Text('Try again'),
                    )
                  else if (phase == Phase.menu)
                    FilledButton(
                      autofocus: true,
                      onPressed: () {
                        notifier.showRoom(false);
                        playthrough.start();
                      },
                      child: const Text('Start the story'),
                    )
                  else
                    FilledButton(
                      autofocus: true,
                      onPressed: () => notifier.showRoom(false),
                      child: const Text('Back to the story'),
                    ),
                  if (phase == Phase.menu)
                    OutlinedButton(
                      onPressed: () => notifier.showRoom(false),
                      child: const Text('Back to the menu'),
                    ),
                  OutlinedButton(
                    onPressed: notifier.close,
                    child: const Text('Close the room'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// How many phones have joined: a dot each (up to a point), and the count.
class _Joined extends StatelessWidget {
  const _Joined({required this.count});

  final int count;

  static const _maxDots = 40;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(switch (count) {
        0 => 'No phones yet',
        1 => '1 phone joined',
        _ => '$count phones joined',
      }, style: const TextStyle(color: Colors.white, fontSize: 18)),
      const SizedBox(height: 8),
      SizedBox(
        width: 300,
        child: Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (var i = 0; i < count && i < _maxDots; i++)
              _Dot(key: ValueKey(i)),
            if (count > _maxDots)
              Text(
                '+${count - _maxDots}',
                style: const TextStyle(color: Colors.white70),
              ),
          ],
        ),
      ),
    ],
  );
}

/// A phone in the room: pops in when it joins.
class _Dot extends StatelessWidget {
  const _Dot({super.key});

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: const Duration(milliseconds: 250),
    curve: Curves.easeOutBack,
    builder: (context, scale, child) =>
        Transform.scale(scale: scale, child: child),
    child: Container(
      width: 14,
      height: 14,
      decoration: const BoxDecoration(
        color: Color(0xFFFF4E6A),
        shape: BoxShape.circle,
      ),
    ),
  );
}
