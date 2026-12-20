import 'package:forui/forui.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/features/review/domain/services/dose_adherence.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Optional `dose.adherence` component: rolling 7-day and current-month dose
/// adherence, derived from recorded dose outcomes.
///
/// The card is read-only and never color-codes the rate; percentages and
/// counts stay legible at large text sizes and wrap instead of clipping.
class DoseAdherenceSection extends StatelessWidget {
  const DoseAdherenceSection({super.key, required this.summary});

  final DoseAdherenceSummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final typography = context.theme.typography;

    return FCard(
      key: const Key('review-dose-adherence-card'),
      child: Padding(
        padding: const EdgeInsets.all(Spacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  SemanticIcons.reportAdherence,
                  size: IconSizeTokens.sm,
                  color: SemanticColor.primary.solid(context),
                ),
                const SizedBox(width: Spacing.sm),
                Expanded(
                  child: Text(
                    l10n.reviewAdherenceTitle,
                    style: typography.body.md.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: Spacing.xs),
            Text(
              l10n.reviewAdherenceHint,
              style: typography.body.xs.copyWith(
                color: SemanticColor.neutral.solid(context),
              ),
            ),
            const SizedBox(height: Spacing.md),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _AdherenceMetric(
                    key: const Key('review-dose-adherence-week'),
                    label: l10n.reviewAdherenceWeek,
                    window: summary.week,
                  ),
                ),
                const SizedBox(width: Spacing.lg),
                Expanded(
                  child: _AdherenceMetric(
                    key: const Key('review-dose-adherence-month'),
                    label: l10n.reviewAdherenceMonth,
                    window: summary.month,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AdherenceMetric extends StatelessWidget {
  const _AdherenceMetric({
    super.key,
    required this.label,
    required this.window,
  });

  final String label;
  final DoseAdherenceWindow window;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final typography = context.theme.typography;
    final rate = window.rate;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: typography.body.xs.copyWith(
            color: SemanticColor.neutral.solid(context),
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: Spacing.xs),
        Text(
          rate == null ? '--' : '${(rate * 100).round()}%',
          style: typography.body.lg.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: Spacing.xs),
        Text(
          l10n.reviewAdherenceCounts(
            window.taken,
            window.skipped,
            window.missed,
          ),
          style: typography.body.xs.copyWith(
            color: SemanticColor.neutral.solid(context),
            height: 1.4,
          ),
        ),
      ],
    );
  }
}
