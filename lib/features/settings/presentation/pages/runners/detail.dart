import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/core/errors/user_message.dart';
import 'package:luminous/core/feedback/toast.dart';
import 'package:luminous/core/widgets/common/control/settings/label.dart';
import 'package:luminous/core/widgets/common/control/settings/tile_group.dart';
import 'package:luminous/core/widgets/common/dialog/dialog_shell.dart';
import 'package:luminous/core/widgets/common/feedback/skeleton.dart';
import 'package:luminous/core/widgets/common/feedback/state_message.dart';
import 'package:luminous/core/widgets/layout/page_scaffold.dart';
import 'package:luminous/core/widgets/layout/responsive_content_frame.dart';
import 'package:luminous/features/settings/domain/entities/runner.dart';
import 'package:luminous/features/settings/presentation/providers/data_access.dart';
import 'package:luminous/features/settings/presentation/providers/runners/detail.dart';
import 'package:luminous/features/settings/presentation/providers/runners/list.dart';
import 'package:luminous/features/settings/presentation/routes.dart';
import 'package:luminous/features/settings/presentation/utils/page_padding.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// One paired runner: status, permission tier, capabilities, workspace browse.
class RunnerDetailPage extends ConsumerWidget {
  const RunnerDetailPage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final runnerAsync = ref.watch(runnerByIdProvider(id));

