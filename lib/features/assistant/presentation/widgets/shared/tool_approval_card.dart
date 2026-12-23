import 'package:forui/forui.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/core/l10n/context_l10n.dart';
import 'package:luminous/features/assistant/domain/entities/models.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// In-chat confirmation for a runner/connector tool (Apple HIG: keep people in
/// control before irreversible AI actions; button titles are short verbs).
class AssistantToolApprovalCard extends StatelessWidget {
  const AssistantToolApprovalCard({
    super.key,
    required this.messageId,
    required this.approval,
    required this.onDecide,
  });

  final String messageId;
  final AssistantToolApproval approval;
  final Future<void> Function({
    required String messageId,
    required String approvalId,
    required AssistantToolApprovalDecision decision,
  })?
  onDecide;

  @override
  Widget build(BuildContext context) {
    final typography = context.theme.typography;
    final l10n = context.l10n;
    final busy = onDecide == null || !approval.isActionable;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.theme.colors.background,
        borderRadius: context.theme.style.borderRadius.md,
        border: Border.all(color: SemanticColor.neutral.border(context)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(Spacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  SemanticIcons.statusWarning,
                  size: 18,
                  color: SemanticColor.primary.solid(context),
                ),
                const SizedBox(width: Spacing.sm),
                Expanded(
                  child: Text(
                    l10n.assistantToolApprovalTitle,
                    style: typography.body.lg.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  _stateLabel(l10n, approval.executionState),
                  style: typography.body.sm.copyWith(
                    color: _stateColor(context, approval.executionState),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: Spacing.sm),
            Text(approval.summary, style: typography.body.md),
            const SizedBox(height: Spacing.md),
            Wrap(
              spacing: Spacing.sm,
              runSpacing: Spacing.sm,
              children: [
                FButton(
                  key: Key(
                    'assistant-tool-approval-once-${approval.approvalId}',
                  ),
                  onPress: busy
                      ? null
                      : () => onDecide!(
                          messageId: messageId,
                          approvalId: approval.approvalId,
                          decision: AssistantToolApprovalDecision.allowOnce,
                        ),
                  child: Text(l10n.assistantToolApprovalAllowOnceAction),
                ),
                FButton(
                  key: Key(
                    'assistant-tool-approval-always-${approval.approvalId}',
                  ),
                  variant: FButtonVariant.outline,
                  onPress: busy
                      ? null
                      : () => onDecide!(
                          messageId: messageId,
                          approvalId: approval.approvalId,
                          decision: AssistantToolApprovalDecision.allowAlways,
                        ),
                  child: Text(l10n.assistantToolApprovalAllowAlwaysAction),
                ),
                FButton(
                  key: Key(
                    'assistant-tool-approval-deny-${approval.approvalId}',
                  ),
                  variant: FButtonVariant.ghost,
                  onPress: busy
                      ? null
                      : () => onDecide!(
                          messageId: messageId,
                          approvalId: approval.approvalId,
                          decision: AssistantToolApprovalDecision.deny,
                        ),
                  child: Text(l10n.assistantToolApprovalDenyAction),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static String _stateLabel(
    AppLocalizations l10n,
    AssistantToolApprovalExecutionState state,
  ) {
    return switch (state) {
      AssistantToolApprovalExecutionState.pending =>
        l10n.assistantToolApprovalPendingState,
      AssistantToolApprovalExecutionState.allowed =>
        l10n.assistantToolApprovalAllowedState,
      AssistantToolApprovalExecutionState.denied =>
        l10n.assistantToolApprovalDeniedState,
      AssistantToolApprovalExecutionState.failed =>
        l10n.assistantProposalFailedState,
    };
  }

  static Color _stateColor(
    BuildContext context,
    AssistantToolApprovalExecutionState state,
  ) {
    return switch (state) {
      AssistantToolApprovalExecutionState.pending =>
        SemanticColor.primary.solid(context),
      AssistantToolApprovalExecutionState.allowed =>
        SemanticColor.primary.solid(context),
      AssistantToolApprovalExecutionState.denied =>
        SemanticColor.destructive.solid(context),
      AssistantToolApprovalExecutionState.failed =>
        SemanticColor.destructive.solid(context),
    };
  }
}
