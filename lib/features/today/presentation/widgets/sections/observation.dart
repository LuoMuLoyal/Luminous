import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/core/feedback/toast.dart';
import 'package:luminous/core/l10n/context_l10n.dart';
import 'package:luminous/core/logger/log_level.dart';
import 'package:luminous/core/widgets/common/control/divider.dart';
import 'package:luminous/core/widgets/common/state_views.dart';
import 'package:luminous/features/today/domain/entities/dashboard.dart';
import 'package:luminous/features/today/domain/entities/suggestion.dart';
import 'package:luminous/features/today/presentation/providers/suggestion.dart';
import 'package:luminous/features/today/presentation/providers/surface.dart';
import 'package:luminous/features/today/presentation/widgets/shared/card_style.dart';
import 'package:luminous/features/today/presentation/widgets/shared/section.dart';
import 'package:luminous/features/today/presentation/widgets/shared/suggestion_icon_mapping.dart';
import 'package:luminous/features/today/presentation/widgets/shared/view_models.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class TodayObservationSection extends ConsumerWidget {
  const TodayObservationSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final dashboard = ref.watch(todaySurfaceDashboardProvider).dataOrNull;
    if (dashboard == null) return const SizedBox.shrink();
    final suggestionAsync = ref.watch(todaySuggestionProvider);
    final fallback = _fallbackObservations(context, l10n, dashboard);

    return TodaySection(
      title: l10n.todayObservationSectionTitle,
      subtitle: l10n.todayObservationSubtitle,
      child: FCard(
        key: const Key('today-observation-card'),
        style: todayCardStyle(context),
        child: suggestionAsync.when(
          data: (bundle) {
            final observations = bundle?.observations ?? const [];
            final items = [
              ...fallback,
              ...observations
                  .take(3)
                  .map((card) => _mapObservation(context, l10n, card)),
            ];

            if (items.isEmpty) {
              return Padding(
                padding: const EdgeInsets.all(Spacing.lg),
                child: Text(
                  l10n.todayObservationEmptyState,
                  style: context.theme.typography.body.sm.copyWith(
                    color: SemanticColor.neutral.solid(context),
                  ),
                ),
              );
            }

            return Column(
              children: [
                for (var i = 0; i < items.length; i++) ...[
                  _ObservationTile(item: items[i]),
                  if (i < items.length - 1) const AppDivider(),
                ],
              ],
            );
          },
          loading: () => const _ObservationLoadingState(),
          error: (_, _) => _ObservationErrorState(
            onRetry: () => ref.invalidate(todaySuggestionProvider),
          ),
        ),
      ),
    );
  }

  List<_ObservationItem> _fallbackObservations(
    BuildContext context,
    AppLocalizations l10n,
    TodayDashboard dashboard,
  ) {
    if (!hasMeaningfulVitalValue(dashboard.vitals, TodayVitalType.sleep)) {
      return [
        _ObservationItem(
          icon: SemanticIcons.recordSleep,
          title: l10n.todayObservationSleepMissingTitle,
          subtitle: l10n.todayObservationSleepMissingSubtitle,
          tag: l10n.todayObservationLowConfidenceTag,
          confidence: TodaySuggestionConfidence.low,
          onPress: () => openRoute(context, '/record/create?kind=sleep'),
        ),
      ];
    }

    return const [];
  }

  _ObservationItem _mapObservation(
    BuildContext context,
    AppLocalizations l10n,
    TodaySuggestionCard card,
  ) {
    return _ObservationItem(
      icon: SuggestionIconMapping.resolve(card.icon),
      title: card.title,
      subtitle: card.reason,
      tag: _tagForConfidence(l10n, card.confidence),
      confidence: card.confidence,
      onPress: () => openRoute(context, card.primaryAction.route),
      suggestionId: card.id,
      feedbackOptions: card.feedbackOptions,
    );
  }
}

/// A de-emphasized tile for observations. Uses muted colors and no icon
/// background to visually differentiate from actionable suggestions.
class _ObservationTile extends ConsumerStatefulWidget {
  const _ObservationTile({required this.item});

