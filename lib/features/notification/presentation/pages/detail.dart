import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/core/errors/user_message.dart';
import 'package:luminous/core/feedback/toast.dart';
import 'package:luminous/core/logger/log_level.dart';
import 'package:luminous/core/router/action_route_mapper.dart';
import 'package:luminous/core/router/app_routes.dart';
import 'package:luminous/core/utils/date_format.dart';
import 'package:luminous/core/widgets/common/dialog/dialog_shell.dart';
import 'package:luminous/core/widgets/common/state_views.dart';
import 'package:luminous/core/widgets/layout/page_scaffold.dart';
import 'package:luminous/core/widgets/layout/responsive_content_frame.dart';
import 'package:luminous/features/notification/domain/entities/notification.dart';
import 'package:luminous/features/notification/presentation/providers/data_access.dart';
import 'package:luminous/features/notification/presentation/providers/notification.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class NotificationDetailPage extends ConsumerWidget {
  const NotificationDetailPage({super.key, required this.notificationId});

  final String notificationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final detailAsync = ref.watch(notificationDetailProvider(notificationId));

    final width = MediaQuery.sizeOf(context).width;
    final content = ResponsiveContentFrame(
      child: Padding(
        padding: EdgeInsets.symmetric(
          vertical: width < Breakpoints.mobile ? Spacing.xl2 : Spacing.xl3,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            detailAsync.when(
              data: (detail) {
                if (detail == null) {
                  return StateMessageView(
                    title: l10n.notificationNotFoundTitle,
                    description: l10n.notificationNotFoundDescription,
                    icon: SemanticIcons.statusBlocked,
                    tone: StateTone.neutral,
                  );
                }
                return _DetailBody(detail: detail);
              },
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(Spacing.xl6),
                  child: SkeletonShimmer(
                    child: InlineSkeletonBlock(height: 120, widthFactor: 1),
                  ),
                ),
              ),
              error: (error, _) => StateErrorView(
                title: l10n.notificationErrorTitle,
                description: userMessageFromError(
                  error,
                  fallback: l10n.notificationErrorTitle,
                  l10n: l10n,
                ),
                icon: SemanticIcons.statusError,
                actionLabel: l10n.notificationRetryAction,
                onAction: () =>
                    ref.invalidate(notificationDetailProvider(notificationId)),
              ),
            ),
          ],
        ),
      ),
    );

    return PageScaffold(
      title: l10n.notificationDetailTitle,
      centerTitle: false,
      child: SingleChildScrollView(child: content),
    );
  }
}

class _DetailBody extends ConsumerStatefulWidget {
  const _DetailBody({required this.detail});

  final NotificationDetail detail;

  @override
  ConsumerState<_DetailBody> createState() => _DetailBodyState();
}

class _DetailBodyState extends ConsumerState<_DetailBody> {
  bool _autoMarkedRead = false;

