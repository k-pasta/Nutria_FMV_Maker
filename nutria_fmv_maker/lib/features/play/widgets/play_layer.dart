// Play mode on screen: the story, played by the Player's own package, over
// the editor (below the menu bar, or the whole screen), with the playing
// node and the variables in a corner.
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutria_fmv_maker/app/app_commands.dart';
import 'package:nutria_fmv_maker/app/app_shortcuts.dart';
import 'package:nutria_fmv_maker/features/play/providers/play_provider.dart';
import 'package:nutria_fmv_maker/features/project/providers/document_selectors.dart';
import 'package:nutria_fmv_maker/features/project_info/story_problems.dart';
import 'package:nutria_fmv_maker/l10n/generated/app_localizations.dart';
import 'package:nutria_fmv_maker/ui/theme/app_theme.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_button.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_text.dart';
import 'package:nutria_fmv_playback/nutria_fmv_playback.dart';

/// The story playing, when Play mode is on; nothing otherwise. Goes in a
/// [Stack] over the whole window.
class PlayLayer extends ConsumerWidget {
  const PlayLayer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(playModeProvider);
    if (session == null) return const SizedBox.shrink();
    final theme = context.appTheme;
    final commands = AppCommands(context, ref);
    // The editor's names for the nodes, read now: they don't change while
    // the story plays.
    final document = ref.read(projectDocumentProvider);
    final t = AppLocalizations.of(context);
    String? labelOf(String? playing) => switch (session.nodeIds[playing]) {
      final id? when document.nodes[id] != null => nodeLabel(
        document,
        document.nodes[id]!,
        t,
      ),
      _ => null,
    };
    return Positioned.fill(
      // The menu bar stays above, for the window's buttons and the menus.
      top: session.fullScreen ? 0 : theme.dMenuBarHeight,
      child: _KeyGuard(
        child: UncontrolledProviderScope(
          // A new session (playing again) starts afresh.
          key: ObjectKey(session.container),
          container: session.container,
          child: PlayerKeys(
            onBack: commands.stopPlaying,
            child: _Focused(
              child: Stack(
                children: [
                  const Positioned.fill(child: PlayerHome()),
                  Positioned(
                    top: theme.dSectionPadding,
                    left: theme.dSectionPadding,
                    child: _PlayCorner(
                      session: session,
                      labelOf: labelOf,
                      commands: commands,
                      onToggleInfo: ref
                          .read(playModeProvider.notifier)
                          .toggleInfo,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Takes the keyboard focus from the editor when the story starts, and
/// again on a click (after a menu took it), so the story's keys work.
class _Focused extends StatefulWidget {
  const _Focused({required this.child});

  final Widget child;

  @override
  State<_Focused> createState() => _FocusedState();
}

class _FocusedState extends State<_Focused> {
  final _focus = FocusNode(debugLabel: 'Play mode');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focus.requestFocus();
    });
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: (_) => _focus.requestFocus(),
    child: Focus(focusNode: _focus, child: widget.child),
  );
}

/// Keeps the editor's keys from acting unseen while the story plays: only
/// the keys of [playShortcuts] go on to the app.
class _KeyGuard extends StatelessWidget {
  const _KeyGuard({required this.child});

  final Widget child;

  static final _passed = [
    kShortcutPlayFromStart,
    kShortcutPlayFromSelected,
    kShortcutExit,
  ];

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    onKeyEvent: (node, event) =>
        _passed.any((key) => key.accepts(event, HardwareKeyboard.instance))
        ? KeyEventResult.ignored
        : KeyEventResult.handled,
    child: child,
  );
}

/// The corner: stop, play again, full screen, and (unless hidden) the
/// node playing and the variables' values.
class _PlayCorner extends ConsumerWidget {
  const _PlayCorner({
    required this.session,
    required this.labelOf,
    required this.commands,
    required this.onToggleInfo,
  });

  final PlaySession session;
  final String? Function(String? exportedId) labelOf;
  final AppCommands commands;
  final VoidCallback onToggleInfo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.appTheme;
    final t = AppLocalizations.of(context);
    final nodeId = ref.watch(playthroughProvider.select((p) => p.nodeId));
    final phase = ref.watch(playthroughProvider.select((p) => p.phase));
    final gap = SizedBox(width: theme.dPanelRowDistance);
    final buttons = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        NutriaButton.icon(
          icon: Icons.stop,
          tooltip: t.playStop,
          onTap: commands.stopPlaying,
        ),
        gap,
        NutriaButton.icon(
          icon: Icons.replay,
          tooltip: t.playRestart,
          onTap: () => session.from == null
              ? commands.playFromStart()
              : commands.playFrom(session.from!),
        ),
        gap,
        NutriaButton.icon(
          icon: session.fullScreen ? Icons.fullscreen_exit : Icons.fullscreen,
          tooltip: t.playFullScreen,
          onTap: ref.read(fullScreenProvider.notifier).toggle,
        ),
        gap,
        NutriaButton.icon(
          icon: session.infoShown ? Icons.visibility_off : Icons.visibility,
          tooltip: session.infoShown ? t.playHideInfo : t.playShowInfo,
          onTap: onToggleInfo,
        ),
      ],
    );
    if (!session.infoShown) return buttons;
    // The values change at the start of a video (logic nodes run between
    // videos), which is when the node changes too.
    final values = ref.read(playthroughProvider.notifier).variableValues;
    return Container(
      constraints: const BoxConstraints(maxWidth: 320),
      padding: EdgeInsets.all(theme.dPanelPadding),
      decoration: BoxDecoration(
        color: theme.cPanel.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(theme.dPanelBorderRadius),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          buttons,
          SizedBox(height: theme.dPanelRowDistance),
          NutriaText(
            text: phase == Phase.playing
                ? labelOf(nodeId) ?? ''
                : t.playMainMenu,
            textStyle: NutriaTextStyle.bold,
            maxLines: 2,
          ),
          if (values.isEmpty)
            NutriaText(text: t.playNoVariables, state: NutriaTextState.inactive)
          else
            for (final MapEntry(:key, :value) in values.entries)
              NutriaText(text: '$key = $value'),
        ],
      ),
    );
  }
}
