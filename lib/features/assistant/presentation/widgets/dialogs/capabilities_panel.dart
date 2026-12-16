import 'dart:async';

import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/core/router/app_routes.dart';
import 'package:luminous/core/widgets/common/dialog/dialog_shell.dart';
import 'package:luminous/core/widgets/common/dialog/sheet_drag_handle.dart';
import 'package:luminous/features/assistant/domain/entities/models.dart';
import 'package:luminous/features/assistant/presentation/utils/ui_formatters.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// F-10 能力详情面板入口:桌面用对话框、移动端用底部 sheet(与 report 特征
/// 的 share 管理入口一致),内容为 [AssistantCapabilitiesPanel]。
///
/// 入口放在 assistant 页右上角动作区(设置按钮旁),与「助手设置」同属
/// 能力类入口;不使用会话抽屉头部 —— 抽屉语义是「历史会话」,能力明细与
/// 会话列表无关。
Future<void> showAssistantCapabilitiesSheet(
  BuildContext context,
  AssistantCapabilities capabilities,
) {
  final isDesktop = MediaQuery.sizeOf(context).width >= Breakpoints.desktop;

  if (isDesktop) {
    return showFDialog<void>(
      context: context,
      builder: (dialogContext, _, _) => DialogShell(
        maxWidth: LayoutScaleResolver.dialogStandardMaxWidth,
        builder: (_) => AssistantCapabilitiesPanel(capabilities: capabilities),
      ),
    );
  }

  // Forui 的 showFSheet 不画背景,必须由 SheetSurface 提供不透明表面;
  // Material 的 showModalBottomSheet 会带上 Material surface 色与把手,
  // 与其余 Forui sheet 不一致。
  return showFSheet<void>(
    context: context,
    side: FLayout.btt,
    mainAxisMaxRatio: 0.85,
    builder: (sheetContext) => SheetSurface(
      child: AssistantCapabilitiesPanel(capabilities: capabilities),
    ),
  );
}

/// F-10 能力详情面板:顶部能力摘要,下方按组列出内置工具 / 外部连接器 /
/// 技能。停用态沿用工具行口径;连接器失败给出可操作提示。
class AssistantCapabilitiesPanel extends StatelessWidget {
  const AssistantCapabilitiesPanel({super.key, required this.capabilities});

  final AssistantCapabilities capabilities;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tools = capabilities.tools;
    final externalServers = capabilities.externalServers;
    final skills = capabilities.skills;
    final typography = context.theme.typography;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          Spacing.xl,
          Spacing.lg,
          Spacing.xl,
          Spacing.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (MediaQuery.sizeOf(context).width < Breakpoints.desktop)
              const Center(child: SheetDragHandle()),
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.assistantCapabilitiesAction,
                    style: typography.display.xl,
                  ),
                ),
                // 关闭按钮是固有宽度:给宽度上限,标题(Expanded)才不会被挤。
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 56),
                  child: FButton.icon(
                    variant: FButtonVariant.ghost,
                    onPress: () => Navigator.of(context).pop(),
                    child: const Icon(SemanticIcons.actionClose),
                  ),
                ),
              ],
            ),
            const SizedBox(height: Spacing.lg),
            Text(
              l10n.assistantCapabilitiesSummaryTitle,
              style: typography.body.md.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: Spacing.sm),
            _SummaryRow(
              label: l10n.assistantSettingsEnableTitle,
              icon: SemanticIcons.assistantEntry,
              enabled: capabilities.assistantEnabled,
            ),
            _SummaryRow(
              label: l10n.assistantSettingsMemoryTitle,
              icon: SemanticIcons.assistantMemory,
              enabled: capabilities.assistantMemoryEnabled,
            ),
            _SummaryRow(
              label: l10n.assistantCapabilitiesMemoryServiceLabel,
              icon: SemanticIcons.assistantMemory,
              enabled: capabilities.memoryAvailable,
            ),
            _SummaryRow(
              label: l10n.assistantCapabilitiesRagLabel,
              icon: SemanticIcons.assistantKnowledge,
              enabled: capabilities.ragEnabled,
            ),
            const SizedBox(height: Spacing.lg),
            // 说明「列表是全局可用，不等于每轮都提供」——否则面板显示全部可用，
            // 而助手自述「本轮没有可用的记录类工具」时两者互相矛盾（真机反馈，
            // 见 docs/TODO.md「2026-10-04 助手能力口径」）。
            Text(
              l10n.assistantCapabilitiesPerTurnNote,
              style: typography.body.xs.copyWith(
                color: SemanticColor.neutral.solid(context),
              ),
            ),
            const SizedBox(height: Spacing.sm),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (capabilities.deploymentNotices.isNotEmpty) ...[
                      _SectionHeader(
                        title: l10n.assistantCapabilitiesDeploymentNoticesTitle,
                      ),
                      const SizedBox(height: Spacing.sm),
                      for (final notice in capabilities.deploymentNotices)
                        Padding(
                          padding: const EdgeInsets.only(bottom: Spacing.sm),
                          child: Text(
                            assistantDeploymentNoticeText(l10n, notice),
                            style: typography.body.sm.copyWith(
                              color: SemanticColor.neutral.solid(context),
                            ),
                          ),
                        ),
                      const SizedBox(height: Spacing.md),
                    ],
                    _SectionHeader(
                      title: l10n.assistantCapabilitiesToolsTitle,
                      trailing: l10n.assistantCapabilitiesToolsCount(
                        capabilities.enabledToolCount,
                        tools.length,
                      ),
                    ),
                    const SizedBox(height: Spacing.sm),
                    for (final tool in tools) _ToolRow(tool: tool),
                    const SizedBox(height: Spacing.lg),
                    _SectionHeader(
                      title: l10n.assistantCapabilitiesConnectorsTitle,
                      actionLabel:
                          l10n.assistantCapabilitiesManageConnectorsAction,
                      onAction: () =>
                          _openSettings(context, Routes.settingsConnectors),
                    ),
                    const SizedBox(height: Spacing.sm),
                    for (final server in externalServers)
                      _ConnectorBlock(server: server),
                    const SizedBox(height: Spacing.lg),
                    _SectionHeader(
                      title: l10n.assistantCapabilitiesSkillsTitle,
                      actionLabel: l10n.assistantCapabilitiesManageSkillsAction,
                      onAction: () =>
                          _openSettings(context, Routes.settingsSkills),
                    ),
                    const SizedBox(height: Spacing.sm),
                    for (final skill in skills) _SkillRow(skill: skill),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

