import 'package:forui/forui.dart';
import 'package:intl/intl.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/core/l10n/context_l10n.dart';
import 'package:luminous/core/widgets/common/state_views.dart';
import 'package:luminous/features/today/domain/entities/suggestion.dart';
import 'package:luminous/features/today/presentation/widgets/shared/card_style.dart';
import 'package:luminous/features/today/presentation/widgets/shared/section.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Empty state shown when no suggestion is available.
class SuggestionEmptyState extends StatelessWidget {
  const SuggestionEmptyState({super.key, required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final typography = context.theme.typography;
    return FCard(
      style: todayCardStyle(context),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Spacing.lg,
          vertical: Spacing.xl2,
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                SemanticIcons.assistantEmptySuggestion,
                size: IconSizeTokens.xl2,
                color: SemanticColor.neutral.solid(context),
              ),
              const SizedBox(height: Spacing.md),
              Text(
                l10n.todaySuggestionEmptyTitle,
                style: typography.body.md.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: Spacing.xs),
              Text(
                l10n.todaySuggestionEmptySubtitle,
                style: typography.body.xs.copyWith(
                  color: SemanticColor.neutral.solid(context),
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Skeleton loading state for the primary suggestion section.
///
/// Mirrors the real [SuggestionPrimaryCard] structure: header area with
/// icon + title lines, body with reason lines, and an action row.
class SuggestionSkeleton extends StatelessWidget {
  const SuggestionSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.colors;
    final borderRadius = context.theme.style.borderRadius;

    return SkeletonShimmer(
      child: FCard(
        style: todayCardStyle(context),
        child: Padding(
          padding: const EdgeInsets.all(Spacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header row: title + primary action
              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 22,
                      decoration: BoxDecoration(
                        color: colors.secondary,
                        borderRadius: borderRadius.xs,
                      ),
                    ),
                  ),
                  const SizedBox(width: Spacing.md),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.secondary,
                      borderRadius: borderRadius.pill,
                    ),
                    child: const SizedBox(width: 80, height: 32),
                  ),
                ],
              ),
              const SizedBox(height: Spacing.sm),
              // Reason lines
              Container(
                height: 14,
                decoration: BoxDecoration(
                  color: colors.secondary,
                  borderRadius: borderRadius.xs,
                ),
              ),
              const SizedBox(height: Spacing.sm),
              Container(
                height: 14,
                width: 200,
                decoration: BoxDecoration(
                  color: colors.secondary,
                  borderRadius: borderRadius.xs,
                ),
              ),
              const SizedBox(height: Spacing.lg),
              // Secondary action + evidence toggle, on one line
              Row(
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.secondary,
                      borderRadius: borderRadius.pill,
                    ),
                    child: const SizedBox(width: 64, height: 24),
                  ),
                  const SizedBox(width: Spacing.sm),
                  Container(
                    width: 56,
                    height: 12,
                    decoration: BoxDecoration(
                      color: colors.secondary,
                      borderRadius: borderRadius.xs,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Error state for the primary suggestion section.
class SuggestionErrorState extends StatelessWidget {
  const SuggestionErrorState({
    super.key,
    required this.l10n,
    required this.onRetry,
  });

  final AppLocalizations l10n;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return FCard(
      style: todayCardStyle(context),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Spacing.lg,
          vertical: Spacing.xl2,
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                SemanticIcons.statusError,
                size: IconSizeTokens.xl2,
                color: SemanticColor.neutral.solid(context),
              ),
              const SizedBox(height: Spacing.md),
              Text(
                l10n.todaySuggestionErrorHint,
                style: context.theme.typography.body.sm.copyWith(
                  color: SemanticColor.neutral.solid(context),
                ),
              ),
              const SizedBox(height: Spacing.md),
              FButton(
                onPress: onRetry,
                variant: FButtonVariant.secondary,
                size: FButtonSizeVariant.sm,
                child: Text(l10n.todaySuggestionRetryAction),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Lightweight status notice shown below a retained suggestion card.
class SuggestionMaterializationNotice extends StatelessWidget {
  const SuggestionMaterializationNotice({
    super.key,
    required this.status,
    required this.computedAt,
    required this.l10n,
    this.onRetry,
  });

  final TodaySuggestionMaterializationStatus status;
  final DateTime? computedAt;
  final AppLocalizations l10n;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final computedAtValue = computedAt;
    final message = switch (status) {
      TodaySuggestionMaterializationStatus.pending =>
        l10n.todaySuggestionLoadingHint,
      TodaySuggestionMaterializationStatus.stale =>
        computedAtValue != null
            ? l10n.todayUpdatedAt(
                DateFormat.Hm(
                  l10n.localeName,
                ).format(computedAtValue.toLocal()),
              )
            : l10n.todaySuggestionLoadingHint,
      TodaySuggestionMaterializationStatus.failed =>
        l10n.todaySuggestionErrorHint,
      _ => null,
    };

    if (message == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: Spacing.sm),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: context.theme.typography.body.xs2.copyWith(
                color: SemanticColor.neutral.solid(context),
              ),
            ),
          ),
          if (status == TodaySuggestionMaterializationStatus.failed &&
              onRetry != null) ...[
            const SizedBox(width: Spacing.sm),
            FButton(
              onPress: onRetry,
              variant: FButtonVariant.ghost,
              size: FButtonSizeVariant.xs,
              // 该 Row 给非 flex 子节点无界主轴约束:标签 Flexible 必须配
              // mainAxisSize.min,否则 RenderFlex 断言失败。
              mainAxisSize: MainAxisSize.min,
              child: Flexible(
                child: Text(
                  l10n.todaySuggestionRetryAction,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Compact error state for the secondary suggestions section.
class SecondarySuggestionErrorState extends StatelessWidget {
  const SecondarySuggestionErrorState({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return TodaySection(
      title: l10n.todaySecondarySuggestionSectionTitle,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Spacing.lg,
          vertical: Spacing.xl,
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                SemanticIcons.statusError,
                size: IconSizeTokens.lg,
                color: SemanticColor.neutral.solid(context),
              ),
              const SizedBox(height: Spacing.sm),
              Text(
                l10n.todaySuggestionSecondaryErrorHint,
                style: context.theme.typography.body.xs.copyWith(
                  color: SemanticColor.neutral.solid(context),
                ),
              ),
              const SizedBox(height: Spacing.sm),
              FButton(
                onPress: onRetry,
                variant: FButtonVariant.ghost,
                size: FButtonSizeVariant.xs,
                child: Text(l10n.todaySuggestionRetryAction),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Skeleton loading state for the secondary suggestions section.
///
/// Renders 1-2 placeholder rows matching the real secondary suggestion card
/// structure so the loading-to-loaded transition doesn't cause a layout jump.
class SecondarySuggestionSkeleton extends StatelessWidget {
  const SecondarySuggestionSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.colors;
    final borderRadius = context.theme.style.borderRadius;

    return TodaySection(
      title: context.l10n.todaySecondarySuggestionSectionTitle,
      child: SkeletonShimmer(
        child: Column(
          children: [
            for (var i = 0; i < 2; i++) ...[
              if (i > 0) const SizedBox(height: Spacing.md),
              FCard(
                style: todayCardStyle(context, tone: TodayCardTone.soft),
                child: Padding(
                  padding: const EdgeInsets.all(Spacing.lg),
                  child: Row(
                    children: [
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: colors.secondary,
                          borderRadius: borderRadius.sm,
                        ),
                        child: const SizedBox.square(dimension: Spacing.xl3),
                      ),
                      const SizedBox(width: Spacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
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
                              width: 140,
                              decoration: BoxDecoration(
                                color: colors.secondary,
                                borderRadius: borderRadius.xs,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
