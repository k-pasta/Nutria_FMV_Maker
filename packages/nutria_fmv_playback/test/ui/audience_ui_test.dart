// The audience's corner, room screen and vote status in the Player.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutria_fmv_playback/src/app/audience.dart';
import 'package:nutria_fmv_playback/src/app/playthrough.dart';
import 'package:nutria_fmv_playback/src/services/audio_engine.dart';
import 'package:nutria_fmv_playback/src/services/story_files.dart';
import 'package:nutria_fmv_playback/src/services/video_engine.dart';
import 'package:nutria_fmv_playback/src/services/voting_connection.dart';
import 'package:nutria_fmv_playback/src/ui/audience/qr_view.dart';
import 'package:nutria_fmv_playback/src/ui/player_home.dart';
import 'package:nutria_fmv_protocol/nutria_fmv_protocol.dart';

import '../fakes.dart';

FmvProject _story({FmvVoting? voting}) => FmvProject(
  info: const FmvProjectInfo(title: 'Night'),
  voting: voting,
  nodes: const {
    '001': FmvNode(
      video: 'a.mp4',
      choices: [
        FmvChoice(text: 'Left'),
        FmvChoice(text: 'Right'),
      ],
    ),
  },
);

void main() {
  late FakeServer server;
  late ProviderContainer c;

  Future<void> pump(WidgetTester tester, FmvProject story) async {
    tester.view.physicalSize = const Size(1600, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    server = FakeServer();
    final files = FakeFiles()..files['story.fmv'] = story.encode();
    c = ProviderContainer.test(
      overrides: [
        videoEngineProvider.overrideWithValue(FakeVideo()),
        audioEngineProvider.overrideWithValue(FakeAudio()),
        storyFilesProvider.overrideWithValue(files),
        votingConnectorProvider.overrideWithValue(server.connect),
        votingServerProvider.overrideWithValue(
          Uri.parse('https://vote.example.org'),
        ),
      ],
    );
    await tester.runAsync(
      () => c.read(playthroughProvider.notifier).loadStory('story.fmv'),
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: const MaterialApp(home: PlayerHome()),
      ),
    );
    await tester.pump();
  }

  testWidgets('a story without voting has no audience button', (tester) async {
    await pump(tester, _story());
    expect(find.text('Play with an audience'), findsNothing);
  });

  testWidgets('the room screen shows how to join, and who has', (tester) async {
    await pump(tester, _story(voting: const FmvVoting()));
    await tester.tap(find.text('Play with an audience'));
    await tester.pump();
    expect(find.textContaining('Starting the voting server'), findsOneWidget);

    server
      ..reply(const RoomOpened(room: 'KXAP', key: 'k'))
      ..reply(const AudienceCount(3));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('KXAP'), findsOneWidget);
    expect(find.text('vote.example.org'), findsOneWidget);
    expect(find.text('3 phones joined'), findsOneWidget);
    expect(
      tester.widget<QrView>(find.byType(QrView)).data,
      'https://vote.example.org/KXAP',
    );
    expect(find.textContaining('once everyone has voted'), findsOneWidget);

    // Back to the menu: the badge has the code and the count.
    await tester.tap(find.text('Back to the menu'));
    await tester.pump();
    expect(c.read(audienceProvider).roomShown, isFalse);
    expect(find.text('KXAP'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
  });
}
