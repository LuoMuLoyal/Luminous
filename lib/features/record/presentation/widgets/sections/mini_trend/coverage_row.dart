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
/// coverage text, never colour alone.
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
    final fontSize = context.theme.typography.body.xs.fontSize;
    return SizedBox(
      height: 40,
      child: HorizontalScrollFade(
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.only(right: Spacing.md),
          itemCount: aggregates.length,
          separatorBuilder: (_, _) => const SizedBox(width: Spacing.sm),
          itemBuilder: (context, index) {
            final aggregate = aggregates[index];
            final selected = aggregate.kind == selectedKind;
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
            return HitTarget(
              child: FButton(
                key: Key('mini-trend-kind-${aggregate.kind.name}'),
                variant: selected
                    ? FButtonVariant.primary
                    : FButtonVariant.outline,
                size: FButtonSizeVariant.xs,
                mainAxisSize: MainAxisSize.min,
                onPress: () => onSelected(aggregate.kind),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      recordTrendKindIcon(aggregate.kind),
                      size: fontSize,
                      color: foreground,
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
            );
          },
        ),
      ),
    );
  }
}
