/// Plays a Nutria FMV story: [PlayerHome] (inside [PlayerKeys]) shows it,
/// [playthroughProvider] runs it. The app gives [storyFilesProvider] (where
/// stories, saves and settings are) and [playerWindowProvider] (full screen
/// and quitting).
library;

export 'src/app/audience.dart' show Audience, AudienceStatus, audienceProvider;
export 'src/app/playthrough.dart' show PlaythroughNotifier, playthroughProvider;
export 'src/app/playthrough_state.dart';
export 'src/app/settings.dart';
export 'src/app/window.dart';
export 'src/services/audio_engine.dart'
    show AudioEngine, MusicChannel, audioEngineProvider;
export 'src/services/story_files.dart';
export 'src/services/story_media.dart' show StoryMedia;
export 'src/services/video_engine.dart'
    show VideoEngine, VideoListener, videoEngineProvider;
export 'src/services/voting_connection.dart';
export 'src/ui/player_home.dart';
export 'src/ui/player_keys.dart';
