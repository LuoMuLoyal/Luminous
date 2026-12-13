import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/core/errors/user_message.dart';
import 'package:luminous/core/feedback/toast.dart';
import 'package:luminous/core/providers/channel.dart';
import 'package:luminous/core/router/external_url_launcher.dart';
import 'package:luminous/core/widgets/common/control/settings/label.dart';
import 'package:luminous/core/widgets/common/control/settings/tile_group.dart';
import 'package:luminous/core/widgets/common/dialog/dialog_shell.dart';
import 'package:luminous/core/widgets/common/feedback/skeleton.dart';
import 'package:luminous/core/widgets/common/feedback/state_message.dart';
import 'package:luminous/core/widgets/layout/page_scaffold.dart';
import 'package:luminous/core/widgets/layout/responsive_content_frame.dart';
import 'package:luminous/features/settings/domain/entities/connector.dart';
import 'package:luminous/features/settings/presentation/providers/connectors/detail.dart';
import 'package:luminous/features/settings/presentation/providers/connectors/list.dart';
import 'package:luminous/features/settings/presentation/providers/data_access.dart';
import 'package:luminous/features/settings/presentation/utils/page_padding.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Paste-code OAuth uses a loopback callback URI (port required by Lucent).
const _kConnectorOAuthCallbackUri = 'http://127.0.0.1:8765/oauth/connector';

/// One installed connector: status, tools, refresh, OAuth paste, uninstall.
class ConnectorDetailPage extends ConsumerWidget {
  const ConnectorDetailPage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final connectorAsync = ref.watch(connectorByIdProvider(id));
    final toolsAsync = ref.watch(connectorToolsProvider(id));

