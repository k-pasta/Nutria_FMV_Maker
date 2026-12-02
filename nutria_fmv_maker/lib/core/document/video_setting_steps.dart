// Which playback settings each kind of node has, and how far the selection
// time steps.
import 'package:nutria_fmv_maker/core/document/video_settings.dart';

/// Selection time changes by this much per click.
const kSelectionTimeStepMs = 1000;

/// Which settings a node of each kind can override (all of them for
/// branched nodes). Simple video nodes have no choices, so only the picture
/// and the music apply.
const kBranchedNodeSettings = VideoSettingType.values;
const kSimpleNodeSettings = [VideoSettingType.videoFit, VideoSettingType.music];
