import 'package:forui/forui.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/features/record/presentation/widgets/imported/workout/body_anatomy_map.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Section adapter for the `body.anatomy_map` component.
///
/// The map itself is a verbatim vendored copy from My-Workouts (MIT); this
/// adapter only owns the interactive sex/side/selection state and maps the
/// highlight color to the host theme.
class BodyMapSection extends StatefulWidget {
  const BodyMapSection({super.key});

  @override
  State<BodyMapSection> createState() => _BodyMapSectionState();
}

class _BodyMapSectionState extends State<BodyMapSection> {
  BodyViewSide _side = BodyViewSide.front;
  BodyMuscleZone? _selected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final typography = context.theme.typography;
    final selected =
        _selected ?? BodyAnatomyLookup.findZone(BodySex.male, _side, null);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return FCard(
      key: const Key('body-map-card'),
      child: Padding(
        padding: const EdgeInsets.all(Spacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.recordBodyMapTitle,
                    style: typography.body.md.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Wrap(
                  spacing: Spacing.sm,
                  children: [
                    _SideButton(
                      label: l10n.recordBodyMapFront,
                      selected: _side == BodyViewSide.front,
                      onPress: () => setState(() {
                        _side = BodyViewSide.front;
                        _selected = null;
                      }),
                    ),
                    _SideButton(
                      label: l10n.recordBodyMapBack,
                      selected: _side == BodyViewSide.back,
                      onPress: () => setState(() {
                        _side = BodyViewSide.back;
                        _selected = null;
                      }),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: Spacing.md),
            Center(
              child: SizedBox(
                height: 320,
                child: BodyAnatomyMap(
                  sex: BodySex.male,
                  side: _side,
                  selectedMuscleId: selected.id,
                  highlightColor: SemanticColor.primary.solid(context),
                  isDarkSurface: isDark,
                  onMuscleSelected: (zone) => setState(() => _selected = zone),
                ),
              ),
            ),
            const SizedBox(height: Spacing.sm),
            Text(
              selected.displayName,
              style: typography.body.sm.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 2),
            Text(
              selected.subtitle,
              style: typography.body.xs.copyWith(
                color: SemanticColor.neutral.solid(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SideButton extends StatelessWidget {
  const _SideButton({
    required this.label,
    required this.selected,
    required this.onPress,
  });

  final String label;
  final bool selected;
  final VoidCallback onPress;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
      child: FButton(
        variant: selected ? FButtonVariant.primary : FButtonVariant.outline,
        onPress: onPress,
        child: Text(label),
      ),
    );
  }
}
