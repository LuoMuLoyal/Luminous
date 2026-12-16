import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/core/errors/user_message.dart';
import 'package:luminous/core/feedback/toast.dart';
import 'package:luminous/core/router/app_routes.dart';
import 'package:luminous/core/widgets/common/control/settings/label.dart';
import 'package:luminous/core/widgets/common/control/settings/tile_group.dart';
import 'package:luminous/core/widgets/common/dialog/dialog_shell.dart';
import 'package:luminous/core/widgets/common/feedback/skeleton.dart';
import 'package:luminous/core/widgets/common/feedback/state_message.dart';
import 'package:luminous/core/widgets/layout/page_scaffold.dart';
import 'package:luminous/core/widgets/layout/responsive_content_frame.dart';
import 'package:luminous/features/models/application/use_cases/model_selection.dart';
import 'package:luminous/features/models/domain/entities/models.dart';
import 'package:luminous/features/models/presentation/providers/models.dart';
import 'package:luminous/features/models/presentation/widgets/model_labels.dart';
import 'package:luminous/features/settings/presentation/utils/page_padding.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Settings → AI → Models: providers, configured models, and the assistant
/// model / reasoning-effort selection.
class ModelsSettingsPage extends ConsumerWidget {
  const ModelsSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final async = ref.watch(modelsControllerProvider);

    return PageScaffold(
      title: l10n.modelsTitle,
      actions: [
        FButton(
          key: const Key('models-add-provider'),
          mainAxisSize: MainAxisSize.min,
          variant: FButtonVariant.ghost,
          onPress: () => unawaited(context.push(Routes.settingsModelsAdd)),
          child: Text(l10n.modelsAddShortAction),
        ),
      ],
      child: async.when(
        loading: () => const StateSkeletonView(
          blocks: <StateSkeletonBlock>[
            StateSkeletonBlock(height: 72),
            StateSkeletonBlock(height: 120),
            StateSkeletonBlock(height: 120),
          ],
        ),
        error: (error, _) => StateErrorView(
          title: l10n.modelsTitle,
          description: userMessageFromError(
            error,
            fallback: l10n.modelsEmptyDescription,
            l10n: l10n,
          ),
          icon: SemanticIcons.statusWarning,
          tone: StateTone.danger,
          actionLabel: l10n.commonRetry,
          onAction: () => ref.invalidate(modelsControllerProvider),
        ),
        data: (state) => _ModelsBody(state: state),
      ),
    );
  }
}

class _ModelsBody extends ConsumerWidget {
  const _ModelsBody({required this.state});

  final ModelsState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final selection = state.selection;
    final selectedModel = state.modelFor(selection.modelId);
    final efforts = availableEffortsFor(selectedModel);