  final _ObservationItem item;

  @override
  ConsumerState<_ObservationTile> createState() => _ObservationTileState();
}

class _ObservationTileState extends ConsumerState<_ObservationTile> {
  bool _isSubmitting = false;
  bool _submitted = false;

  bool get _canSuppress {
    final feedbackOptions = widget.item.feedbackOptions;
    return widget.item.suggestionId != null &&
        feedbackOptions != null &&
        feedbackOptions.contains(TodaySuggestionFeedback.suppress);
  }

  Future<void> _suppress() async {
    final suggestionId = widget.item.suggestionId!;
    final l10n = context.l10n;
    setState(() => _isSubmitting = true);
    try {
      await ref
          .read(todaySuggestionProvider.notifier)
          .submitFeedback(
            suggestionId: suggestionId,
            feedback: TodaySuggestionFeedback.suppress,
          );
      if (mounted) setState(() => _submitted = true);
    } catch (e, st) {
      appTalker.error('Observation suppress feedback failed: $e', e, st);
      if (mounted) {
        unawaited(Toast.show(context, l10n.todaySuggestionFeedbackError));
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final typography = context.theme.typography;

    return FTappable(
      onPress: widget.item.onPress,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Spacing.lg,
          vertical: Spacing.md,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: Spacing.xs),
              child: Icon(
                widget.item.icon,
                size: IconSizeTokens.md,
                color: SemanticColor.neutral.solid(context),
              ),
            ),
            const SizedBox(width: Spacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 徽章是 IntrinsicWidth(FBadge 内部),放进 Row 会先占满固有宽度、
                  // 把标题挤成多行;Wrap 让它在放不下时换到标题下一行。
                  Wrap(
                    spacing: Spacing.sm,
                    runSpacing: Spacing.xs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        widget.item.title,
                        style: typography.body.sm.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      _ConfidenceBadge(
                        label: widget.item.tag,
                        confidence: widget.item.confidence,
                      ),
                    ],
                  ),
                  const SizedBox(height: Spacing.xs),
                  Text(
                    widget.item.subtitle,
                    style: typography.body.xs2.copyWith(
                      color: SemanticColor.neutral.solid(context),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (_canSuppress) ...[
                    const SizedBox(height: Spacing.sm),
                    _buildSuppressButton(context, l10n),
                  ],
                ],
              ),
            ),
            if (widget.item.onPress != null) ...[
              const SizedBox(width: Spacing.sm),
              Padding(
                padding: const EdgeInsets.only(top: Spacing.xs),
                child: Icon(
                  SemanticIcons.actionNext,
                  size: IconSizeTokens.sm,
                  color: SemanticColor.neutral.solid(context),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSuppressButton(BuildContext context, AppLocalizations l10n) {
    if (_submitted) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            SemanticIcons.statusDone,
            size: IconSizeTokens.sm,
            color: SemanticColor.primary.solid(context),
          ),
          const SizedBox(width: Spacing.xs),
          Text(
            l10n.todaySuggestionFeedbackSubmitted,
            style: context.theme.typography.body.xs.copyWith(
              color: SemanticColor.primary.solid(context),
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      );
    }

    return FButton(
      onPress: _isSubmitting ? null : _suppress,
      variant: FButtonVariant.ghost,
      size: FButtonSizeVariant.xs,
      mainAxisSize: MainAxisSize.min,
      child: _isSubmitting
          ? const SizedBox(
              width: Spacing.lg,
              height: Spacing.lg,
              child: FCircularProgress.loader(),
            )
          : Text(
              l10n.todaySuggestionSuppressAction,
              style: TextStyle(color: SemanticColor.neutral.solid(context)),
            ),
    );
  }
}

class _ObservationLoadingState extends StatelessWidget {
  const _ObservationLoadingState();

  @override
  Widget build(BuildContext context) {
    return const SkeletonShimmer(
      child: Padding(
        padding: EdgeInsets.all(Spacing.lg),
        child: Column(
          children: [
            _ObservationSkeletonRow(),
            SizedBox(height: Spacing.md),
            _ObservationSkeletonRow(),
          ],
        ),
      ),
    );
  }
}

class _ObservationSkeletonRow extends StatelessWidget {
  const _ObservationSkeletonRow();

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.colors;
    final borderRadius = context.theme.style.borderRadius;

    return Row(
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: colors.secondary,
            borderRadius: borderRadius.pill,
          ),
          child: const SizedBox.square(dimension: Spacing.xl2),
        ),
        const SizedBox(width: Spacing.md),
        Expanded(
          child: Column(
            children: [
              Container(
                height: 14,
                decoration: BoxDecoration(
                  color: colors.secondary,
                  borderRadius: borderRadius.xs,
                ),
              ),
              const SizedBox(height: Spacing.sm),
              Container(
                height: 12,
                decoration: BoxDecoration(
                  color: colors.secondary,
                  borderRadius: borderRadius.xs,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ObservationErrorState extends StatelessWidget {
  const _ObservationErrorState({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Padding(
      padding: const EdgeInsets.all(Spacing.lg),
      child: Row(
        children: [
          Icon(
            SemanticIcons.statusError,
            color: SemanticColor.destructive.solid(context),
          ),
          const SizedBox(width: Spacing.md),
          Expanded(
            child: Text(
              l10n.todayObservationErrorTitle,
              style: context.theme.typography.body.sm.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          // 重试按钮是固有宽度:给宽度上限,左侧 Expanded 文案才不会被挤成多行。
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 140),
            child: FButton(
              onPress: onRetry,
              variant: FButtonVariant.secondary,
              size: FButtonSizeVariant.xs,
              mainAxisSize: MainAxisSize.min,
              child: Flexible(
                child: Text(
                  l10n.todayRetryAction,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ObservationItem {
  const _ObservationItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.tag,
    required this.confidence,
    this.onPress,
    this.suggestionId,
    this.feedbackOptions,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String tag;
  final TodaySuggestionConfidence confidence;
  final VoidCallback? onPress;
  final String? suggestionId;
  final List<TodaySuggestionFeedback>? feedbackOptions;
}

/// Confidence-level badge for observation tiles.
///
/// Uses [FBadge] with different variants to visually distinguish confidence
/// levels:
/// - high → primary (solid, draws attention)
/// - medium → secondary (muted, less prominent)
/// - low → outline (minimal, de-emphasized)
class _ConfidenceBadge extends StatelessWidget {
  const _ConfidenceBadge({required this.label, required this.confidence});

  final String label;
  final TodaySuggestionConfidence confidence;

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.colors;
    final variant = switch (confidence) {
      TodaySuggestionConfidence.high => FBadgeVariant.primary,
      TodaySuggestionConfidence.medium => FBadgeVariant.secondary,
      TodaySuggestionConfidence.low => FBadgeVariant.outline,
    };
    // 前景色随变体走，且必须**显式**给：这里为了调字重传了 `style:`，
    // 它会取代 `FBadge` 放在 `DefaultTextStyle` 上的颜色（primary 变体
    // 本该是 `primaryForeground` 近白），文字于是退回继承的深色——
    // 表现就是「深色底 + 深色字」。
    final foreground = switch (variant) {
      FBadgeVariant.primary => colors.primaryForeground,
      FBadgeVariant.secondary => colors.secondaryForeground,
      _ => colors.foreground,
    };

    return FBadge(
      variant: variant,
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: context.theme.typography.body.xs.copyWith(
          color: foreground,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

// ── Helpers ───────────────────────────────────────────────────────────────

String _tagForConfidence(
  AppLocalizations l10n,
  TodaySuggestionConfidence confidence,
) {
  return switch (confidence) {
    TodaySuggestionConfidence.high => l10n.todayObservationReviewTag,
    TodaySuggestionConfidence.medium =>
      l10n.todayObservationMediumConfidenceTag,
    TodaySuggestionConfidence.low => l10n.todayObservationLowConfidenceTag,
  };
}