void _openSettings(BuildContext context, String location) {
  final router = GoRouter.of(context);
  Navigator.of(context).pop();
  unawaited(router.push(location));
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    this.trailing,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? trailing;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final typography = context.theme.typography;
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: typography.body.md.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        if (trailing != null)
          Text(
            trailing!,
            style: typography.body.xs.copyWith(
              color: SemanticColor.neutral.solid(context),
            ),
          ),
        if (actionLabel != null && onAction != null)
          FButton(
            variant: FButtonVariant.ghost,
            onPress: onAction,
            child: Text(actionLabel!),
          ),
      ],
    );
  }
}

/// One summary line: label + 已启用 / 已关闭 value. Leading icon is the
/// AI-semantic glyph ([SemanticIcons]) so the summary reads as
/// capability-specific; the trailing status stays a plain check/lock.
class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.icon,
    required this.enabled,
  });

  final String label;
  final IconData icon;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final value = enabled
        ? l10n.assistantCapabilitiesEnabledValue
        : l10n.assistantCapabilitiesDisabledValue;
    final typography = context.theme.typography;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Spacing.xs),
      child: Row(
        children: [
          Icon(icon, size: 14),
          const SizedBox(width: Spacing.sm),
          Expanded(child: Text(label, style: typography.body.sm)),
          Text(
            value,
            style: typography.body.xs.copyWith(
              color: enabled
                  ? SemanticColor.primary.solid(context)
                  : SemanticColor.neutral.solid(context),
            ),
          ),
        ],
      ),
    );
  }
}

/// One tool row: localized name + status (可用 / disabledReason 翻译).
class _ToolRow extends StatelessWidget {
  const _ToolRow({required this.tool});

  final AssistantToolCapability tool;

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.colors;
    final l10n = AppLocalizations.of(context)!;
    final name = localizeToolName(tool.id, context);
    final status = assistantToolStatusText(l10n, tool);
    final typography = context.theme.typography;

