import 'package:forui/forui.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/core/l10n/context_l10n.dart';
import 'package:luminous/features/review/domain/entities/review.dart';
import 'package:luminous/features/review/presentation/utils/review_formatters.dart';
import 'package:material_ui/material_ui.dart';

/// 回顾首屏的事件头部（被动展示）。
///
/// P0-6：check-in / end 动作从 review 主路径移除（动作收口 Today），此头部
/// 只做信息呈现：active 事件渲染紧凑被动卡（标题、状态 chip、已进行天数、
/// 今日是否已确认一行 + 「去今日 check-in」浅链接切 today tab）；ended 事件
/// 保留结果/时段展示，不含任何动作。完整四段回顾仍走 `/review/:eventId`
/// 详情页。
class EventHeaderSection extends StatelessWidget {
  const EventHeaderSection({
    super.key,
    required this.event,
    required this.todayCheckIn,
    required this.onGoTodayCheckIn,
  });

  final ReviewEvent event;
  final ReviewTodayCheckIn? todayCheckIn;

  /// 「去今日 check-in」浅链接回调（页面层切 today tab）。
  final VoidCallback onGoTodayCheckIn;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isActive = event.status == ReviewEventStatus.active;
    final outcome = event.outcome;
    final checkIn = todayCheckIn;
    final typography = context.theme.typography;
    final started = DateTime.tryParse(event.startedAt)?.toLocal();
    final elapsedDays = started == null
        ? null
        : DateTime.now().difference(started).inDays + 1;

    return FCard(
      key: const Key('review-event-header'),
      child: Padding(
        padding: const EdgeInsets.all(Spacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 事件标题在最前：TalkBack/VoiceOver 语义顺序与视觉一致。
            Text(
              event.title,
              style: typography.display.lg.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: Spacing.md),
            Row(
              children: [
                Flexible(
                  child: _ReviewStatusChip(
                    key: const Key('review-event-status-chip'),
                    label: switch (event.status) {
                      ReviewEventStatus.active => l10n.reviewReviewStatusActive,
                      ReviewEventStatus.ended => l10n.reviewReviewStatusEnded,
                      ReviewEventStatus.unknown =>
                        l10n.reviewReviewStatusUnknown,
                    },
                    tone: isActive
                        ? SemanticColor.primary
                        : SemanticColor.neutral,
                  ),
                ),
                const Spacer(),
              ],
            ),
            const SizedBox(height: Spacing.sm),
            Text(
              reviewEventKindLabel(l10n, event.kind),
              style: typography.body.xs.copyWith(
                color: SemanticColor.neutral.solid(context),
              ),
            ),
            if (isActive && elapsedDays != null) ...[
              const SizedBox(height: Spacing.sm),
              Text(
                l10n.reviewActiveEventElapsedDays(elapsedDays),
                style: typography.body.xs.copyWith(
                  color: SemanticColor.neutral.solid(context),
                ),
              ),
            ],
            const SizedBox(height: Spacing.sm),
            Text(
              l10n.reviewReviewStartedLabel(
                reviewShortDateLabel(context, event.startedAt),
              ),
              style: typography.body.xs.copyWith(
                color: SemanticColor.neutral.solid(context),
              ),
            ),
            if (event.endedAt != null) ...[
              const SizedBox(height: Spacing.xs),
              Text(
                l10n.reviewReviewEndedLabel(
                  reviewShortDateLabel(context, event.endedAt!),
                ),
                style: typography.body.xs.copyWith(
                  color: SemanticColor.neutral.solid(context),
                ),
              ),
            ],
            if (event.currentMedicineIds.isNotEmpty) ...[
              const SizedBox(height: Spacing.xs),
              Text(
                l10n.reviewReviewMedicineCountLabel(
                  event.currentMedicineIds.length,
                ),
                style: typography.body.xs.copyWith(
                  color: SemanticColor.neutral.solid(context),
                ),
              ),
            ],
            if (!isActive && outcome != null) ...[
              const SizedBox(height: Spacing.md),
              // 标签 + 结果徽标:徽标是固有宽度组件,放进 Row 会先把左侧标签
              // 挤到右边溢出;Wrap 在放不下时让徽标换到下一行。
              Wrap(
                spacing: Spacing.sm,
                runSpacing: Spacing.sm,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    l10n.reviewReviewOutcomeLabel,
                    style: typography.body.xs.copyWith(
                      color: SemanticColor.neutral.solid(context),
                    ),
                  ),
                  _ReviewStatusChip(
                    label: reviewOutcomeLabel(l10n, outcome),
                    tone: _outcomeTone(outcome),
                  ),
                ],
              ),
            ],
            if (isActive) ...[
              const SizedBox(height: Spacing.md),
              if (checkIn != null)
                Text(
                  l10n.reviewReviewCheckInDoneToday(
                    reviewOutcomeLabel(l10n, checkIn.outcome),
                  ),
                  style: typography.body.xs.copyWith(
                    color: SemanticColor.neutral.solid(context),
                  ),
                )
              else
                // 今日尚未确认：浅链接切到 today tab 自行呈现 check-in。
                FButton(
                  key: const Key('review-go-today-check-in'),
                  variant: FButtonVariant.ghost,
                  size: FButtonSizeVariant.sm,
                  onPress: onGoTodayCheckIn,
                  // Forui 按钮内部 Row 对大字号不收缩，包一层 Flexible 让其
                  // 受约束并省略号截断，避免长文本横溢。
                  child: Flexible(
                    child: Text(
                      l10n.reviewActiveEventGoTodayCheckIn,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  SemanticColor _outcomeTone(ReviewEventOutcome outcome) {
    return switch (outcome) {
      ReviewEventOutcome.improved => SemanticColor.success,
      ReviewEventOutcome.unchanged => SemanticColor.neutral,
      ReviewEventOutcome.worsened => SemanticColor.warning,
      ReviewEventOutcome.unknown => SemanticColor.neutral,
    };
  }
}

/// 状态/结果徽标：带色调的小圆角 chip，非告警语义。
class _ReviewStatusChip extends StatelessWidget {
  const _ReviewStatusChip({super.key, required this.label, required this.tone});

  final String label;
  final SemanticColor tone;

  @override
  Widget build(BuildContext context) {
    final color = tone.solid(context);
    final background = tone.muted(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: context.theme.style.borderRadius.pill,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Spacing.md,
          vertical: Spacing.xs,
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.theme.typography.body.xs2.copyWith(
            color: color,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
