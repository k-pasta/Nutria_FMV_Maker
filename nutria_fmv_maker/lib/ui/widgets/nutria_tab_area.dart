// One area of the window (a node, a side panel) that Tab stays inside.
import 'package:flutter/widgets.dart';

/// [child] as an area of its own for the keyboard: Tab and Shift+Tab go
/// round its fields and never jump to another area (from a node to the
/// side panel and back). A [FocusScope], because Flutter moves focus
/// within the nearest scope.
///
/// When a field in it is left, focus rests on the area itself; the app
/// shell takes it back from there (see `AppShell`), so the shortcuts work.
class NutriaTabArea extends StatelessWidget {
  const NutriaTabArea({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => FocusScope(child: child);
}
