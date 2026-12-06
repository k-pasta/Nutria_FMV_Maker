// The Project section's audience voting: whether phones can vote on the
// story's answers, and (once allowed) how their votes decide.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutria_fmv_maker/core/document/voting.dart';
import 'package:nutria_fmv_maker/features/project/providers/document_selectors.dart';
import 'package:nutria_fmv_maker/features/project/providers/graph_editor.dart';
import 'package:nutria_fmv_maker/features/project_settings/widgets/setting_rows.dart';
import 'package:nutria_fmv_maker/l10n/generated/app_localizations.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_text.dart';

/// The voting switch, and the options it opens.
class VotingRows extends ConsumerWidget {
  const VotingRows({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final voting = ref.watch(projectDocumentProvider.select((d) => d.voting));
    final editor = ref.read(graphEditorProvider);
    final set = editor.setVoting;
    final decisionNote = switch (voting.decision) {
      VoteDecision.everyoneVoted => t.votingDecisionNoteEveryone,
      VoteDecision.host => t.votingDecisionNoteHost,
      VoteDecision.hostEndsVoting => t.votingDecisionNoteHostEnds,
    };
    return SpacedRows(
      rows: [
        SwitchRow(
          label: t.votingAllow,
          value: voting.enabled,
          onChanged: (v) => set(voting.copyWith(enabled: v)),
        ),
        _Note(text: t.votingNote),
        if (voting.enabled) ...[
          SwitchRow(
            label: t.votingWait,
            value: voting.waitForVotes,
            onChanged: (v) => set(voting.copyWith(waitForVotes: v)),
          ),
          _Note(text: t.votingWaitNote),
          ChoiceRow<VoteDecision>(
            label: t.votingDecision,
            values: VoteDecision.values,
            current: voting.decision,
            name: (v) => switch (v) {
              VoteDecision.everyoneVoted => t.votingDecisionEveryone,
              VoteDecision.host => t.votingDecisionHost,
              VoteDecision.hostEndsVoting => t.votingDecisionHostEnds,
            },
            onPicked: (v) => set(voting.copyWith(decision: v)),
          ),
          _Note(text: decisionNote),
          // When the host picks there's no tie to settle.
          if (voting.decision != VoteDecision.host) ...[
            ChoiceRow<VoteTies>(
              label: t.votingTies,
              values: VoteTies.values,
              current: voting.ties,
              name: (v) => switch (v) {
                VoteTies.automatic => t.votingTiesAutomatic,
                VoteTies.host => t.votingTiesHost,
              },
              onPicked: (v) => set(voting.copyWith(ties: v)),
            ),
            _Note(text: t.votingTiesNote),
          ],
        ],
      ],
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => NutriaText(
    text: text,
    state: NutriaTextState.inactive,
    maxLines: 6,
    sizeMultiplier: 0.85,
  );
}