  @override
  void initState() {
    super.initState();
    if (!widget.detail.isRead && !_autoMarkedRead) {
      _autoMarkedRead = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _autoMarkRead());
    }
  }

  Future<void> _autoMarkRead() async {
    if (!mounted) return;
    final repo = ref.read(notificationRepositoryProvider);
    try {
      final result = await repo.markAsRead(widget.detail.id).run();
      result.fold(
        (failure) {
          // 自动标记已读属 best-effort：失败仅记录日志，不打断详情页。
          appTalker.warning(
            'NotificationDetailPage auto-mark-read failed: $failure',
          );
        },
        (_) {
          ref.invalidate(notificationUnreadCountProvider);
          ref.invalidate(notificationListControllerProvider);
        },
      );
    } catch (e) {
      // 协议异常（非 problem+json 错误体）逃逸 .run()：自动标记已读仍属
      // best-effort，仅记录日志，不产生未处理异步异常（today 水目标同款）。
      appTalker.warning(
        'NotificationDetailPage auto-mark-read protocol error: $e',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final detail = widget.detail;
    final destination = _destinationFor(detail);
    final typography = context.theme.typography;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _TypeChip(type: detail.type),
        const SizedBox(height: Spacing.lg),
        Text(
          detail.title,
          style: typography.display.xl.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: Spacing.md),
        Text(
          _formatTime(context, detail.createdAt),
          style: typography.body.xs.copyWith(
            color: SemanticColor.neutral.solid(context),
          ),
        ),
        const SizedBox(height: Spacing.xl),
        FCard(
          child: Padding(
            padding: const EdgeInsets.all(Spacing.lg),
            child: Text(
              detail.content,
              style: typography.body.md.copyWith(height: 1.6),
            ),
          ),
        ),
        const SizedBox(height: Spacing.xl3),
        _ActionBar(
          detail: detail,
          destination: destination,
          onNavigate: destination == null
              ? null
              : () => _handleAction(context, destination),
          onMarkRead: () async {
            final repo = ref.read(notificationRepositoryProvider);
            try {
              final result = await repo.markAsRead(detail.id).run();
              result.fold((failure) => throw failure, (_) {});
              ref.invalidate(notificationUnreadCountProvider);
              ref.invalidate(notificationListControllerProvider);
              ref.invalidate(notificationDetailProvider(detail.id));
              if (!context.mounted) return;
              unawaited(Toast.show(context, l10n.notificationMarkReadSuccess));
              context.pop();
            } catch (e) {
              // Left 投影为失败 toast；成功分支（成功 toast/pop）不执行。
              if (!context.mounted) return;
              unawaited(
                Toast.show(
                  context,
                  userMessageFromError(
                    e,
                    // 死路径兜底（LucentFailure.message 恒非空）：失败语义，
                    // 不再误用成功文案；l10n 无 mark 失败文案，故为空串。
                    fallback: '',
                    l10n: l10n,
                  ),
                ),
              );
            }
          },
          onMarkUnread: () async {
            final repo = ref.read(notificationRepositoryProvider);
            try {
              final result = await repo.markAsUnread(detail.id).run();
              result.fold((failure) => throw failure, (_) {});
              ref.invalidate(notificationUnreadCountProvider);
              ref.invalidate(notificationListControllerProvider);
              if (!context.mounted) return;
              unawaited(
                Toast.show(context, l10n.notificationMarkUnreadSuccess),
              );
              context.pop();
            } catch (e) {
              // Left 投影为失败 toast；成功分支（成功 toast/pop）不执行。
              if (!context.mounted) return;
              unawaited(
                Toast.show(
                  context,
                  userMessageFromError(
                    e,
                    // 死路径兜底（LucentFailure.message 恒非空）：失败语义，
                    // 不再误用成功文案；l10n 无 mark 失败文案，故为空串。
                    fallback: '',
                    l10n: l10n,
                  ),
                ),
              );
            }
          },
          onDelete: () async {
            final controller = ref.read(
              notificationListControllerProvider.notifier,
            );
            await controller.deleteNotification(detail.id);
            if (context.mounted) {
              unawaited(Toast.show(context, l10n.notificationDeleteSuccess));
              context.pop();
            }
          },
        ),
      ],
    );
  }

  String _formatTime(BuildContext context, String iso8601) {
    final locale = Localizations.localeOf(context);
    return formatDateTimeLabel(iso8601, locale, fallback: iso8601);
  }

  String? _destinationFor(NotificationDetail detail) {
    final resolved = resolveNotificationDestination(
      action: detail.action,
      actionPayload: detail.actionPayload,
    );
    if (resolved != null) return resolved;
    return switch (detail.type) {
      NotificationType.todayBriefing => Routes.home,
      NotificationType.assistantProactiveSuggestion => Routes.assistant,
      _ => null,
    };
  }

  void _handleAction(BuildContext context, String route) {
    if (route == Routes.assistant) {
      context.go(route);
      return;
    }
    unawaited(context.push(route));
  }
}

class _TypeChip extends StatelessWidget {
  const _TypeChip({required this.type});