    return PageScaffold(
      title:
          runnerAsync.asData?.value?.displayName ??
          l10n.settingsRunnersDetailTitle,
      child: runnerAsync.when(
        loading: () => const StateSkeletonView(
          blocks: <StateSkeletonBlock>[
            StateSkeletonBlock(height: 64),
            StateSkeletonBlock(height: 64),
            StateSkeletonBlock(height: 64),
          ],
        ),
        error: (error, _) => StateErrorView(
          title: l10n.settingsRunnersLoadErrorTitle,
          description: userMessageFromError(
            error,
            fallback: l10n.settingsRunnersLoadErrorDescription,
            l10n: l10n,
          ),
          icon: SemanticIcons.statusWarning,
          tone: StateTone.danger,
          actionLabel: l10n.commonRetry,
          onAction: () => ref.invalidate(runnerByIdProvider(id)),
        ),
        data: (runner) {
          if (runner == null) {
            return StateMessageView(
              title: l10n.settingsRunnersMissingTitle,
              description: l10n.settingsRunnersMissingDescription,
              icon: SemanticIcons.statusWarning,
            );
          }
          return SingleChildScrollView(
            child: ResponsiveContentFrame(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  vertical: settingsPageVerticalPadding(context),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionLabel(label: l10n.settingsRunnersStatusSection),
                    SizedBox(height: context.titleContentGap),
                    FTileGroup(
                      style: settingsTileGroup(context.theme),
                      children: [
                        FTile(
                          title: Text(l10n.settingsRunnersStatusLabel),
                          details: Text(
                            runner.online
                                ? l10n.settingsRunnersStatusOnline
                                : l10n.settingsRunnersStatusOffline,
                          ),
                        ),
                        FTile(
                          title: Text(l10n.settingsRunnersPlatformLabel),
                          details: Text(runner.platform),
                        ),
                        FTile(
                          title: Text(l10n.settingsRunnersBrowseFilesAction),
                          subtitle: Text(
                            l10n.settingsRunnersBrowseFilesSubtitle,
                          ),
                          suffix: const Icon(SemanticIcons.actionNext),
                          onPress: () => unawaited(
                            SettingsRunnerFilesRoute(id: id).push(context),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: Spacing.xl),
                    SectionLabel(label: l10n.settingsRunnersTierSection),
                    SizedBox(height: context.titleContentGap),
                    FTileGroup(
                      style: settingsTileGroup(context.theme),
                      children: [
                        for (final tier in const [
                          RunnerPermissionTier.ask,
                          RunnerPermissionTier.full,
                          RunnerPermissionTier.restricted,
                        ])
                          FTile(
                            title: Text(_tierTitle(l10n, tier)),
                            subtitle: Text(_tierSubtitle(l10n, tier)),
                            suffix: runner.permissionTier == tier
                                ? Icon(
                                    SemanticIcons.statusDone,
                                    color: SemanticColor.primary.solid(context),
                                  )
                                : null,
                            onPress: runner.permissionTier == tier
                                ? null
                                : () => unawaited(
                                    _patchRunner(
                                      context,
                                      ref,
                                      runner,
                                      permissionTier: tier,
                                    ),
                                  ),
                          ),
                      ],
                    ),
                    const SizedBox(height: Spacing.xl),
                    SectionLabel(
                      label: l10n.settingsRunnersCapabilitiesSection,
                    ),
                    SizedBox(height: context.titleContentGap),
                    FTileGroup(
                      style: settingsTileGroup(context.theme),
                      children: [
                        for (final capability in RunnerCapabilityIds.all)
                          FTile(
                            title: Text(_capabilityLabel(l10n, capability)),
                            subtitle: Text(capability),
                            suffix: FSwitch(
                              value: runner.approvedCapabilities.contains(
                                capability,
                              ),
                              onChange: (value) => unawaited(
                                _toggleCapability(
                                  context,
                                  ref,
                                  runner,
                                  capability,
                                  value,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: Spacing.xl),
                    SectionLabel(label: l10n.settingsRunnersDangerSection),
                    SizedBox(height: context.titleContentGap),
                    FTileGroup(
                      style: settingsTileGroup(context.theme),
                      children: [
                        FTile(
                          title: Text(l10n.settingsRunnersUnpairAction),
                          onPress: () =>
                              unawaited(_confirmUnpair(context, ref, runner)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  static String _tierTitle(AppLocalizations l10n, RunnerPermissionTier tier) {
    return switch (tier) {
      RunnerPermissionTier.full => l10n.settingsRunnersTierFull,
      RunnerPermissionTier.ask => l10n.settingsRunnersTierAsk,
      RunnerPermissionTier.restricted => l10n.settingsRunnersTierRestricted,
      RunnerPermissionTier.unknown => l10n.settingsRunnersTierAsk,
    };
  }

  static String _tierSubtitle(
    AppLocalizations l10n,
    RunnerPermissionTier tier,
  ) {
    return switch (tier) {
      RunnerPermissionTier.full => l10n.settingsRunnersTierFullSubtitle,
      RunnerPermissionTier.ask => l10n.settingsRunnersTierAskSubtitle,
      RunnerPermissionTier.restricted =>
        l10n.settingsRunnersTierRestrictedSubtitle,
      RunnerPermissionTier.unknown => l10n.settingsRunnersTierAskSubtitle,
    };
  }

  static String _capabilityLabel(AppLocalizations l10n, String id) {
    return switch (id) {
      RunnerCapabilityIds.systemRun => l10n.settingsRunnersCapabilitySystemRun,
      RunnerCapabilityIds.systemWhich =>
        l10n.settingsRunnersCapabilitySystemWhich,
      RunnerCapabilityIds.fileFetch => l10n.settingsRunnersCapabilityFileFetch,
      RunnerCapabilityIds.fileWrite => l10n.settingsRunnersCapabilityFileWrite,
      RunnerCapabilityIds.fileStat => l10n.settingsRunnersCapabilityFileStat,
      RunnerCapabilityIds.dirList => l10n.settingsRunnersCapabilityDirList,
      RunnerCapabilityIds.mcpToolsCall =>
        l10n.settingsRunnersCapabilityMcpToolsCall,
      _ => id,
    };
  }
}

Future<void> _patchRunner(
  BuildContext context,
  WidgetRef ref,
  RunnerDevice runner, {
  RunnerPermissionTier? permissionTier,
  List<String>? approvedCapabilities,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final either = await ref
      .read(runnersRepositoryProvider)
      .update(
        runnerId: runner.id,
        permissionTier: permissionTier,
        approvedCapabilities: approvedCapabilities,
      )
      .run();
  if (!context.mounted) return;
  await either.fold(
    (failure) async {
      await Toast.show(
        context,
        userMessageFromError(
          failure,
          fallback: l10n.settingsRunnersUpdateFailedToast,
          l10n: l10n,
        ),
      );
    },
    (_) async {
      ref.invalidate(runnerByIdProvider(runner.id));
      ref.invalidate(runnersListProvider);
    },
  );
}

Future<void> _toggleCapability(
  BuildContext context,
  WidgetRef ref,
  RunnerDevice runner,
  String capability,
  bool enabled,
) async {
  final next = List<String>.from(runner.approvedCapabilities);
  if (enabled) {
    if (!next.contains(capability)) next.add(capability);
  } else {
    next.remove(capability);
  }
  await _patchRunner(context, ref, runner, approvedCapabilities: next);
}

Future<void> _confirmUnpair(
  BuildContext context,
  WidgetRef ref,
  RunnerDevice runner,
) async {
  final l10n = AppLocalizations.of(context)!;
  final confirmed = await showDangerConfirmationDialog(
    context: context,
    title: l10n.settingsRunnersUnpairConfirmTitle,
    message: l10n.settingsRunnersUnpairConfirmMessage,
    confirmLabel: l10n.settingsRunnersUnpairAction,
  );
  if (!confirmed || !context.mounted) return;

  final either = await ref
      .read(runnersRepositoryProvider)
      .delete(runner.id)
      .run();
  if (!context.mounted) return;
  await either.fold(
    (failure) async {
      await Toast.show(
        context,
        userMessageFromError(
          failure,
          fallback: l10n.settingsRunnersUnpairFailedToast,
          l10n: l10n,
        ),
      );
    },
    (_) async {
      ref.invalidate(runnersListProvider);
      await Toast.show(context, l10n.settingsRunnersUnpairSuccessToast);
      if (context.mounted) Navigator.of(context).pop();
    },
  );
}
