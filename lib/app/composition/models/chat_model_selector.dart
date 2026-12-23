import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/core/errors/user_message.dart';
import 'package:luminous/core/feedback/toast.dart';
import 'package:luminous/core/l10n/context_l10n.dart';
import 'package:luminous/core/router/app_routes.dart';
import 'package:luminous/core/widgets/common/control/settings/tile_group.dart';
import 'package:luminous/core/widgets/common/hit_target.dart';
import 'package:luminous/features/assistant/presentation/providers/conversation.dart';
import 'package:luminous/features/models/application/use_cases/model_selection.dart';
import 'package:luminous/features/models/domain/entities/models.dart';
import 'package:luminous/features/models/presentation/providers/models.dart';
import 'package:luminous/features/models/presentation/widgets/model_labels.dart';
import 'package:luminous/l10n/app_localizations.dart';

/// Compact model + effort selector shown in the chat composer toolbar.
///
/// Reads the single shared selection from the models feature (no duplicate
/// state in the assistant feature). While the menu is expanded the options
/// render inline above the composer.
class AssistantModelSelectorPill extends ConsumerWidget {
  const AssistantModelSelectorPill({
    super.key,
    required this.expanded,
    required this.onToggle,
  });

  final bool expanded;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final modelsAsync = ref.watch(modelsControllerProvider);
    final capabilities = ref.watch(
      assistantControllerProvider.select((state) => state.capabilities),
    );
    final state = modelsAsync.value;
    final selection =
        state?.selection ?? AssistantModelSelection.deploymentDefault;
    final model = state?.modelFor(selection.modelId);
    final name = selection.isDeploymentDefault
        ? l10n.modelsChatHeaderDeploymentDefault
        : (model?.displayName ?? l10n.modelsChatUnavailable);
    final effort = reasoningEffortLabel(l10n, selection.reasoningEffort);
    final unavailable =
        capabilities != null && !capabilities.chatModelConfigured;
    final label = '$name · $effort';

