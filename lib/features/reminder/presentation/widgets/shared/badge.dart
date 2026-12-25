import 'package:forui/forui.dart';
import 'package:luminous/core/design/design.dart';
import 'package:material_ui/material_ui.dart';

/// Colored text + same-color light-background status badge.
class TintedStatusBadge extends StatelessWidget {
  const TintedStatusBadge({
    super.key,
    required this.color,
    required this.label,
  });

  final SemanticColor color;
  final String label;

  @override
  Widget build(BuildContext context) {
    final resolvedColor = color.solid(context);

    return DecoratedBox(
      decoration: ShapeDecoration(
        color: color.muted(context),
        shape: RoundedSuperellipseBorder(
          borderRadius: context.theme.style.borderRadius.xs,
          side: BorderSide(color: color.border(context)),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Spacing.sm,
          vertical: Spacing.xs,
        ),
        child: Text(
          label,
          style: context.theme.typography.body.xs.copyWith(
            color: resolvedColor,
            fontWeight: FontWeight.w700,
            letterSpacing: 0,
          ),
        ),
      ),
    );
  }
}
