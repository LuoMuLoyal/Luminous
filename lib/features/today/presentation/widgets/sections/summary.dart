import 'dart:async';

import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/core/errors/user_message.dart';
import 'package:luminous/core/feedback/toast.dart';
import 'package:luminous/core/l10n/context_l10n.dart';
import 'package:luminous/core/providers/session/session_snapshot.dart';
import 'package:luminous/core/router/app_routes.dart';
import 'package:luminous/features/settings/presentation/providers/user_settings.dart';
import 'package:luminous/features/today/domain/entities/briefing.dart';
import 'package:luminous/features/today/presentation/providers/briefing.dart';
import 'package:luminous/features/today/presentation/providers/surface.dart';
import 'package:luminous/features/today/presentation/widgets/shared/card_style.dart';
import 'package:luminous/features/today/presentation/widgets/shared/section.dart';
import 'package:luminous/features/today/presentation/widgets/shared/view_models.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class TodaySummarySection extends ConsumerStatefulWidget {
  const TodaySummarySection({super.key});

  @override
  ConsumerState<TodaySummarySection> createState() =>
      _TodaySummarySectionState();
}

class _TodaySummarySectionState extends ConsumerState<TodaySummarySection>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final CurvedAnimation _animation;
  bool _aiExpanded = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: DurationTokens.widgetExpand,
      vsync: this,
    );
    _animation = CurvedAnimation(
      parent: _controller,
      curve: MotionTokens.standard,
    );
  }

  @override
  void dispose() {
    _animation.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _toggleAi() {
    setState(() => _aiExpanded = !_aiExpanded);
    unawaited(_controller.toggle());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final dashboard = ref.watch(todaySurfaceDashboardProvider).dataOrNull;
    if (dashboard == null) return const SizedBox.shrink();
    final typography = context.theme.typography;
    final canAccessProtectedData = ref.watch(
      authSessionProvider.select((s) => s.canAccessProtectedData),
    );
    final digestEnabled = canAccessProtectedData
        ? ref.watch(
            userSettingsControllerProvider.select(
              (s) => s.asData?.value.digestEnabled,
            ),
          )
        : null;
    final briefingAsync = ref.watch(todayBriefingAnalysisControllerProvider);
    final briefingState = briefingAsync.asData?.value;
    final isRefreshing = briefingAsync.isLoading;
    final content = buildAiCardContent(
      l10n: l10n,
      dashboard: dashboard,
      canAccessProtectedData: canAccessProtectedData,
      digestEnabled: digestEnabled,
      briefingState: briefingState ?? const TodayBriefingCardState.idle(),
    );
    final metrics = buildOverviewItems(l10n, dashboard);
    final isPreview = !canAccessProtectedData;
    final actionLabel = _actionLabel(l10n, digestEnabled, briefingState);
    // 只有正文非空才算「有内容」:materialization 未就绪(pending/stale/failed)时
    // 服务端不下发 analysis,仓库层会合成一个空 analysis 占位(空 summary +
    // briefingGenerated=false),它既不是规则摘要,也没有可展开的依据。
    final hasSummaryText = (content.summary?.trim() ?? '').isNotEmpty;
    final hasAiContent = hasSummaryText || content.bullets.isNotEmpty;
    final showNotice = _showMaterializationNotice(briefingState);
    // 徽章描述的是它下方那段摘要的来源:briefingGenerated=false 表示服务端返回的是
    // 规则兜底文案(base-llm-summary 在模型未配置/输出被安全策略拒绝/生成失败时
    // 回落,见 Lucent common/llm/generators/base-llm-summary.service.ts)。没有正文
    // 时挂徽章会被读成「降级通知」,与同时出现的「分析生成中」互相矛盾(真机反馈)。
    final showRuleBasedLabel =
        hasSummaryText && briefingState?.analysis?.briefingGenerated == false;

    return TodaySection(
      title: l10n.todayHealthSummaryCardTitle,
      child: FCard(
        key: const Key('today-summary-card'),
        style: todayCardStyle(context, tone: TodayCardTone.soft),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            Spacing.md,
            Spacing.lg,
            Spacing.md,
            Spacing.md,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var index = 0; index < metrics.length; index += 1) ...[
                    Expanded(
                      child: _CompactSummaryMetric(item: metrics[index]),
                    ),
                    if (index < metrics.length - 1)
                      const SizedBox(width: Spacing.md),
                  ],
                ],
              ),
              const SizedBox(height: Spacing.md),
              if (content.summary != null) ...[
                MarkdownBody(
                  data: content.summary!,
                  selectable: true,
                  styleSheet: MarkdownStyle.assistantGenerated(
                    context,
                    paragraphWeight: FontWeight.w700,
                  ),
                ),
              ] else if (!isPreview) ...[
                Text(
                  l10n.todaySummaryFallbackNarrative,
                  style: typography.body.xs.copyWith(
                    color: SemanticColor.neutral.solid(context),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
              if (showRuleBasedLabel) ...[
                const SizedBox(height: Spacing.sm),
                FBadge(
                  variant: FBadgeVariant.outline,
                  child: Text(l10n.todayAnalysisRuleBasedLabel),
                ),
              ],
              // --- Expand/collapse bullets + action button in one row ---
              // 按钮是固有宽度,放进 Row 会先占满固有宽度并把展开链接挤出右缘;
              // Wrap 靠右对齐,放不下时按钮换到下一行而不是溢出。
              if (hasAiContent) ...[
                const SizedBox(height: Spacing.sm),
                Wrap(
                  alignment: WrapAlignment.end,
                  spacing: Spacing.md,
                  runSpacing: Spacing.sm,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    _BriefingExpandButton(
                      onTap: _toggleAi,
                      l10n: l10n,
                      isCollapse: _aiExpanded,
                    ),
                    if (!isPreview)
                      FButton(
                        onPress: isRefreshing
                            ? null
                            : () => _handleSummaryAction(
                                context,
                                ref,
                                digestEnabled,
                                briefingState,
                                l10n,
                              ),
                        variant: FButtonVariant.ghost,
                        size: FButtonSizeVariant.xs,
                        mainAxisSize: MainAxisSize.min,
                        child: Flexible(
                          child: Text(
                            actionLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                  ],
                ),
              ] else if (!isPreview) ...[
                const SizedBox(height: Spacing.sm),
                Align(
                  alignment: Alignment.centerRight,
                  child: FButton(
                    onPress: isRefreshing
                        ? null
                        : () => _handleSummaryAction(
                            context,
                            ref,
                            digestEnabled,
                            briefingState,
                            l10n,
                          ),
                    variant: FButtonVariant.ghost,
                    size: FButtonSizeVariant.xs,
                    mainAxisSize: MainAxisSize.min,
                    child: Flexible(
                      child: Text(
                        actionLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
              ],
              AnimatedBuilder(
                animation: _animation,
                builder: (context, child) =>
                    FCollapsible(value: _animation.value, child: child!),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: Spacing.sm),
                    for (final bullet in content.bullets.take(3))
                      Padding(
                        padding: const EdgeInsets.only(bottom: Spacing.xs),
                        child: _SummaryBullet(item: bullet),
                      ),
                    if (content.footer case final footer?)
                      Padding(
                        padding: const EdgeInsets.only(top: Spacing.xs),
                        child: Text(
                          footer,
                          style: typography.body.xs.copyWith(
                            color: SemanticColor.neutral.solid(context),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              if (showNotice && briefingState != null) ...[
                if (briefingState.materializationStatus case final status?)
                  _AnalysisMaterializationNotice(
                    status: status,
                    computedAt: briefingState.computedAt,
                    l10n: l10n,
                    onRetry: status == TodayBriefingMaterializationStatus.failed
                        ? () => _handleSummaryAction(
                            context,
                            ref,
                            digestEnabled,
                            briefingState,
                            l10n,
                          )
                        : null,
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _actionLabel(
    AppLocalizations l10n,
    bool? digestEnabled,
    TodayBriefingCardState? briefingState,
  ) {
    if (digestEnabled == false || briefingState?.isDisabled == true) {
      return l10n.todayBriefingSummaryOpenSettingsAction;
    }
    if (briefingState?.status == TodayBriefingCardStatus.error) {
      return l10n.todayRetryAction;
    }
    return l10n.todayAnalysisRefreshAction;
  }

  bool _showMaterializationNotice(TodayBriefingCardState? briefingState) {
    if (briefingState == null) return false;
    if (briefingState.status != TodayBriefingCardStatus.success) return false;
    return switch (briefingState.materializationStatus) {
      TodayBriefingMaterializationStatus.pending ||
      TodayBriefingMaterializationStatus.stale ||
      TodayBriefingMaterializationStatus.failed => true,
      _ => false,
    };
  }

  Future<void> _handleSummaryAction(
    BuildContext context,
    WidgetRef ref,
    bool? digestEnabled,
    TodayBriefingCardState? briefingState,
    AppLocalizations l10n,
  ) async {
    if (digestEnabled == false) {
      unawaited(context.push(Routes.settings));
      return;
    }

    await ref.read(todayBriefingAnalysisControllerProvider.notifier).refresh();

    if (!context.mounted) return;

    final error = ref.read(todayBriefingAnalysisControllerProvider).error;
    if (error != null) {
      // 失败对象过一遍错误归一 seam：error.toString() 会把
      // 「LucentFailure(kind: ..., code: ...)」这类诊断串直接怼到屏幕上。
      await Toast.show(
        context,
        userMessageFromError(
          error,
          l10n: l10n,
          fallback: l10n.todayBriefingSummaryErrorHint,
        ),
      );
    }
  }
}

class _AnalysisMaterializationNotice extends StatelessWidget {
  const _AnalysisMaterializationNotice({
    required this.status,
    required this.l10n,
    this.computedAt,
    this.onRetry,
  });

  final TodayBriefingMaterializationStatus status;
  final DateTime? computedAt;
  final AppLocalizations l10n;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final message = switch (status) {
      TodayBriefingMaterializationStatus.pending =>
        l10n.todayAnalysisPendingHint,
      TodayBriefingMaterializationStatus.stale => l10n.todayAnalysisStaleHint,
      TodayBriefingMaterializationStatus.failed => l10n.todayAnalysisFailedHint,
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
          if (status == TodayBriefingMaterializationStatus.failed &&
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
                  l10n.todayRetryAction,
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

class _BriefingExpandButton extends StatelessWidget {
  const _BriefingExpandButton({
    required this.onTap,
    required this.l10n,
    this.isCollapse = false,
  });

  final VoidCallback onTap;
  final AppLocalizations l10n;
  final bool isCollapse;

  @override
  Widget build(BuildContext context) {
    return FTappable(
      onPress: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Spacing.sm),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              isCollapse
                  ? l10n.todaySuggestionHideEvidence
                  : l10n.todaySuggestionShowEvidence,
              style: context.theme.typography.body.xs.copyWith(
                color: SemanticColor.primary.solid(context),
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: Spacing.xs),
            AnimatedRotation(
              turns: isCollapse ? 0.25 : 0,
              duration: DurationTokens.widgetQuick,
              child: Icon(
                SemanticIcons.actionNext,
                size: IconSizeTokens.sm,
                color: SemanticColor.primary.solid(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CompactSummaryMetric extends StatelessWidget {
  const _CompactSummaryMetric({required this.item});

  final TodayOverviewItem item;

  @override
  Widget build(BuildContext context) {
    final typography = context.theme.typography;
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(
          item.icon,
          color: item.color.solid(context),
          size: IconSizeTokens.md,
        ),
        const SizedBox(width: Spacing.sm),
        Flexible(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.label,
                style: typography.body.xs2.copyWith(
                  color: SemanticColor.neutral.solid(context),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: Spacing.xs),
              Text(
                item.value,
                style: typography.body.sm.copyWith(
                  fontWeight: item.isDegraded || item.isFallback
                      ? FontWeight.w700
                      : FontWeight.w700,
                  color: item.isDegraded
                      ? SemanticColor.destructive.solid(context)
                      : (item.isFallback
                            ? SemanticColor.neutral.solid(context)
                            : null),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SummaryBullet extends StatelessWidget {
  const _SummaryBullet({required this.item});

  final TodayBriefingItem item;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: Spacing.xs),
          child: Icon(
            item.icon,
            color: item.color.fill(context),
            size: IconSizeTokens.sm,
          ),
        ),
        const SizedBox(width: Spacing.md),
        Expanded(
          child: Text(
            item.text,
            style: context.theme.typography.body.xs.copyWith(
              color: SemanticColor.neutral.solid(context),
            ),
          ),
        ),
      ],
    );
  }
}
