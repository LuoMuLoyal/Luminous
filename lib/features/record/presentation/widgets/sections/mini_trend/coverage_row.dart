import 'package:forui/forui.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/core/widgets/common/hit_target.dart';
import 'package:luminous/core/widgets/common/scroll_fade.dart';
import 'package:luminous/features/record/domain/entities/record.dart';
import 'package:luminous/features/record/domain/entities/trend_aggregate.dart';
import 'package:luminous/features/record/presentation/widgets/sections/mini_trend/labels.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Horizontal category picker with each category's coverage count.
///
/// Categories below the 2-day threshold stay selectable so the card can explain
/// why they have no chart yet; their muted tone is reinforced by the explicit
/// coverage text, never colour alone. Uses a plain horizontal scroll view so
/// the row always starts at the first category and fades into the card surface.
class MiniTrendCoverageRow extends StatelessWidget {
  const MiniTrendCoverageRow({
    super.key,
    required this.aggregates,
    required this.selectedKind,
    required this.onSelected,
    required this.l10n,
  });

  final List<RecordTrendAggregate> aggregates;
  final DailyRecordKind selectedKind;
  final ValueChanged<DailyRecordKind> onSelected;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.colors;
    return SizedBox(
      height: 44,
      child: HorizontalScrollFade(
        backgroundColor: colors.card,
        child: SingleChildScrollView(
          // Unique storage key: the record page already persists its outer
          // scrollable under `record-dashboard-scrollable`, and an unkeyed
          // horizontal strip under that ancestor would restore another
          // scrollable's offset when the card expands.
          key: const PageStorageKey<String>('mini-trend-coverage-row'),
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (var index = 0; index < aggregates.length; index++) ...[
                if (index > 0) const SizedBox(width: Spacing.sm),
                _CoverageChip(
                  aggregate: aggregates[index],
                  selected: aggregates[index].kind == selectedKind,
                  l10n: l10n,
                  onTap: () => onSelected(aggregates[index].kind),
                ),
              ],
              const SizedBox(width: Spacing.xs),
            ],
          ),
        ),
      ),
    );
  }
}

class _CoverageChip extends StatelessWidget {
  const _CoverageChip({
    required this.aggregate,
    required this.selected,
    required this.l10n,
    required this.onTap,
  });

  final RecordTrendAggregate aggregate;
  final bool selected;
  final AppLocalizations l10n;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.colors;
    final fontSize = context.theme.typography.body.xs.fontSize;
    final hasEnoughData = aggregate.hasEnoughData;
    final coverage = aggregate.recordedDays == 0
        ? l10n.recordMiniTrendNoData
        : l10n.recordMiniTrendCoverage(
            aggregate.recordedDays,
            aggregate.totalDays,
          );
    final foreground = selected
        ? colors.primaryForeground
        : hasEnoughData
        ? colors.foreground
        : SemanticColor.neutral.solid(context);
    return Semantics(
      selected: selected,
      button: true,
      child: HitTarget(
        child: FButton(
          key: Key('mini-trend-kind-${aggregate.kind.name}'),
          variant: selected ? FButtonVariant.primary : FButtonVariant.outline,
          size: FButtonSizeVariant.xs,
          mainAxisSize: MainAxisSize.min,
          onPress: onTap,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ExcludeSemantics(
                child: Icon(
                  recordTrendKindIcon(aggregate.kind),
                  size: fontSize,
                  color: foreground,
                ),
              ),
              const SizedBox(width: Spacing.xs),
              Text(
                recordTrendKindLabel(l10n, aggregate.kind),
                maxLines: 1,
                style: TextStyle(fontSize: fontSize, color: foreground),
              ),
              const SizedBox(width: Spacing.xs),
              Text(
                coverage,
                maxLines: 1,
                style: TextStyle(
                  fontSize: fontSize,
                  color: selected
                      ? foreground
                      : SemanticColor.neutral.solid(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
