import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/core/feedback/toast.dart';
import 'package:luminous/core/logger/log_level.dart';
import 'package:luminous/features/review/domain/entities/dashboard.dart';
import 'package:luminous/features/review/presentation/providers/insight_feedback.dart';
import 'package:luminous/features/review/presentation/utils/icons.dart';
import 'package:luminous/features/review/presentation/utils/review_formatters.dart';
import 'package:luminous/features/review/presentation/widgets/shared/section_models.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Expandable auditable evidence behind a finding or pattern.
///
/// Collapsed by default so the card stays scannable; expanding lists each
/// reference as dimension + localized date + whether it came from a daily
/// record or a medication plan.
class ReviewEvidenceDisclosure extends StatefulWidget {
  const ReviewEvidenceDisclosure({
    super.key,
    required this.evidence,
    required this.insightId,
  });

  final List<ReviewEvidenceRef> evidence;
  final String insightId;

  @override
  State<ReviewEvidenceDisclosure> createState() =>
      _ReviewEvidenceDisclosureState();
}

class _ReviewEvidenceDisclosureState extends State<ReviewEvidenceDisclosure> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    if (widget.evidence.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    final muted = SemanticColor.neutral.solid(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: Spacing.sm),
        FButton(
          key: Key('review-evidence-toggle-${widget.insightId}'),
          variant: FButtonVariant.ghost,
          size: FButtonSizeVariant.xs,
          mainAxisSize: MainAxisSize.min,
          onPress: () => setState(() => _expanded = !_expanded),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _expanded
                    ? l10n.reviewEvidenceToggleHide
                    : l10n.reviewEvidenceToggleShow(widget.evidence.length),
              ),
              const SizedBox(width: Spacing.xs),
              Icon(
                reviewIcon(_expanded ? 'chevron-up' : 'chevron-down'),
                size: IconSizeTokens.xs,
                color: muted,
              ),
            ],
          ),
        ),
        if (_expanded) ...[
          const SizedBox(height: Spacing.xs),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(Spacing.md),
            decoration: BoxDecoration(
              color: SemanticColor.neutral.subtle(context),
              borderRadius: context.theme.style.borderRadius.sm,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (
                  var index = 0;
                  index < widget.evidence.length;
                  index++
                ) ...[
                  if (index > 0) const SizedBox(height: Spacing.sm),
                  _EvidenceRow(reference: widget.evidence[index]),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _EvidenceRow extends StatelessWidget {
  const _EvidenceRow({required this.reference});

  final ReviewEvidenceRef reference;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final typography = context.theme.typography;
    final muted = SemanticColor.neutral.solid(context);
    final dateLabel = reviewWindowDateLabel(context, reference.date);
    final sourceLabel = reference.recordId != null
        ? l10n.reviewEvidenceFromRecord
        : l10n.reviewEvidenceFromPlan;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: Icon(
            reviewIcon(_evidenceIconName(reference.kind)),
            size: IconSizeTokens.xs,
            color: muted,
          ),
        ),
        const SizedBox(width: Spacing.sm),
        Expanded(
          child: Text(
            '${reviewMetricTitle(l10n, reference.kind)} · $dateLabel · '
            '$sourceLabel',
            style: typography.body.xs.copyWith(color: muted),
          ),
        ),
      ],
    );
  }
}

String _evidenceIconName(ReviewDataKind kind) {
  return switch (kind) {
    ReviewDataKind.medication => 'tablets',
    ReviewDataKind.water => 'droplets',
    ReviewDataKind.sleep => 'moon-star',
    ReviewDataKind.mood => 'smile',
    ReviewDataKind.symptom => 'thermometer',
    ReviewDataKind.meal => 'utensils',
    ReviewDataKind.activity => 'activity',
    ReviewDataKind.general => 'heart-pulse',
  };
}

/// Two-option feedback control for a finding or pattern.
///
/// The selected option is exposed through [Semantics.selected] and swaps its
/// icon for a check mark, so selection is not conveyed by color alone.
class ReviewInsightFeedbackBar extends ConsumerWidget {
  const ReviewInsightFeedbackBar({
    super.key,
    required this.targetType,
    required this.targetId,
    this.fallbackFeedback,
  });

  final ReviewInsightTargetType targetType;
  final String targetId;
  final ReviewInsightFeedback? fallbackFeedback;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (targetId.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    final state = ref.watch(reviewInsightFeedbackProvider);
    final entry = state.entryFor(targetType, targetId);
    final current = state.resolve(targetType, targetId, fallbackFeedback);
    final busy = entry?.inFlight ?? false;
    final keyPrefix = '${targetType.name}-$targetId';

    return Padding(
      padding: const EdgeInsets.only(top: Spacing.sm),
      child: Wrap(
        spacing: Spacing.xs,
        runSpacing: Spacing.xs,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          _FeedbackButton(
            key: Key('review-feedback-$keyPrefix-useful'),
            label: l10n.reviewInsightFeedbackUseful,
            icon: 'thumbs-up',
            selected: current == ReviewInsightFeedback.useful,
            busy: busy,
            onPressed: () =>
                _submit(context, ref, ReviewInsightFeedback.useful),
          ),
          _FeedbackButton(
            key: Key('review-feedback-$keyPrefix-notApplicable'),
            label: l10n.reviewInsightFeedbackNotApplicable,
            icon: 'thumbs-down',
            selected: current == ReviewInsightFeedback.notApplicable,
            busy: busy,
            onPressed: () =>
                _submit(context, ref, ReviewInsightFeedback.notApplicable),
          ),
          if (busy)
            const SizedBox(
              width: 14,
              height: 14,
              child: FCircularProgress.loader(),
            ),
        ],
      ),
    );
  }

  Future<void> _submit(
    BuildContext context,
    WidgetRef ref,
    ReviewInsightFeedback feedback,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    try {
      await ref
          .read(reviewInsightFeedbackProvider.notifier)
          .submit(
            targetType: targetType,
            targetId: targetId,
            feedback: feedback,
          );
      if (context.mounted) {
        unawaited(Toast.show(context, l10n.reviewInsightFeedbackSaved));
      }
    } catch (e, st) {
      appTalker.error('Review insight feedback failed: $e', e, st);
      if (context.mounted) {
        unawaited(Toast.show(context, l10n.reviewInsightFeedbackFailed));
      }
    }
  }
}

class _FeedbackButton extends StatelessWidget {
  const _FeedbackButton({
    super.key,
    required this.label,
    required this.icon,
    required this.selected,
    required this.busy,
    required this.onPressed,
  });

  final String label;
  final String icon;
  final bool selected;
  final bool busy;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      child: FButton(
        variant: selected ? FButtonVariant.primary : FButtonVariant.outline,
        size: FButtonSizeVariant.xs,
        mainAxisSize: MainAxisSize.min,
        onPress: busy || selected ? null : onPressed,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              selected ? SemanticIcons.statusDone : reviewIcon(icon),
              size: IconSizeTokens.xs,
            ),
            const SizedBox(width: Spacing.xs),
            Text(label),
          ],
        ),
      ),
    );
  }
}
