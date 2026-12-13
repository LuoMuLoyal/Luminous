import 'dart:async';
import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/core/errors/user_message.dart';
import 'package:luminous/core/feedback/toast.dart';
import 'package:luminous/core/providers/channel.dart';
import 'package:luminous/core/widgets/common/control/settings/tile_group.dart';
import 'package:luminous/core/widgets/common/dialog/dialog_shell.dart';
import 'package:luminous/core/widgets/common/dialog/sheet_drag_handle.dart';
import 'package:luminous/core/widgets/common/feedback/skeleton.dart';
import 'package:luminous/core/widgets/common/feedback/state_message.dart';
import 'package:luminous/core/widgets/layout/page_scaffold.dart';
import 'package:luminous/core/widgets/layout/responsive_content_frame.dart';
import 'package:luminous/features/settings/domain/entities/connector.dart';
import 'package:luminous/features/settings/presentation/providers/connectors/list.dart';
import 'package:luminous/features/settings/presentation/providers/data_access.dart';
import 'package:luminous/features/settings/presentation/routes.dart';
import 'package:luminous/features/settings/presentation/utils/page_padding.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Installed MCP connectors: list, catalog install, and JSON import.
class ConnectorsSettingsPage extends ConsumerWidget {
  const ConnectorsSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final asyncList = ref.watch(connectorsListProvider);

