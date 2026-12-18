import 'package:forui/forui.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/core/widgets/common/state_views.dart';
import 'package:luminous/features/review/domain/entities/dashboard.dart';
import 'package:luminous/features/review/presentation/utils/icons.dart';
import 'package:luminous/features/review/presentation/widgets/shared/components.dart';
import 'package:luminous/features/review/presentation/widgets/shared/insight_details.dart';
import 'package:luminous/features/review/presentation/widgets/shared/section_models.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class ReviewPatternsSection extends StatelessWidget {
  const ReviewPatternsSection({
    super.key,
    required this.patterns,
    required this.l10n,
  });

  final List<ReviewPatternCard> patterns;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.reviewPatternSectionTitle,
          style: context.theme.typography.body.md.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: Spacing.md),
        LayoutBuilder(
          builder: (context, constraints) {
            // Cards now host expandable evidence and feedback controls, so
            // two cramped columns on a phone would force wrapping everywhere.
            // Use one column on compact widths and two from expanded width up.
            final columns = constraints.maxWidth >= Breakpoints.expanded
                ? 2
                : 1;
            final width =
                (constraints.maxWidth - Spacing.md * (columns - 1)) / columns;
            return Wrap(
              spacing: Spacing.md,
              runSpacing: Spacing.md,
              children: [
                for (final pattern in patterns)
                  SizedBox(
                    width: width,
                    child: _PatternCard(pattern: pattern, l10n: l10n),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _PatternCard extends StatelessWidget {
  const _PatternCard({required this.pattern, required this.l10n});

  final ReviewPatternCard pattern;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final typography = context.theme.typography;
    return FCard(
      child: Padding(
        padding: const EdgeInsets.all(Spacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Icon(
                  reviewIcon(pattern.iconName),
                  color: pattern.color.solid(context),
                  size: ResponsiveSizing.scaleByWidth(
                    context,
                    fraction: 0.048,
                    minValue: 16,
                    maxValue: 22,
                  ),
                ),
                const SizedBox(width: Spacing.sm),
                Expanded(
                  child: Text(
                    pattern.title,
                    style: typography.body.md.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: Spacing.lg),
            SkeletonText(
              text: reviewStatusLabel(l10n, pattern.status),
              style: typography.body.sm.copyWith(fontWeight: FontWeight.w700),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              widthFactor: 0.74,
            ),
            const SizedBox(height: Spacing.xs),
            SkeletonText(
              text: pattern.body,
              style: typography.body.xs.copyWith(
                color: SemanticColor.neutral.solid(context),
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              widthFactor: 0.88,
            ),
            const SizedBox(height: Spacing.md),
            SkeletonSlot(
              skeleton: InlineSkeletonBlock(
                height: 22,
                radius: context.theme.style.borderRadius.xs.topLeft.x,
              ),
              child: ReviewMetricTrack(
                values: pattern.sparkline,
                color: pattern.color,
                height: ResponsiveSizing.scaleByHeight(
                  context,
                  fraction: 0.034,
                  minValue: 22,
                  maxValue: 30,
                ),
              ),
            ),
            ReviewEvidenceDisclosure(
              evidence: pattern.evidence,
              insightId: pattern.id,
            ),
            ReviewInsightFeedbackBar(
              targetType: ReviewInsightTargetType.pattern,
              targetId: pattern.id,
              fallbackFeedback: pattern.feedback,
            ),
          ],
        ),
      ),
    );
  }
}