    return PageScaffold(
      title:
          connectorAsync.asData?.value?.displayName ??
          l10n.settingsConnectorsDetailTitle,
      child: connectorAsync.when(
        loading: () => const StateSkeletonView(
          blocks: <StateSkeletonBlock>[
            StateSkeletonBlock(height: 64),
            StateSkeletonBlock(height: 64),
            StateSkeletonBlock(height: 64),
          ],
        ),
        error: (error, _) => StateErrorView(
          title: l10n.settingsConnectorsLoadErrorTitle,
          description: userMessageFromError(
            error,
            fallback: l10n.settingsConnectorsLoadErrorDescription,
            l10n: l10n,
          ),
          icon: SemanticIcons.statusWarning,
          tone: StateTone.danger,
          actionLabel: l10n.commonRetry,
          onAction: () {
            ref.invalidate(connectorByIdProvider(id));
            ref.invalidate(connectorToolsProvider(id));
          },
        ),
        data: (connector) {
          if (connector == null) {
            return StateMessageView(
              title: l10n.settingsConnectorsMissingTitle,
              description: l10n.settingsConnectorsMissingDescription,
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
                    SectionLabel(label: l10n.settingsConnectorsStatusSection),
                    SizedBox(height: context.titleContentGap),
                    FTileGroup(
                      style: settingsTileGroup(context.theme),
                      children: [
                        FTile(
                          title: Text(l10n.settingsConnectorsStatusLabel),
                          details: Text(_statusLabel(l10n, connector.status)),
                        ),
                        FTile(
                          title: Text(l10n.settingsConnectorsEnabledLabel),
                          suffix: FSwitch(
                            value: connector.enabled,
                            onChange: (value) => unawaited(
                              _patchConnector(
                                context,
                                ref,
                                connector,
                                enabled: value,
                              ),
                            ),
                          ),
                        ),
                        FTile(
                          title: Text(
                            l10n.settingsConnectorsRequireConfirmLabel,
                          ),
                          subtitle: Text(
                            l10n.settingsConnectorsRequireConfirmSubtitle,
                          ),
                          suffix: FSwitch(
                            value: connector.requireConfirm,
                            onChange: (value) => unawaited(
                              _patchConnector(
                                context,
                                ref,
                                connector,
                                requireConfirm: value,
                              ),
                            ),
                          ),
                        ),
                        FTile(
                          title: Text(l10n.settingsConnectorsSlugLabel),
                          details: Text(connector.slug),
                        ),
                        FTile(
                          title: Text(l10n.settingsConnectorsTransportLabel),
                          details: Text(
                            _transportLabel(l10n, connector.transport),
                          ),
                        ),
                        FTile(
                          title: Text(l10n.settingsConnectorsSourceLabel),
                          subtitle: Text(
                            connector.url,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (connector.lastError != null &&
                            connector.lastError!.trim().isNotEmpty)
                          FTile(
                            title: Text(l10n.settingsConnectorsLastErrorLabel),
                            subtitle: Text(
                              connector.lastError!,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        FTile(
                          title: Text(l10n.settingsConnectorsProbeAction),
                          onPress: () =>
                              unawaited(_probeConnector(context, ref, id)),
                        ),
                      ],
                    ),
                    const SizedBox(height: Spacing.xl),
                    Row(
                      children: [
                        Expanded(
                          child: SectionLabel(
                            label: l10n.settingsConnectorsToolsSection,
                          ),
                        ),
                        FButton(
                          variant: FButtonVariant.ghost,
                          onPress: () =>
                              unawaited(_refreshTools(context, ref, id)),
                          child: Text(
                            l10n.settingsConnectorsRefreshToolsAction,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: context.titleContentGap),
                    toolsAsync.when(
                      loading: () => const StateSkeletonView(
                        blocks: <StateSkeletonBlock>[
                          StateSkeletonBlock(height: 48),
                          StateSkeletonBlock(height: 48),
                        ],
                      ),
                      error: (error, _) => StateErrorView(
                        title: l10n.settingsConnectorsToolsErrorTitle,
                        description: userMessageFromError(
                          error,
                          fallback: l10n.settingsConnectorsLoadErrorDescription,
                          l10n: l10n,
                        ),
                        icon: SemanticIcons.statusWarning,
                        tone: StateTone.danger,
                        actionLabel: l10n.commonRetry,
                        onAction: () =>
                            ref.invalidate(connectorToolsProvider(id)),
                      ),
                      data: (tools) {
                        if (tools.isEmpty) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: Spacing.sm,
                            ),
                            child: Text(
                              l10n.settingsConnectorsToolsEmpty,
                              style: context.theme.typography.body.sm.copyWith(
                                color: SemanticColor.neutral.solid(context),
                              ),
                            ),
                          );
                        }
                        return FTileGroup(
                          style: settingsTileGroup(context.theme),
                          children: [
                            for (final tool in tools)
                              FTile(
                                key: Key(
                                  'settings-connector-tool-${tool.name}',
                                ),
                                title: Text(tool.name),
                                subtitle: tool.description.trim().isEmpty
                                    ? null
                                    : Text(
                                        tool.description,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                suffix: FSwitch(
                                  value: tool.enabled,
                                  onChange: (value) => unawaited(
                                    _setToolEnabled(
                                      context,
                                      ref,
                                      connector,
                                      tool,
                                      value,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                    if (connector.authMode == ConnectorAuthMode.oauth ||
                        connector.status == ConnectorStatus.authExpired ||
                        connector.status == ConnectorStatus.needsAuth) ...[
                      const SizedBox(height: Spacing.xl),
                      SectionLabel(label: l10n.settingsConnectorsOAuthSection),
                      SizedBox(height: context.titleContentGap),
                      Padding(
                        padding: const EdgeInsets.only(
                          left: Spacing.sm,
                          right: Spacing.sm,
                          bottom: Spacing.md,
                        ),
                        child: Text(
                          l10n.settingsConnectorsOAuthDescription,
                          style: context.theme.typography.body.xs.copyWith(
                            color: SemanticColor.neutral.solid(context),
                          ),
                        ),
                      ),
                      FTileGroup(
                        style: settingsTileGroup(context.theme),
                        children: [
                          FTile(
                            title: Text(
                              l10n.settingsConnectorsOAuthStartAction,
                            ),
                            subtitle: Text(
                              l10n.settingsConnectorsOAuthStartSubtitle,
                            ),
                            onPress: () => unawaited(
                              _startOAuthPasteFlow(context, ref, connector),
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: Spacing.xl),
                    SectionLabel(label: l10n.settingsConnectorsDangerSection),
                    SizedBox(height: context.titleContentGap),
                    FTileGroup(
                      style: settingsTileGroup(context.theme),
                      children: [
                        FTile(
                          title: Text(
                            l10n.settingsConnectorsUninstallAction,
                            style: TextStyle(
                              color: SemanticColor.destructive.solid(context),
                            ),
                          ),
                          onPress: () =>
                              unawaited(_uninstall(context, ref, connector)),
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

  static String _statusLabel(AppLocalizations l10n, ConnectorStatus status) {
    return switch (status) {
      ConnectorStatus.ready => l10n.settingsConnectorsStatusReady,
      ConnectorStatus.unreachable => l10n.settingsConnectorsStatusUnreachable,
      ConnectorStatus.authExpired => l10n.settingsConnectorsStatusAuthExpired,
      ConnectorStatus.needsAuth => l10n.settingsConnectorsStatusNeedsAuth,
      ConnectorStatus.unknown => l10n.settingsConnectorsStatusUnknown,
    };
  }

  static String _transportLabel(
    AppLocalizations l10n,
    ConnectorTransport transport,
  ) {
    return switch (transport) {
      ConnectorTransport.streamableHttp =>
        l10n.settingsConnectorsAddRemoteTransportHttp,
      ConnectorTransport.sse => l10n.settingsConnectorsAddRemoteTransportSse,
      ConnectorTransport.unknown => l10n.settingsConnectorsStatusUnknown,
    };
  }
}

Future<void> _patchConnector(
  BuildContext context,
  WidgetRef ref,
  ConnectorSummary connector, {
  bool? enabled,
  bool? requireConfirm,
  List<String>? toolAllowList,
  List<String>? toolDenyList,
}) async {
  final l10n = AppLocalizations.of(context)!;
  try {
    await unwrapFailure(
      ref
          .read(connectorsRepositoryProvider)
          .update(
            connectorId: connector.id,
            enabled: enabled,
            requireConfirm: requireConfirm,
            toolAllowList: toolAllowList,
            toolDenyList: toolDenyList,
          )
          .run(),
    );
    ref.invalidate(connectorByIdProvider(connector.id));
    ref.invalidate(connectorToolsProvider(connector.id));
    ref.invalidate(connectorsListProvider);
  } catch (error) {
    if (!context.mounted) return;
    await Toast.show(
      context,
      userMessageFromError(
        error,
        fallback: l10n.settingsConnectorsUpdateFailedToast,
        l10n: l10n,
      ),
    );
  }
}

Future<void> _setToolEnabled(
  BuildContext context,
  WidgetRef ref,
  ConnectorSummary connector,
  ConnectorTool tool,
  bool enabled,
) async {
  final deny = <String>{...?connector.toolDenyList};
  if (enabled) {
    deny.remove(tool.name);
  } else {
    deny.add(tool.name);
  }
  List<String>? allow = connector.toolAllowList;
  if (allow != null) {
    final next = <String>{...allow};
    if (enabled) {
      next.add(tool.name);
    } else {
      next.remove(tool.name);
    }
    allow = next.toList(growable: false);
  }
  await _patchConnector(
    context,
    ref,
    connector,
    toolAllowList: allow,
    // Empty list clears the deny-list; null would be omitted by the client.
    toolDenyList: deny.toList(growable: false),
  );
}

Future<void> _probeConnector(
  BuildContext context,
  WidgetRef ref,
  String id,
) async {
  final l10n = AppLocalizations.of(context)!;
  try {
    final result = await unwrapFailure(
      ref.read(connectorsRepositoryProvider).probe(id).run(),
    );
    ref.invalidate(connectorByIdProvider(id));
    ref.invalidate(connectorToolsProvider(id));
    ref.invalidate(connectorsListProvider);
    if (!context.mounted) return;
    await Toast.show(
      context,
      result.ok
          ? l10n.settingsConnectorsProbeSuccessToast
          : (result.error?.trim().isNotEmpty == true
                ? result.error!
                : l10n.settingsConnectorsProbeFailedToast),
    );
  } catch (error) {
    if (!context.mounted) return;
    await Toast.show(
      context,
      userMessageFromError(
        error,
        fallback: l10n.settingsConnectorsProbeFailedToast,
        l10n: l10n,
      ),
    );
  }
}

Future<void> _refreshTools(
  BuildContext context,
  WidgetRef ref,
  String id,
) async {
  final l10n = AppLocalizations.of(context)!;
  try {
    await unwrapFailure(
      ref.read(connectorsRepositoryProvider).refreshTools(id).run(),
    );
    ref.invalidate(connectorToolsProvider(id));
    ref.invalidate(connectorsListProvider);
    if (!context.mounted) return;
    await Toast.show(context, l10n.settingsConnectorsRefreshSuccessToast);
  } catch (error) {
    if (!context.mounted) return;
    await Toast.show(
      context,
      userMessageFromError(
        error,
        fallback: l10n.settingsConnectorsRefreshFailedToast,
        l10n: l10n,
      ),
    );
  }
}

Future<void> _startOAuthPasteFlow(
  BuildContext context,
  WidgetRef ref,
  ConnectorSummary connector,
) async {
  final l10n = AppLocalizations.of(context)!;
  try {
    final started = await unwrapFailure(
      ref
          .read(connectorsRepositoryProvider)
          .startOAuth(
            connectorId: connector.id,
            callbackUri: _kConnectorOAuthCallbackUri,
          )
          .run(),
    );
    final uri = Uri.tryParse(started.authorizationUrl);
    if (uri == null) {
      if (!context.mounted) return;
      await Toast.show(context, l10n.settingsConnectorsOAuthStartFailedToast);
      return;
    }
    final opened = await ref.read(externalUrlLauncherProvider).open(uri);
    if (!opened) {
      if (!context.mounted) return;
      await Toast.show(context, l10n.settingsConnectorsOAuthOpenFailedToast);
      return;
    }
    if (!context.mounted) return;
    final code = await _promptOAuthCode(context);
    if (code == null || code.isEmpty) return;
    await unwrapFailure(
      ref
          .read(connectorsRepositoryProvider)
          .completeOAuth(code: code, state: started.state)
          .run(),
    );
    ref.invalidate(connectorsListProvider);
    ref.invalidate(connectorByIdProvider(connector.id));
    ref.invalidate(connectorToolsProvider(connector.id));
    if (!context.mounted) return;
    await Toast.show(context, l10n.settingsConnectorsOAuthCompleteSuccessToast);
  } catch (error) {
    if (!context.mounted) return;
    await Toast.show(
      context,
      userMessageFromError(
        error,
        fallback: l10n.settingsConnectorsOAuthFailedToast,
        l10n: l10n,
      ),
    );
  }
}

Future<String?> _promptOAuthCode(BuildContext context) async {
  final l10n = AppLocalizations.of(context)!;
  final controller = TextEditingController();
  try {
    return await showFDialog<String>(
      context: context,
      builder: (dialogContext, style, animation) => DialogShell(
        maxWidth: 420,
        padding: const EdgeInsets.all(Spacing.lg),
        builder: (innerContext) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.settingsConnectorsOAuthPasteTitle,
              style: innerContext.theme.typography.body.lg.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: Spacing.sm),
            Text(
              l10n.settingsConnectorsOAuthPasteDescription,
              style: innerContext.theme.typography.body.sm.copyWith(
                color: SemanticColor.neutral.solid(innerContext),
              ),
            ),
            const SizedBox(height: Spacing.md),
            FTextField(
              control: FTextFieldControl.managed(controller: controller),
              label: Text(l10n.settingsConnectorsOAuthPasteLabel),
            ),
            const SizedBox(height: Spacing.lg),
            DialogActionRow(
              actions: [
                DialogActionButton(
                  label: l10n.commonCancel,
                  variant: FButtonVariant.ghost,
                  onPress: () => Navigator.of(dialogContext).pop(),
                ),
                DialogActionButton(
                  label: l10n.settingsConnectorsOAuthPasteConfirmAction,
                  onPress: () =>
                      Navigator.of(dialogContext).pop(controller.text.trim()),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  } finally {
    controller.dispose();
  }
}

Future<void> _uninstall(
  BuildContext context,
  WidgetRef ref,
  ConnectorSummary connector,
) async {
  final l10n = AppLocalizations.of(context)!;
  final confirmed = await showDangerConfirmationDialog(
    context: context,
    title: l10n.settingsConnectorsUninstallConfirmTitle,
    message: l10n.settingsConnectorsUninstallConfirmMessage,
    confirmLabel: l10n.settingsConnectorsUninstallAction,
  );
  if (!confirmed || !context.mounted) return;
  try {
    await unwrapFailure(
      ref.read(connectorsRepositoryProvider).uninstall(connector.id).run(),
    );
    ref.invalidate(connectorsListProvider);
    if (!context.mounted) return;
    Navigator.of(context).pop();
    await Toast.show(context, l10n.settingsConnectorsUninstallSuccessToast);
  } catch (error) {
    if (!context.mounted) return;
    await Toast.show(
      context,
      userMessageFromError(
        error,
        fallback: l10n.settingsConnectorsUninstallFailedToast,
        l10n: l10n,
      ),
    );
  }
}