    return Padding(
      padding: const EdgeInsets.only(bottom: Spacing.sm),
      child: DecoratedBox(
        key: Key('assistant-capability-tool-${tool.id}'),
        decoration: BoxDecoration(
          color: colors.secondary,
          borderRadius: context.theme.style.borderRadius.sm,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Spacing.md,
            vertical: Spacing.md,
          ),
          child: Row(
            children: [
              // 工具行前缀用「工具调用」语义图标,状态(可用/原因)在
              // 右侧文本表达;不再用 check/lock 重复状态符号。
              Icon(
                SemanticIcons.assistantToolCalling,
                size: 14,
                color: tool.enabled
                    ? SemanticColor.primary.solid(context)
                    : SemanticColor.neutral.solid(context),
              ),
              const SizedBox(width: Spacing.sm),
              Expanded(
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: typography.body.xs,
                ),
              ),
              const SizedBox(width: Spacing.sm),
              Flexible(
                child: FTooltip(
                  tipBuilder: (_, _) => Text(status),
                  child: Text(
                    status,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: typography.body.xs2.copyWith(
                      color: tool.enabled
                          ? SemanticColor.primary.solid(context)
                          : SemanticColor.neutral.solid(context),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Connector block: header with status + tool count, then nested tool rows.
class _ConnectorBlock extends StatelessWidget {
  const _ConnectorBlock({required this.server});

  final AssistantExternalServer server;

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.colors;
    final l10n = AppLocalizations.of(context)!;
    final typography = context.theme.typography;
    final status = assistantExternalServerStatusText(l10n, server.status);
    final ready = server.isReady;

    return Padding(
      padding: const EdgeInsets.only(bottom: Spacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DecoratedBox(
            key: Key('assistant-capability-connector-${server.slug}'),
            decoration: BoxDecoration(
              color: colors.secondary,
              borderRadius: context.theme.style.borderRadius.sm,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: Spacing.md,
                vertical: Spacing.md,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        SemanticIcons.assistantKnowledge,
                        size: 14,
                        color: ready
                            ? SemanticColor.primary.solid(context)
                            : SemanticColor.neutral.solid(context),
                      ),
                      const SizedBox(width: Spacing.sm),
                      Expanded(
                        child: Text(
                          server.displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: typography.body.xs.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: Spacing.sm),
                      Text(
                        l10n.assistantCapabilitiesConnectorToolsCount(
                          server.toolCount,
                        ),
                        style: typography.body.xs2.copyWith(
                          color: SemanticColor.neutral.solid(context),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: Spacing.xs),
                  FTooltip(
                    tipBuilder: (_, _) => Text(status),
                    child: Text(
                      status,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: typography.body.xs2.copyWith(
                        color: ready
                            ? SemanticColor.primary.solid(context)
                            : SemanticColor.neutral.solid(context),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (server.tools.isNotEmpty) ...[
            const SizedBox(height: Spacing.sm),
            Padding(
              padding: const EdgeInsets.only(left: Spacing.md),
              child: Column(
                children: [
                  for (final tool in server.tools)
                    _ExternalToolRow(server: server, tool: tool),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ExternalToolRow extends StatelessWidget {
  const _ExternalToolRow({required this.server, required this.tool});

  final AssistantExternalServer server;
  final AssistantExternalServerTool tool;

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.colors;
    final l10n = AppLocalizations.of(context)!;
    final typography = context.theme.typography;
    final status = assistantExternalServerToolStatusText(
      l10n,
      serverStatus: server.status,
      toolEnabled: tool.enabled,
    );
    final active = server.isReady && tool.enabled;

    return Padding(
      padding: const EdgeInsets.only(bottom: Spacing.sm),
      child: DecoratedBox(
        key: Key(
          'assistant-capability-connector-tool-${server.slug}-${tool.name}',
        ),
        decoration: BoxDecoration(
          color: colors.secondary,
          borderRadius: context.theme.style.borderRadius.sm,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Spacing.md,
            vertical: Spacing.md,
          ),
          child: Row(
            children: [
              Icon(
                SemanticIcons.assistantToolCalling,
                size: 14,
                color: active
                    ? SemanticColor.primary.solid(context)
                    : SemanticColor.neutral.solid(context),
              ),
              const SizedBox(width: Spacing.sm),
              Expanded(
                child: Text(
                  tool.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: typography.body.xs,
                ),
              ),
              const SizedBox(width: Spacing.sm),
              Flexible(
                child: FTooltip(
                  tipBuilder: (_, _) => Text(status),
                  child: Text(
                    status,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: typography.body.xs2.copyWith(
                      color: active
                          ? SemanticColor.primary.solid(context)
                          : SemanticColor.neutral.solid(context),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SkillRow extends StatelessWidget {
  const _SkillRow({required this.skill});

  final AssistantSkillCapability skill;

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.colors;
    final l10n = AppLocalizations.of(context)!;
    final typography = context.theme.typography;
    final status = skill.enabled
        ? l10n.assistantCapabilitiesEnabledValue
        : l10n.assistantCapabilitiesDisabledValue;

    return Padding(
      padding: const EdgeInsets.only(bottom: Spacing.sm),
      child: DecoratedBox(
        key: Key('assistant-capability-skill-${skill.slug}'),
        decoration: BoxDecoration(
          color: colors.secondary,
          borderRadius: context.theme.style.borderRadius.sm,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Spacing.md,
            vertical: Spacing.md,
          ),
          child: Row(
            children: [
              Icon(
                SemanticIcons.assistantEntry,
                size: 14,
                color: skill.enabled
                    ? SemanticColor.primary.solid(context)
                    : SemanticColor.neutral.solid(context),
              ),
              const SizedBox(width: Spacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      skill.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: typography.body.xs,
                    ),
                    if (skill.description.trim().isNotEmpty) ...[
                      const SizedBox(height: Spacing.xs),
                      Text(
                        skill.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: typography.body.xs2.copyWith(
                          color: SemanticColor.neutral.solid(context),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: Spacing.sm),
              Text(
                status,
                style: typography.body.xs2.copyWith(
                  color: skill.enabled
                      ? SemanticColor.primary.solid(context)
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
