import 'package:flutter/widgets.dart';

/// HIG minimum interactive target for imported-resource editors and actions.
///
/// The app's compact Forui baseline draws buttons/chips at 26–36dp; wrapping
/// them in this constraint makes the tappable render box at least 44×44dp
/// without changing the design tokens of surrounding pages.
class ImportedTouchTarget extends StatelessWidget {
  const ImportedTouchTarget({
    super.key,
    required this.child,
    this.minWidth = 44,
    this.minHeight = 44,
  });

  final Widget child;
  final double minWidth;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(minWidth: minWidth, minHeight: minHeight),
      child: child,
    );
  }
}
