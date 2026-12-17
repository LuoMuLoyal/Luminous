import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/core/router/app_routes.dart';
import 'package:luminous/core/widgets/auth/required_dialog.dart';
import 'package:luminous/core/widgets/common/control/settings/label.dart';
import 'package:luminous/core/widgets/common/dialog/dialog_shell.dart';
import 'package:luminous/features/health_data/presentation/providers/health_auto_sync.dart';
import 'package:luminous/features/settings/presentation/providers/user_settings.dart';
import 'package:luminous/features/settings/presentation/routes.dart';
import 'package:luminous/features/settings/presentation/widgets/navigation_tile.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Privacy settings section: AI, data sharing consent, and data export.
class PrivacySection extends ConsumerWidget {
  const PrivacySection({super.key, required this.signedIn});

  final bool signedIn;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final settingsAsync = signedIn
        ? ref.watch(userSettingsControllerProvider)
        : null;
    final settings = settingsAsync?.asData?.value;
    final healthAutoSyncAvailability = ref.watch(
      healthAutoSyncAvailabilityProvider,
    );
    final healthAutoSyncEnabled = ref.watch(healthAutoSyncPreferenceProvider);
    final healthAutoSyncCanToggle =
        healthAutoSyncAvailability == HealthAutoSyncAvailability.available;
    final healthAutoSyncSubtitle = switch (healthAutoSyncAvailability) {
      HealthAutoSyncAvailability.unsupported =>
        l10n.healthSyncAutoSyncUnsupported,
      HealthAutoSyncAvailability.notConfigured =>
        l10n.healthSyncAutoSyncNotConfigured,
      HealthAutoSyncAvailability.available =>
        l10n.settingsHealthAutoSyncSubtitle,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionLabel(label: l10n.settingsPrivacySectionTitle),
        SizedBox(height: context.titleContentGap),
        FTileGroup(
          physics: const NeverScrollableScrollPhysics(),
          divider: FItemDivider.full,
          children: [
            SettingsNavigationTile(
              tileKey: const Key('settings-row-ai'),
              icon: SemanticIcons.assistantEntry,
              title: l10n.settingsAssistantBackendTitle,
              subtitle: l10n.settingsAssistantBackendSubtitle,
              onTap: () {
                if (!signedIn) {
                  unawaited(pushAuthRequiredRoute(context, Routes.settings));
                  return;
                }
                unawaited(context.push(Routes.settingsAssistantBackend));
              },
            ),
            if (signedIn) ...[
              SettingsNavigationTile(
                tileKey: const Key('settings-row-connectors'),
                icon: SemanticIcons.assistantKnowledge,
                title: l10n.settingsConnectorsTitle,
                subtitle: l10n.settingsConnectorsSubtitle,
                onTap: () =>
                    unawaited(const SettingsConnectorsRoute().push(context)),
              ),
              SettingsNavigationTile(
                tileKey: const Key('settings-row-skills'),
                icon: SemanticIcons.assistantEntry,
                title: l10n.settingsSkillsTitle,
                subtitle: l10n.settingsSkillsSubtitle,
                onTap: () =>
                    unawaited(const SettingsSkillsRoute().push(context)),
              ),
              SettingsNavigationTile(
                tileKey: const Key('settings-row-runners'),
                icon: SemanticIcons.settingsRunner,
                title: l10n.settingsRunnersTitle,
                subtitle: l10n.settingsRunnersSubtitle,
                onTap: () =>
                    unawaited(const SettingsRunnersRoute().push(context)),
              ),
              SettingsNavigationTile(
                tileKey: const Key('settings-row-channels'),
                icon: SemanticIcons.settingsChannel,
                title: l10n.settingsChannelsTitle,
                subtitle: l10n.settingsChannelsSubtitle,
                onTap: () =>
                    unawaited(const SettingsChannelsRoute().push(context)),
              ),
              SettingsNavigationTile(
                tileKey: const Key('settings-row-plugins'),
                icon: SemanticIcons.settingsPlugin,
                title: l10n.settingsPluginsTitle,
                subtitle: l10n.settingsPluginsSubtitle,
                onTap: () =>
                    unawaited(const SettingsPluginsRoute().push(context)),
              ),
            ],
            FTile(
              key: const Key('settings-row-privacy-report'),
              title: Text(l10n.minePrivacyReportTitle),
              subtitle: Text(l10n.minePrivacyReportSubtitle),
              prefix: const Icon(
                SemanticIcons.actionShare,
                size: IconSizeTokens.md,
              ),
              suffix: FSwitch(
                value: settings?.dataSharingConsent ?? false,
                onChange: (value) async {
                  if (!signedIn) {
                    unawaited(pushAuthRequiredRoute(context, Routes.settings));
                    return;
                  }
                  final confirmed = await _showDataSharingConfirmation(
                    context,
                    value,
                  );
                  if (!context.mounted) return;
                  if (confirmed) {
                    unawaited(
                      ref
                          .read(userSettingsControllerProvider.notifier)
                          .setDataSharingConsent(value),
                    );
                  }
                },
              ),
              onPress: () async {
                final currentValue = settings?.dataSharingConsent ?? false;
                if (!signedIn) {
                  unawaited(pushAuthRequiredRoute(context, Routes.settings));
                  return;
                }
                final confirmed = await _showDataSharingConfirmation(
                  context,
                  !currentValue,
                );
                if (!context.mounted) return;
                if (confirmed) {
                  unawaited(
                    ref
                        .read(userSettingsControllerProvider.notifier)
                        .setDataSharingConsent(!currentValue),
                  );
                }
              },
            ),
            FTile(
              key: const Key('settings-row-health-auto-sync'),
              title: Text(l10n.settingsHealthAutoSyncTitle),
              subtitle: Text(healthAutoSyncSubtitle),
              prefix: const Icon(
                SemanticIcons.recordActivity,
                size: IconSizeTokens.md,
              ),
              suffix: FSwitch(
                value: healthAutoSyncEnabled,
                enabled: healthAutoSyncCanToggle,
                onChange: healthAutoSyncCanToggle
                    ? (value) => ref
                          .read(healthAutoSyncPreferenceProvider.notifier)
                          .toggle()
                    : null,
              ),
              onPress: healthAutoSyncCanToggle
                  ? () => ref
                        .read(healthAutoSyncPreferenceProvider.notifier)
                        .toggle()
                  : null,
            ),
            SettingsNavigationTile(
              tileKey: const Key('settings-row-export'),
              icon: SemanticIcons.actionExport,
              title: l10n.mineSettingExportTitle,
              onTap: () {
                if (!signedIn) {
                  unawaited(pushAuthRequiredRoute(context, Routes.settings));
                  return;
                }
                unawaited(context.push(Routes.settingsExport));
              },
            ),
          ],
        ),
      ],
    );
  }

  Future<bool> _showDataSharingConfirmation(
    BuildContext context,
    bool value,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    return await showAppDialog<bool>(
          context: context,
          maxWidth: LayoutScaleResolver.dialogStandardMaxWidth,
          // 短内容走 DialogShell 默认滚动:窄屏 + 大字号下不会底溢。
          builder: (context) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.settingsDataSharingConfirmTitle,
                style: context.theme.typography.body.lg,
              ),
              const SizedBox(height: Spacing.md),
              Text(
                l10n.settingsDataSharingConfirmDescription,
                style: context.theme.typography.body.sm,
              ),
              const SizedBox(height: Spacing.xl),
              // 按钮是固有宽度:Row 会先给它们无界主轴约束、把右缘顶出弹窗。
              DialogActionRow(
                actions: [
                  DialogActionButton(
                    label: l10n.settingsDataSharingCancelAction,
                    variant: FButtonVariant.ghost,
                    onPress: () => Navigator.of(context).pop(false),
                  ),
                  DialogActionButton(
                    label: l10n.settingsDataSharingConfirmAction,
                    onPress: () => Navigator.of(context).pop(true),
                  ),
                ],
              ),
            ],
          ),
        ) ??
        false;
  }
}