    return Semantics(
      button: true,
      expanded: expanded,
      label: l10n.modelsChatSelectorLabel(label),
      child: HitTarget(
        child: GestureDetector(
          key: const Key('assistant-model-pill'),
          behavior: HitTestBehavior.opaque,
          onTap: state == null ? null : onToggle,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: Spacing.md,
              vertical: Spacing.xs,
            ),
            decoration: BoxDecoration(
              color: context.theme.colors.secondary,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: unavailable
                    ? SemanticColor.warning.solid(context)
                    : context.theme.colors.border,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  unavailable
                      ? SemanticIcons.statusWarning
                      : SemanticIcons.assistantModel,
                  size: 12,
                  color: unavailable
                      ? SemanticColor.warning.solid(context)
                      : (expanded
                            ? context.theme.colors.primary
                            : SemanticColor.neutral.solid(context)),
                ),
                const SizedBox(width: Spacing.xs),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.theme.typography.body.xs.copyWith(
                      color: unavailable
                          ? SemanticColor.warning.solid(context)
                          : SemanticColor.neutral.solid(context),
                    ),
                  ),
                ),
                const SizedBox(width: Spacing.xs),
                Icon(
                  SemanticIcons.assistantModelPicker,
                  size: 14,
                  color: unavailable
                      ? SemanticColor.warning.solid(context)
                      : SemanticColor.neutral.solid(context),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Inline model and reasoning-effort picker rendered above the composer.
class AssistantModelOptions extends ConsumerWidget {
  const AssistantModelOptions({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final l10nTheme = context.theme;
    final async = ref.watch(modelsControllerProvider);
    final capabilities = ref.watch(
      assistantControllerProvider.select((state) => state.capabilities),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: Spacing.sm),
      child: Container(
        constraints: const BoxConstraints(maxHeight: 300),
        decoration: BoxDecoration(
          color: l10nTheme.colors.background,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: l10nTheme.colors.border),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(Spacing.sm),
          child: async.when(
            loading: () => Padding(
              padding: const EdgeInsets.all(Spacing.md),
              child: Text(
                l10n.modelsChatLoading,
                style: l10nTheme.typography.body.xs,
              ),
            ),
            error: (error, _) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  userMessageFromError(
                    error,
                    fallback: l10n.modelsEmptyDescription,
                    l10n: l10n,
                  ),
                  style: l10nTheme.typography.body.xs,
                ),
                const SizedBox(height: Spacing.sm),
                _SettingsLink(l10n: l10n),
              ],
            ),
            data: (state) {
              final selection = state.selection;
              final selectedModel = state.modelFor(selection.modelId);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (capabilities != null &&
                      !capabilities.chatModelConfigured &&
                      capabilities.model != null)
                    Padding(
                      padding: const EdgeInsets.all(Spacing.sm),
                      child: Text(
                        l10n.modelsChatUnavailableHint,
                        style: l10nTheme.typography.body.xs.copyWith(
                          color: SemanticColor.warning.solid(context),
                        ),
                      ),
                    ),
                  FTileGroup(
                    style: settingsTileGroup(l10nTheme),
                    children: [
                      FTile(
                        key: const Key('assistant-model-default'),
                        title: Text(l10n.modelsChatHeaderDeploymentDefault),
                        subtitle: Text(
                          l10n.modelsSelectionDeploymentDefaultSubtitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        prefix: selection.isDeploymentDefault
                            ? Icon(
                                FLucideIcons.check,
                                size: 16,
                                color: SemanticColor.primary.solid(context),
                              )
                            : null,
                        onPress: selection.isDeploymentDefault
                            ? null
                            : () => unawaited(
                                _apply(
                                  context,
                                  ref,
                                  modelId: null,
                                  effort: null,
                                ),
                              ),
                      ),
                    ],
                  ),
                  for (final provider in state.providers) ...[
                    const SizedBox(height: Spacing.sm),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: Spacing.sm,
                        vertical: Spacing.xs,
                      ),
                      child: Text(
                        provider.displayName,
                        style: l10nTheme.typography.body.xs.copyWith(
                          fontWeight: FontWeight.w700,
                          color: SemanticColor.neutral.solid(context),
                        ),
                      ),
                    ),
                    if (state.modelsFor(provider.id).isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: Spacing.sm,
                          vertical: Spacing.xs,
                        ),
                        child: Text(
                          l10n.modelsChatNoModels,
                          style: l10nTheme.typography.body.xs,
                        ),
                      )
                    else
                      FTileGroup(
                        style: settingsTileGroup(l10nTheme),
                        children: [
                          for (final model in state.modelsFor(provider.id))
                            FTile(
                              key: Key('assistant-model-option-${model.id}'),
                              title: Text(model.displayName),
                              subtitle: Text(
                                [
                                  model.wireModelId,
                                  modelCapabilitySummary(
                                    l10n,
                                    model.capabilities,
                                  ),
                                ].join(' · '),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              prefix: model.id == selection.modelId
                                  ? Icon(
                                      FLucideIcons.check,
                                      size: 16,
                                      color: SemanticColor.primary.solid(
                                        context,
                                      ),
                                    )
                                  : null,
                              onPress: () => unawaited(
                                _apply(
                                  context,
                                  ref,
                                  modelId: model.id,
                                  effort: resolveEffortAfterModelChange(
                                    model: model,
                                    previousEffort: selection.reasoningEffort,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                  ],
                  if (selectedModel != null &&
                      selectedModel.thinking.supported) ...[
                    const SizedBox(height: Spacing.sm),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: Spacing.sm,
                        vertical: Spacing.xs,
                      ),
                      child: Text(
                        l10n.modelsThinkingLabel,
                        style: l10nTheme.typography.body.xs.copyWith(
                          fontWeight: FontWeight.w700,
                          color: SemanticColor.neutral.solid(context),
                        ),
                      ),
                    ),
                    Wrap(
                      spacing: Spacing.xs,
                      runSpacing: Spacing.xs,
                      children: [
                        FButton(
                          key: const Key('assistant-effort-default'),
                          mainAxisSize: MainAxisSize.min,
                          variant: selection.reasoningEffort == null
                              ? FButtonVariant.primary
                              : FButtonVariant.outline,
                          onPress: () => unawaited(
                            _apply(
                              context,
                              ref,
                              modelId: selectedModel.id,
                              effort: null,
                            ),
                          ),
                          prefix: selection.reasoningEffort == null
                              ? const Icon(FLucideIcons.check, size: 14)
                              : null,
                          child: Text(l10n.modelsThinkingDefault),
                        ),
                        for (final effort in selectedModel.thinking.efforts)
                          FButton(
                            key: Key('assistant-effort-$effort'),
                            mainAxisSize: MainAxisSize.min,
                            variant: selection.reasoningEffort == effort
                                ? FButtonVariant.primary
                                : FButtonVariant.outline,
                            onPress: () => unawaited(
                              _apply(
                                context,
                                ref,
                                modelId: selectedModel.id,
                                effort: effort,
                              ),
                            ),
                            prefix: selection.reasoningEffort == effort
                                ? const Icon(FLucideIcons.check, size: 14)
                                : null,
                            child: Text(reasoningEffortLabel(l10n, effort)),
                          ),
                      ],
                    ),
                    const SizedBox(height: Spacing.xs),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: Spacing.sm,
                      ),
                      child: Text(
                        l10n.modelsChatNextTurnHint,
                        style: l10nTheme.typography.body.xs.copyWith(
                          color: SemanticColor.neutral.solid(context),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: Spacing.sm),
                  _SettingsLink(l10n: l10n),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _apply(
    BuildContext context,
    WidgetRef ref, {
    required String? modelId,
    required String? effort,
  }) async {
    final l10n = context.l10n;
    try {
      await ref
          .read(modelsControllerProvider.notifier)
          .select(modelId: modelId, reasoningEffort: effort);
      // The effective-model gate lives in assistant capabilities; refresh it
      // immediately so the composer unlocks without leaving the chat.
      await ref.read(assistantControllerProvider.notifier).loadCapabilities();
    } catch (error) {
      if (!context.mounted) return;
      await Toast.show(
        context,
        userMessageFromError(
          error,
          fallback: l10n.modelsErrorAuthUnavailable,
          l10n: l10n,
        ),
      );
    }
  }
}

class _SettingsLink extends StatelessWidget {
  const _SettingsLink({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: FButton(
        key: const Key('assistant-model-settings-link'),
        mainAxisSize: MainAxisSize.min,
        variant: FButtonVariant.ghost,
        onPress: () => unawaited(context.push(Routes.settingsModels)),
        child: Text(l10n.modelsChatSettingsAction),
      ),
    );
  }
}