    return PageScaffold(
      title: l10n.settingsConnectorsTitle,
      actions: [
        FButton(
          variant: FButtonVariant.ghost,
          onPress: () => unawaited(_showImportDialog(context, ref)),
          child: Text(l10n.settingsConnectorsImportAction),
        ),
        FButton(
          variant: FButtonVariant.ghost,
          onPress: () => unawaited(_showAddRemoteDialog(context, ref)),
          child: Text(l10n.settingsConnectorsAddRemoteAction),
        ),
        FButton(
          variant: FButtonVariant.ghost,
          onPress: () => unawaited(_showCatalogSheet(context, ref)),
          child: Text(l10n.settingsConnectorsInstallAction),
        ),
      ],
      child: asyncList.when(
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
          onAction: () => ref.invalidate(connectorsListProvider),
        ),
        data: (items) {
          if (items.isEmpty) {
            return StateMessageView(
              title: l10n.settingsConnectorsEmptyTitle,
              description: l10n.settingsConnectorsEmptyDescription,
              icon: SemanticIcons.assistantKnowledge,
              actionLabel: l10n.settingsConnectorsInstallAction,
              onAction: () => unawaited(_showCatalogSheet(context, ref)),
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
                    Padding(
                      padding: const EdgeInsets.only(
                        left: Spacing.sm,
                        right: Spacing.sm,
                        bottom: Spacing.lg,
                      ),
                      child: Text(
                        l10n.settingsConnectorsDescription,
                        style: context.theme.typography.body.xs.copyWith(
                          color: SemanticColor.neutral.solid(context),
                        ),
                      ),
                    ),
                    FTileGroup(
                      style: settingsTileGroup(context.theme),
                      children: [
                        for (final item in items)
                          FTile(
                            key: Key('settings-connector-row-${item.id}'),
                            title: Text(item.displayName),
                            subtitle: Text(
                              _subtitle(l10n, item),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            prefix: Icon(
                              SemanticIcons.assistantKnowledge,
                              color: item.status == ConnectorStatus.ready
                                  ? SemanticColor.primary.solid(context)
                                  : SemanticColor.neutral.solid(context),
                            ),
                            suffix: const Icon(SemanticIcons.actionNext),
                            onPress: () => unawaited(
                              SettingsConnectorDetailRoute(
                                id: item.id,
                              ).push(context),
                            ),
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

  static String _subtitle(AppLocalizations l10n, ConnectorSummary item) {
    final status = switch (item.status) {
      ConnectorStatus.ready => l10n.settingsConnectorsStatusReady,
      ConnectorStatus.unreachable => l10n.settingsConnectorsStatusUnreachable,
      ConnectorStatus.authExpired => l10n.settingsConnectorsStatusAuthExpired,
      ConnectorStatus.needsAuth => l10n.settingsConnectorsStatusNeedsAuth,
      ConnectorStatus.unknown => l10n.settingsConnectorsStatusUnknown,
    };
    return '$status · ${item.slug}';
  }
}

Future<void> _showCatalogSheet(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context)!;
  await showFSheet<void>(
    context: context,
    side: FLayout.btt,
    mainAxisMaxRatio: 0.85,
    builder: (sheetContext) {
      return SheetSurface(
        child: Consumer(
          builder: (context, ref, _) {
            final catalogAsync = ref.watch(connectorsCatalogProvider);
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  Spacing.xl,
                  Spacing.lg,
                  Spacing.xl,
                  Spacing.xl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Center(child: SheetDragHandle()),
                    Text(
                      l10n.settingsConnectorsCatalogTitle,
                      style: context.theme.typography.display.sm,
                    ),
                    const SizedBox(height: Spacing.md),
                    Expanded(
                      child: catalogAsync.when(
                        loading: () => const StateSkeletonView(
                          blocks: <StateSkeletonBlock>[
                            StateSkeletonBlock(height: 56),
                            StateSkeletonBlock(height: 56),
                          ],
                        ),
                        error: (error, _) => StateErrorView(
                          title: l10n.settingsConnectorsCatalogErrorTitle,
                          description: userMessageFromError(
                            error,
                            fallback:
                                l10n.settingsConnectorsLoadErrorDescription,
                            l10n: l10n,
                          ),
                          icon: SemanticIcons.statusWarning,
                          tone: StateTone.danger,
                          actionLabel: l10n.commonRetry,
                          onAction: () =>
                              ref.invalidate(connectorsCatalogProvider),
                        ),
                        data: (items) {
                          if (items.isEmpty) {
                            return StateMessageView(
                              title: l10n.settingsConnectorsCatalogEmptyTitle,
                              description: l10n
                                  .settingsConnectorsCatalogEmptyDescription,
                              icon: SemanticIcons.assistantKnowledge,
                            );
                          }
                          return ListView.separated(
                            itemCount: items.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: Spacing.sm),
                            itemBuilder: (context, index) {
                              final item = items[index];
                              return FTile(
                                title: Text(item.displayName),
                                subtitle: Text(
                                  item.description,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                onPress: () => unawaited(
                                  _installCatalogItem(
                                    context,
                                    ref,
                                    item,
                                    popSheet: true,
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      );
    },
  );
}

Future<void> _installCatalogItem(
  BuildContext context,
  WidgetRef ref,
  ConnectorCatalogItem item, {
  required bool popSheet,
}) async {
  final l10n = AppLocalizations.of(context)!;
  String? token;
  if (item.authMode == ConnectorAuthMode.token) {
    token = await _promptToken(context);
    if (token == null) return;
  }
  try {
    await unwrapFailure(
      ref
          .read(connectorsRepositoryProvider)
          .installFromCatalog(catalogId: item.id, token: token)
          .run(),
    );
    ref.invalidate(connectorsListProvider);
    if (!context.mounted) return;
    if (popSheet) Navigator.of(context).pop();
    await Toast.show(context, l10n.settingsConnectorsInstallSuccessToast);
  } catch (error) {
    if (!context.mounted) return;
    await Toast.show(
      context,
      userMessageFromError(
        error,
        fallback: l10n.settingsConnectorsInstallFailedToast,
        l10n: l10n,
      ),
    );
  }
}

Future<String?> _promptToken(BuildContext context) async {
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
              l10n.settingsConnectorsTokenPromptTitle,
              style: innerContext.theme.typography.body.lg.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: Spacing.md),
            FTextField(
              control: FTextFieldControl.managed(controller: controller),
              label: Text(l10n.settingsConnectorsTokenPromptLabel),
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
                  label: l10n.commonConfirm,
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

Future<void> _showImportDialog(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context)!;
  final controller = TextEditingController();
  try {
    final submitted = await showFDialog<bool>(
      context: context,
      builder: (dialogContext, style, animation) => DialogShell(
        maxWidth: 480,
        padding: const EdgeInsets.all(Spacing.lg),
        builder: (innerContext) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.settingsConnectorsImportTitle,
              style: innerContext.theme.typography.body.lg.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: Spacing.sm),
            Text(
              l10n.settingsConnectorsImportDescription,
              style: innerContext.theme.typography.body.sm.copyWith(
                color: SemanticColor.neutral.solid(innerContext),
              ),
            ),
            const SizedBox(height: Spacing.md),
            Align(
              alignment: Alignment.centerLeft,
              child: FButton(
                variant: FButtonVariant.outline,
                onPress: () => unawaited(
                  _pickMcpServersFile(innerContext, controller, l10n),
                ),
                child: Text(l10n.settingsConnectorsImportPickFileAction),
              ),
            ),
            const SizedBox(height: Spacing.sm),
            FTextField(
              control: FTextFieldControl.managed(controller: controller),
              minLines: 4,
              maxLines: 8,
              label: Text(l10n.settingsConnectorsImportFieldLabel),
            ),
            const SizedBox(height: Spacing.lg),
            DialogActionRow(
              actions: [
                DialogActionButton(
                  label: l10n.commonCancel,
                  variant: FButtonVariant.ghost,
                  onPress: () => Navigator.of(dialogContext).pop(false),
                ),
                DialogActionButton(
                  label: l10n.settingsConnectorsImportConfirmAction,
                  onPress: () => Navigator.of(dialogContext).pop(true),
                ),
              ],
            ),
          ],
        ),
      ),
    );
    if (submitted != true || !context.mounted) return;
    final raw = controller.text.trim();
    if (raw.isEmpty) return;
    late final Map<String, dynamic> mcpServers;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) {
        throw const FormatException('root must be an object');
      }
      final root = Map<String, dynamic>.from(decoded);
      final nested = root['mcpServers'];
      if (nested is Map) {
        mcpServers = Map<String, dynamic>.from(nested);
      } else {
        mcpServers = root;
      }
    } catch (_) {
      await Toast.show(context, l10n.settingsConnectorsImportInvalidJsonToast);
      return;
    }
    try {
      final result = await unwrapFailure(
        ref
            .read(connectorsRepositoryProvider)
            .importMcpServers(mcpServers)
            .run(),
      );
      ref.invalidate(connectorsListProvider);
      if (!context.mounted) return;
      if (result.rejected.isEmpty) {
        await Toast.show(context, l10n.settingsConnectorsImportSuccessToast);
      } else {
        await Toast.show(
          context,
          l10n.settingsConnectorsImportPartialToast(
            result.items.length,
            result.rejected.length,
          ),
        );
      }
    } catch (error) {
      if (!context.mounted) return;
      await Toast.show(
        context,
        userMessageFromError(
          error,
          fallback: l10n.settingsConnectorsImportFailedToast,
          l10n: l10n,
        ),
      );
    }
  } finally {
    controller.dispose();
  }
}

Future<void> _pickMcpServersFile(
  BuildContext context,
  TextEditingController controller,
  AppLocalizations l10n,
) async {
  try {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const <String>['json'],
    );
    if (files.isEmpty) return;
    final bytes = await files.first.readAsBytes();
    controller.text = utf8.decode(bytes);
  } catch (_) {
    if (!context.mounted) return;
    await Toast.show(context, l10n.settingsConnectorsImportPickFailedToast);
  }
}

Future<void> _showAddRemoteDialog(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context)!;
  final nameController = TextEditingController();
  final slugController = TextEditingController();
  final urlController = TextEditingController();
  final tokenController = TextEditingController();
  var transport = ConnectorTransport.streamableHttp;
  var authMode = ConnectorAuthMode.none;
  try {
    final submitted = await showFDialog<bool>(
      context: context,
      builder: (dialogContext, style, animation) => DialogShell(
        maxWidth: 480,
        padding: const EdgeInsets.all(Spacing.lg),
        builder: (innerContext) => StatefulBuilder(
          builder: (context, setState) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.settingsConnectorsAddRemoteTitle,
                style: innerContext.theme.typography.body.lg.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: Spacing.sm),
              Text(
                l10n.settingsConnectorsAddRemoteDescription,
                style: innerContext.theme.typography.body.sm.copyWith(
                  color: SemanticColor.neutral.solid(innerContext),
                ),
              ),
              const SizedBox(height: Spacing.md),
              FTextField(
                control: FTextFieldControl.managed(controller: nameController),
                label: Text(l10n.settingsConnectorsAddRemoteNameLabel),
              ),
              const SizedBox(height: Spacing.sm),
              FTextField(
                control: FTextFieldControl.managed(controller: slugController),
                label: Text(l10n.settingsConnectorsAddRemoteSlugLabel),
              ),
              const SizedBox(height: Spacing.sm),
              FTextField(
                control: FTextFieldControl.managed(controller: urlController),
                label: Text(l10n.settingsConnectorsAddRemoteUrlLabel),
              ),
              const SizedBox(height: Spacing.sm),
              Text(
                l10n.settingsConnectorsAddRemoteTransportLabel,
                style: innerContext.theme.typography.body.sm,
              ),
              const SizedBox(height: Spacing.xs),
              Wrap(
                spacing: Spacing.sm,
                children: [
                  FButton(
                    variant: transport == ConnectorTransport.streamableHttp
                        ? FButtonVariant.primary
                        : FButtonVariant.outline,
                    onPress: () => setState(
                      () => transport = ConnectorTransport.streamableHttp,
                    ),
                    child: Text(l10n.settingsConnectorsAddRemoteTransportHttp),
                  ),
                  FButton(
                    variant: transport == ConnectorTransport.sse
                        ? FButtonVariant.primary
                        : FButtonVariant.outline,
                    onPress: () =>
                        setState(() => transport = ConnectorTransport.sse),
                    child: Text(l10n.settingsConnectorsAddRemoteTransportSse),
                  ),
                ],
              ),
              const SizedBox(height: Spacing.sm),
              Text(
                l10n.settingsConnectorsAddRemoteAuthLabel,
                style: innerContext.theme.typography.body.sm,
              ),
              const SizedBox(height: Spacing.xs),
              Wrap(
                spacing: Spacing.sm,
                children: [
                  FButton(
                    variant: authMode == ConnectorAuthMode.none
                        ? FButtonVariant.primary
                        : FButtonVariant.outline,
                    onPress: () =>
                        setState(() => authMode = ConnectorAuthMode.none),
                    child: Text(l10n.settingsConnectorsAddRemoteAuthNone),
                  ),
                  FButton(
                    variant: authMode == ConnectorAuthMode.token
                        ? FButtonVariant.primary
                        : FButtonVariant.outline,
                    onPress: () =>
                        setState(() => authMode = ConnectorAuthMode.token),
                    child: Text(l10n.settingsConnectorsAddRemoteAuthToken),
                  ),
                ],
              ),
              if (authMode == ConnectorAuthMode.token) ...[
                const SizedBox(height: Spacing.sm),
                FTextField(
                  control: FTextFieldControl.managed(
                    controller: tokenController,
                  ),
                  label: Text(l10n.settingsConnectorsAddRemoteTokenLabel),
                ),
              ],
              const SizedBox(height: Spacing.lg),
              DialogActionRow(
                actions: [
                  DialogActionButton(
                    label: l10n.commonCancel,
                    variant: FButtonVariant.ghost,
                    onPress: () => Navigator.of(dialogContext).pop(false),
                  ),
                  DialogActionButton(
                    label: l10n.settingsConnectorsAddRemoteConfirmAction,
                    onPress: () => Navigator.of(dialogContext).pop(true),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (submitted != true || !context.mounted) return;
    final displayName = nameController.text.trim();
    final url = urlController.text.trim();
    final slug = slugController.text.trim();
    final token = tokenController.text.trim();
    if (displayName.isEmpty || url.isEmpty) {
      await Toast.show(
        context,
        l10n.settingsConnectorsAddRemoteIncompleteToast,
      );
      return;
    }
    if (authMode == ConnectorAuthMode.token && token.isEmpty) {
      await Toast.show(
        context,
        l10n.settingsConnectorsAddRemoteIncompleteToast,
      );
      return;
    }
    try {
      await unwrapFailure(
        ref
            .read(connectorsRepositoryProvider)
            .createRemote(
              ConnectorRemoteDraft(
                displayName: displayName,
                url: url,
                slug: slug.isEmpty ? null : slug,
                transport: transport,
                authMode: authMode,
                token: authMode == ConnectorAuthMode.token ? token : null,
              ),
            )
            .run(),
      );
      ref.invalidate(connectorsListProvider);
      if (!context.mounted) return;
      await Toast.show(context, l10n.settingsConnectorsAddRemoteSuccessToast);
    } catch (error) {
      if (!context.mounted) return;
      await Toast.show(
        context,
        userMessageFromError(
          error,
          fallback: l10n.settingsConnectorsAddRemoteFailedToast,
          l10n: l10n,
        ),
      );
    }
  } finally {
    nameController.dispose();
    slugController.dispose();
    urlController.dispose();
    tokenController.dispose();
  }
}