    return SingleChildScrollView(
      child: ResponsiveContentFrame(
        child: Padding(
          padding: EdgeInsets.symmetric(
            vertical: settingsPageVerticalPadding(context),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionLabel(label: l10n.modelsSelectionSectionTitle),
              FTileGroup(
                style: settingsTileGroup(context.theme),
                children: [
                  FTile(
                    key: const Key('models-selection-default'),
                    title: Text(
                      selection.isDeploymentDefault
                          ? l10n.modelsSelectionDeploymentDefault
                          : (selectedModel?.displayName ??
                                l10n.modelsChatUnavailable),
                    ),
                    subtitle: Text(
                      selection.isDeploymentDefault
                          ? l10n.modelsSelectionDeploymentDefaultSubtitle
                          : '${l10n.modelsChatThinkingLabel(reasoningEffortLabel(l10n, selection.reasoningEffort))} · ${selectedModel?.wireModelId ?? selection.modelId}',
                    ),
                    prefix: selection.isDeploymentDefault
                        ? Icon(
                            FLucideIcons.check,
                            color: SemanticColor.primary.solid(context),
                          )
                        : null,
                    onPress: selection.isDeploymentDefault
                        ? null
                        : () => _run(
                            context,
                            () => ref
                                .read(modelsControllerProvider.notifier)
                                .select(modelId: null, reasoningEffort: null),
                          ),
                  ),
                ],
              ),
              if (selectedModel != null &&
                  selectedModel.thinking.supported) ...[
                const SizedBox(height: Spacing.lg),
                SectionLabel(label: l10n.modelsThinkingLabel),
                Wrap(
                  spacing: Spacing.sm,
                  runSpacing: Spacing.sm,
                  children: [
                    FButton(
                      key: const Key('models-effort-default'),
                      mainAxisSize: MainAxisSize.min,
                      variant: selection.reasoningEffort == null
                          ? FButtonVariant.primary
                          : FButtonVariant.outline,
                      onPress: () => _run(
                        context,
                        () => ref
                            .read(modelsControllerProvider.notifier)
                            .select(
                              modelId: selectedModel.id,
                              reasoningEffort: null,
                            ),
                      ),
                      prefix: selection.reasoningEffort == null
                          ? const Icon(FLucideIcons.check, size: 14)
                          : null,
                      child: Text(l10n.modelsThinkingDefault),
                    ),
                    for (final effort in efforts)
                      FButton(
                        key: Key('models-effort-$effort'),
                        mainAxisSize: MainAxisSize.min,
                        variant: selection.reasoningEffort == effort
                            ? FButtonVariant.primary
                            : FButtonVariant.outline,
                        onPress: () => _run(
                          context,
                          () => ref
                              .read(modelsControllerProvider.notifier)
                              .select(
                                modelId: selectedModel.id,
                                reasoningEffort: effort,
                              ),
                        ),
                        prefix: selection.reasoningEffort == effort
                            ? const Icon(FLucideIcons.check, size: 14)
                            : null,
                        child: Text(reasoningEffortLabel(l10n, effort)),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: Spacing.xl),
              if (state.providers.isEmpty)
                StateMessageView(
                  title: l10n.modelsEmptyTitle,
                  description: l10n.modelsEmptyDescription,
                  icon: SemanticIcons.assistantKnowledge,
                  actionLabel: l10n.modelsAddAction,
                  onAction: () =>
                      unawaited(context.push(Routes.settingsModelsAdd)),
                )
              else
                for (final provider in state.providers)
                  _ProviderSection(
                    provider: provider,
                    models: state.modelsFor(provider.id),
                    selectedModelId: selection.modelId,
                    selectedEffort: selection.reasoningEffort,
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProviderSection extends ConsumerWidget {
  const _ProviderSection({
    required this.provider,
    required this.models,
    required this.selectedModelId,
    required this.selectedEffort,
  });

  final AssistantModelProvider provider;
  final List<AssistantModel> models;
  final String? selectedModelId;
  final String? selectedEffort;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final connection = provider.primaryConnection;
    final statusLabel = connection == null
        ? l10n.modelsNoConnection
        : connectionStatusLabel(l10n, connection.status);

    return Padding(
      padding: const EdgeInsets.only(bottom: Spacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      provider.displayName,
                      key: Key('models-provider-${provider.id}'),
                      style: context.theme.typography.body.sm.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: Spacing.xs),
                    Text(
                      [
                        if (provider.baseUrl != null) provider.baseUrl!,
                        statusLabel,
                      ].join(' · '),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.theme.typography.body.xs.copyWith(
                        color: SemanticColor.neutral.solid(context),
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                key: Key('models-provider-menu-${provider.id}'),
                tooltip: l10n.modelsProviderMoreAction,
                icon: const Icon(FLucideIcons.ellipsis),
                onSelected: (action) => unawaited(
                  action == 'test'
                      ? _testProvider(context, ref)
                      : _deleteProvider(context, ref),
                ),
                itemBuilder: (_) => <PopupMenuEntry<String>>[
                  PopupMenuItem<String>(
                    value: 'test',
                    child: Text(l10n.modelsProviderTestAction),
                  ),
                  PopupMenuItem<String>(
                    value: 'delete',
                    child: Text(l10n.modelsProviderDeleteAction),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: Spacing.xs),
          if (models.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: Spacing.sm),
              child: Text(
                l10n.modelsEmptyDescription,
                style: context.theme.typography.body.xs.copyWith(
                  color: SemanticColor.neutral.solid(context),
                ),
              ),
            )
          else
            FTileGroup(
              style: settingsTileGroup(context.theme),
              children: [
                for (final model in models)
                  FTile(
                    key: Key('models-model-${model.id}'),
                    title: Text(model.displayName),
                    subtitle: Text(
                      [
                        model.wireModelId,
                        modelCapabilitySummary(l10n, model.capabilities),
                      ].join(' · '),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    prefix: model.id == selectedModelId
                        ? Icon(
                            FLucideIcons.check,
                            color: SemanticColor.primary.solid(context),
                          )
                        : null,
                    onPress: () => _selectModel(context, ref, model),
                    suffix: PopupMenuButton<String>(
                      key: Key('models-model-menu-${model.id}'),
                      tooltip: l10n.modelsModelTestAction,
                      icon: const Icon(FLucideIcons.ellipsis),
                      onSelected: (action) => unawaited(
                        action == 'test'
                            ? _testModel(context, ref, model)
                            : _deleteModel(context, ref, model),
                      ),
                      itemBuilder: (_) => <PopupMenuEntry<String>>[
                        PopupMenuItem<String>(
                          value: 'test',
                          child: Text(l10n.modelsModelTestAction),
                        ),
                        PopupMenuItem<String>(
                          value: 'delete',
                          child: Text(l10n.modelsModelDeleteAction),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Future<void> _selectModel(
    BuildContext context,
    WidgetRef ref,
    AssistantModel model,
  ) async {
    final effort = resolveEffortAfterModelChange(
      model: model,
      previousEffort: selectedEffort,
    );
    await _run(
      context,
      () => ref
          .read(modelsControllerProvider.notifier)
          .select(modelId: model.id, reasoningEffort: effort),
    );
  }

  Future<void> _testProvider(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    try {
      final result = await ref
          .read(modelsControllerProvider.notifier)
          .testProvider(provider.id);
      if (!context.mounted) return;
      await Toast.show(
        context,
        result.ok
            ? l10n.modelsProviderTestOk
            : l10n.modelsProviderTestFailed(
                modelProbeFailureLabel(l10n, result.classification),
              ),
      );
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

  Future<void> _deleteProvider(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showAppDialog<bool>(
      context: context,
      maxWidth: 420,
      builder: (dialogContext) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.modelsProviderDeleteConfirmTitle,
            style: dialogContext.theme.typography.body.lg.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: Spacing.sm),
          Text(
            l10n.modelsProviderDeleteConfirmDescription,
            style: dialogContext.theme.typography.body.sm,
          ),
          const SizedBox(height: Spacing.lg),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: Spacing.sm,
            runSpacing: Spacing.xs,
            children: [
              FButton(
                mainAxisSize: MainAxisSize.min,
                variant: FButtonVariant.ghost,
                onPress: () => Navigator.of(dialogContext).pop(false),
                child: Text(l10n.commonCancel),
              ),
              FButton(
                mainAxisSize: MainAxisSize.min,
                variant: FButtonVariant.destructive,
                onPress: () => Navigator.of(dialogContext).pop(true),
                child: Text(l10n.modelsProviderDeleteAction),
              ),
            ],
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    try {
      await ref
          .read(modelsControllerProvider.notifier)
          .deleteProvider(provider.id);
      if (!context.mounted) return;
      await Toast.show(context, l10n.modelsProviderDeleted);
    } catch (error) {
      if (!context.mounted) return;
      await Toast.show(
        context,
        userMessageFromError(
          error,
          fallback: l10n.modelsProviderDeleteBlocked,
          l10n: l10n,
        ),
      );
    }
  }

  Future<void> _testModel(
    BuildContext context,
    WidgetRef ref,
    AssistantModel model,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    try {
      final result = await ref
          .read(modelsControllerProvider.notifier)
          .testModel(model.id);
      if (!context.mounted) return;
      await Toast.show(
        context,
        result.ok
            ? l10n.modelsModelTestOk(result.latencyMs)
            : l10n.modelsModelTestFailed(
                modelProbeFailureLabel(l10n, result.classification),
              ),
      );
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

  Future<void> _deleteModel(
    BuildContext context,
    WidgetRef ref,
    AssistantModel model,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showAppDialog<bool>(
      context: context,
      maxWidth: 420,
      builder: (dialogContext) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.modelsModelDeleteConfirmTitle,
            style: dialogContext.theme.typography.body.lg.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: Spacing.sm),
          Text(
            l10n.modelsModelDeleteConfirmDescription,
            style: dialogContext.theme.typography.body.sm,
          ),
          const SizedBox(height: Spacing.lg),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: Spacing.sm,
            runSpacing: Spacing.xs,
            children: [
              FButton(
                mainAxisSize: MainAxisSize.min,
                variant: FButtonVariant.ghost,
                onPress: () => Navigator.of(dialogContext).pop(false),
                child: Text(l10n.commonCancel),
              ),
              FButton(
                mainAxisSize: MainAxisSize.min,
                variant: FButtonVariant.destructive,
                onPress: () => Navigator.of(dialogContext).pop(true),
                child: Text(l10n.modelsModelDeleteAction),
              ),
            ],
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    try {
      await ref.read(modelsControllerProvider.notifier).deleteModel(model.id);
    } catch (error) {
      if (!context.mounted) return;
      await Toast.show(
        context,
        userMessageFromError(
          error,
          fallback: l10n.modelsModelDeleteBlocked,
          l10n: l10n,
        ),
      );
    }
  }
}

Future<void> _run(BuildContext context, Future<void> Function() action) async {
  final l10n = AppLocalizations.of(context)!;
  try {
    await action();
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
