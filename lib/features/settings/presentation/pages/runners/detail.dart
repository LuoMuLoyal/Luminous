import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/core/errors/user_message.dart';
import 'package:luminous/core/feedback/toast.dart';
import 'package:luminous/core/providers/channel.dart';
import 'package:luminous/core/widgets/common/dialog/dialog_shell.dart';
import 'package:luminous/core/widgets/common/feedback/skeleton.dart';
import 'package:luminous/core/widgets/common/feedback/state_message.dart';
import 'package:luminous/core/widgets/layout/page_scaffold.dart';
import 'package:luminous/features/settings/domain/entities/runner.dart';
import 'package:luminous/features/settings/presentation/providers/data_access.dart';
import 'package:luminous/features/settings/presentation/providers/runners/detail.dart';
import 'package:luminous/features/settings/presentation/providers/runners/list.dart';
import 'package:luminous/features/settings/presentation/routes.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:settings_ui/settings_ui.dart';

/// One paired runner via [settings_ui] sections (status, tier, capabilities).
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
          return SettingsList(
            applicationType: ApplicationType.material,
            sections: [
              SettingsSection(
                title: Text(l10n.settingsRunnersStatusSection),
                tiles: [
                  SettingsTile(
                    title: Text(l10n.settingsRunnersStatusLabel),
                    value: Text(
                      runner.online
                          ? l10n.settingsRunnersStatusOnline
                          : l10n.settingsRunnersStatusOffline,
                    ),
                  ),
                  SettingsTile(
                    title: Text(l10n.settingsRunnersPlatformLabel),
                    value: Text(runner.platform),
                  ),
                  SettingsTile.navigation(
                    leading: const Icon(SemanticIcons.runnerFolder),
                    title: Text(l10n.settingsRunnersBrowseFilesAction),
                    description: Text(l10n.settingsRunnersBrowseFilesSubtitle),
                    onPressed: (context) => unawaited(
                      SettingsRunnerFilesRoute(id: id).push(context),
                    ),
                  ),
                ],
              ),
              SettingsSection(
                title: Text(l10n.settingsRunnersTierSection),
                tiles: [
                  for (final tier in const [
                    RunnerPermissionTier.ask,
                    RunnerPermissionTier.full,
                    RunnerPermissionTier.restricted,
                  ])
                    SettingsTile(
                      title: Text(_tierTitle(l10n, tier)),
                      description: Text(_tierSubtitle(l10n, tier)),
                      trailing: runner.permissionTier == tier
                          ? Icon(
                              SemanticIcons.statusDone,
                              color: Theme.of(context).colorScheme.primary,
                            )
                          : null,
                      onPressed: runner.permissionTier == tier
                          ? null
                          : (context) => unawaited(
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
              SettingsSection(
                title: Text(l10n.settingsRunnersCapabilitiesSection),
                tiles: [
                  for (final capability in RunnerCapabilityIds.all)
                    SettingsTile.switchTile(
                      title: Text(_capabilityLabel(l10n, capability)),
                      description: Text(capability),
                      initialValue: runner.approvedCapabilities.contains(
                        capability,
                      ),
                      onToggle: (value) => unawaited(
                        _toggleCapability(
                          context,
                          ref,
                          runner,
                          capability,
                          value,
                        ),
                      ),
                    ),
                ],
              ),
              SettingsSection(
                title: Text(l10n.settingsRunnersDangerSection),
                tiles: [
                  SettingsTile(
                    title: Text(l10n.settingsRunnersUnpairAction),
                    onPressed: (context) =>
                        unawaited(_confirmUnpair(context, ref, runner)),
                  ),
                ],
              ),
            ],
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
  try {
    await unwrapFailure(
      ref
          .read(runnersRepositoryProvider)
          .update(
            runnerId: runner.id,
            permissionTier: permissionTier,
            approvedCapabilities: approvedCapabilities,
          )
          .run(),
    );
    ref.invalidate(runnerByIdProvider(runner.id));
    ref.invalidate(runnersListProvider);
  } catch (error) {
    if (!context.mounted) return;
    await Toast.show(
      context,
      userMessageFromError(
        error,
        fallback: l10n.settingsRunnersUpdateFailedToast,
        l10n: l10n,
      ),
    );
  }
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

  try {
    await unwrapFailure(
      ref.read(runnersRepositoryProvider).delete(runner.id).run(),
    );
    ref.invalidate(runnersListProvider);
    if (!context.mounted) return;
    Navigator.of(context).pop();
    await Toast.show(context, l10n.settingsRunnersUnpairSuccessToast);
  } catch (error) {
    if (!context.mounted) return;
    await Toast.show(
      context,
      userMessageFromError(
        error,
        fallback: l10n.settingsRunnersUnpairFailedToast,
        l10n: l10n,
      ),
    );
  }
}
