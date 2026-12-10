// The list of what can complete the word being typed in an expression.
import 'package:material_ui/material_ui.dart';
import 'package:nutria_fmv_maker/ui/text/expression_text.dart';
import 'package:nutria_fmv_maker/ui/theme/app_theme.dart';
import 'package:nutria_fmv_maker/ui/widgets/nutria_text.dart';

/// How many completions the list shows at most.
const kCompletionListLength = 8;

/// [items], one per row, colored by kind (as in the expression), each with
/// its detail; [picked] is highlighted, and a click picks a row.
class CompletionList extends StatelessWidget {
  const CompletionList({
    super.key,
    required this.items,
    required this.picked,
    required this.onPicked,
  });

  final List<Completion> items;
  final int picked;
  final ValueChanged<int> onPicked;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: theme.cPanel,
        borderRadius: BorderRadius.circular(theme.dButtonBorderRadius),
        boxShadow: theme.cardShadow(lifted: true),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, item) in items.indexed)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onPicked(i),
              child: Container(
                height: theme.dButtonHeight,
                color: i == picked ? theme.cListSelected : null,
                padding: EdgeInsets.symmetric(
                  horizontal: theme.dTextfieldPadding,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: NutriaText(
                        text: item.label,
                        spans: [
                          TextSpan(
                            text: item.label,
                            style: TextStyle(
                              color: switch (item.kind) {
                                CompletionKind.variable => theme.cCodeVariable,
                                CompletionKind.function => theme.cCodeFunction,
                                CompletionKind.word => theme.cCodeOperator,
                                CompletionKind.node => theme.cCodeText,
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (item.detail case final detail?)
                      NutriaText(text: detail, state: NutriaTextState.inactive),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