  final NotificationType type;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final (label, color) = switch (type) {
      NotificationType.todayBriefing => (
        l10n.notificationTypeAiTodaySummary,
        SemanticColor.primary,
      ),
      NotificationType.digestWeeklyInsight => (
        l10n.notificationTypeAiWeeklyInsight,
        SemanticColor.primary,
      ),
      NotificationType.reportGenerated => (
        l10n.notificationTypeReportGenerated,
        SemanticColor.primary,
      ),
      NotificationType.passwordChanged => (
        l10n.notificationTypePasswordChanged,
        SemanticColor.destructive,
      ),
      NotificationType.assistantProactiveSuggestion => (
        l10n.notificationTypeAiProactiveSuggestion,
        SemanticColor.primary,
      ),
      NotificationType.medicineMissedDose => (
        l10n.notificationTypeMedicineMissedDose,
        SemanticColor.destructive,
      ),
      NotificationType.medicineReminder => (
        l10n.notificationTypeMedicineReminder,
        SemanticColor.primary,
      ),
      NotificationType.systemAnnouncement => (
        l10n.notificationTypeSystemAnnouncement,
        SemanticColor.primary,
      ),
      NotificationType.oauthLogin => (
        l10n.notificationTypeOauthLogin,
        SemanticColor.destructive,
      ),
      NotificationType.identityLinked => (
        l10n.notificationTypeIdentityLinked,
        SemanticColor.primary,
      ),
      NotificationType.unknown => (
        l10n.notificationTypeUnknown,
        SemanticColor.neutral,
      ),
    };

    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.muted(context),
        borderRadius: context.theme.style.borderRadius.xs,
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
          style: context.theme.typography.body.sm.copyWith(
            color: color.solid(context),
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _ActionBar extends StatelessWidget {
  const _ActionBar({
    required this.detail,
    required this.destination,
    required this.onNavigate,
    required this.onMarkRead,
    required this.onMarkUnread,
    required this.onDelete,
  });

  final NotificationDetail detail;
  final String? destination;
  final VoidCallback? onNavigate;
  final VoidCallback onMarkRead;
  final VoidCallback onMarkUnread;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final actions = <Widget>[
      if (destination != null)
        FButton(
          onPress: onNavigate,
          prefix: const Icon(
            SemanticIcons.actionExternalLink,
            size: IconSizeTokens.md,
          ),
          // FButton 内部 Row 给非 flex 子节点无界主轴约束:标签 Flexible + 省略。
          child: Flexible(
            child: Text(
              l10n.notificationActionNavigate,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      if (destination != null) const SizedBox(width: Spacing.md),
      FButton(
        variant: FButtonVariant.outline,
        onPress: detail.isRead ? onMarkUnread : onMarkRead,
        prefix: Icon(
          detail.isRead
              ? SemanticIcons.notificationRead
              : SemanticIcons.statusAllDone,
          size: 18,
        ),
        child: Flexible(
          child: Text(
            detail.isRead
                ? l10n.notificationActionMarkUnread
                : l10n.notificationActionMarkRead,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
        ),
      ),
      const SizedBox(width: Spacing.md),
      FButton(
        variant: FButtonVariant.destructive,
        onPress: () => _showDeleteConfirm(context, onDelete),
        prefix: const Icon(SemanticIcons.actionDelete, size: IconSizeTokens.md),
        child: Flexible(
          child: Text(
            l10n.notificationActionDelete,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
        ),
      ),
    ];

    return Wrap(spacing: Spacing.md, runSpacing: Spacing.md, children: actions);
  }

  void _showDeleteConfirm(BuildContext context, VoidCallback onDelete) {
    final l10n = AppLocalizations.of(context)!;
    unawaited(
      showAppDialog<void>(
        context: context,
        maxWidth: LayoutScaleResolver.wideDialogMaxWidthFor(
          MediaQuery.sizeOf(context).width,
        ),
        // 短内容走 DialogShell 默认滚动:窄屏 + 大字号下不会底溢。
        builder: (context) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.notificationDeleteConfirmTitle,
              style: context.theme.typography.body.lg,
            ),
            const SizedBox(height: Spacing.md),
            Text(
              l10n.notificationDeleteConfirmDescription,
              style: context.theme.typography.body.sm,
            ),
            const SizedBox(height: Spacing.xl),
            // 按钮是固有宽度:Row 会先给它们无界主轴约束、把右缘顶出弹窗。
            DialogActionRow(
              actions: [
                DialogActionButton(
                  label: l10n.notificationDeleteConfirmCancel,
                  variant: FButtonVariant.ghost,
                  onPress: () => Navigator.of(context).pop(),
                ),
                DialogActionButton(
                  label: l10n.notificationDeleteConfirmConfirm,
                  variant: FButtonVariant.destructive,
                  onPress: () {
                    Navigator.of(context).pop();
                    onDelete();
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
