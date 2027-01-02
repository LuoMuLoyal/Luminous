import 'dart:async';
import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:luminous/app/composition/customizer/layout_repository.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/core/errors/user_message.dart';
import 'package:luminous/core/feedback/toast.dart';
import 'package:luminous/core/l10n/context_l10n.dart';
import 'package:luminous/core/providers/channel.dart';
import 'package:luminous/core/widgets/common/dialog/dialog_shell.dart';
import 'package:luminous/core/widgets/common/feedback/skeleton.dart';
import 'package:luminous/core/widgets/common/feedback/state_message.dart';
import 'package:luminous/core/widgets/layout/page_scaffold.dart';
import 'package:luminous/features/connectors/presentation/providers/data_access.dart';
import 'package:luminous/features/connectors/presentation/providers/list.dart';
import 'package:luminous/features/customizer/presentation/providers/layout_store.dart';
import 'package:luminous/features/plugins/domain/entities/composition.dart';
import 'package:luminous/features/plugins/domain/entities/plugin.dart';
import 'package:luminous/features/plugins/domain/services/plugin_rules_sync.dart';
import 'package:luminous/features/plugins/presentation/providers/data_access.dart';
import 'package:luminous/features/plugins/presentation/providers/externals.dart';
import 'package:luminous/features/plugins/presentation/providers/list.dart';
import 'package:luminous/features/plugins/presentation/providers/services.dart';
import 'package:luminous/features/plugins/presentation/utils/plugin_connector_sync.dart';
import 'package:luminous/features/plugins/presentation/utils/plugin_layout_sync.dart';
import 'package:luminous/features/plugins/presentation/utils/plugin_skill_sync.dart';
import 'package:luminous/features/plugins/presentation/widgets/setting_tiles.dart';
import 'package:luminous/features/skills/presentation/providers/data_access.dart';
import 'package:luminous/features/skills/presentation/providers/list.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:settings_ui/settings_ui.dart';

/// Official plugin directory as a grouped Settings list (Apple HIG).
///
/// Switches live only in list rows (`toggles.md`); section copy is a footer on
/// the last tile (`settings.md` / iOS grouped style); row secondary text uses
/// [SettingsTile.titleDescription] so the card stays one group. Enabling a
/// plugin that declares permissions shows a confirm dialog first.
class PluginsSettingsPage extends ConsumerWidget {
  const PluginsSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final asyncList = ref.watch(pluginsListProvider);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final scheme = Theme.of(context).colorScheme;
    final profile = ref.watch(pluginProfileProvider);
    final profiles = ref.watch(pluginProfilesProvider);
    final externalPlugins = ref.watch(externalPluginsProvider);
    ref.watch(pluginSettingsRevisionProvider);

    return PageScaffold(
      title: l10n.settingsPluginsTitle,
      child: asyncList.when(
        loading: () => const StateSkeletonView(
          blocks: <StateSkeletonBlock>[
            StateSkeletonBlock(height: 64),
            StateSkeletonBlock(height: 64),
          ],
        ),
        error: (error, _) => StateErrorView(
          title: l10n.settingsPluginsLoadErrorTitle,
          description: userMessageFromError(
            error,
            fallback: l10n.settingsPluginsLoadErrorDescription,
            l10n: l10n,
          ),
          icon: SemanticIcons.statusWarning,
          tone: StateTone.danger,
          actionLabel: l10n.commonRetry,
          onAction: () => ref.invalidate(pluginsListProvider),
        ),
        data: (items) {
          if (items.isEmpty) {
            return StateMessageView(
              title: l10n.settingsPluginsEmptyTitle,
              description: l10n.settingsPluginsEmptyDescription,
              icon: SemanticIcons.settingsPlugin,
            );
          }
          return SettingsList(
            // `both`: Cupertino grouped list on iOS/macOS, Material elsewhere.
            applicationType: ApplicationType.both,
            sections: [
              SettingsSection(
                title: Text(l10n.settingsPluginsProfileSectionTitle),
                tiles: [
                  SettingsTile.navigation(
                    key: const Key('settings-plugin-profile-tile'),
                    title: Text(
                      _localizedText(profile.name, locale) ?? profile.id,
                    ),
                    titleDescription: Text(l10n.settingsPluginsProfileTitle),
                    description: Text(
                      _localizedText(profile.description, locale) ??
                          l10n.settingsPluginsProfileDescription,
                    ),
                    onPressed: (_) => unawaited(
                      _pickProfile(context, ref, profiles, profile.id),
                    ),
                  ),
                ],
              ),
              SettingsSection(
                title: Text(l10n.settingsPluginsSectionTitle),
                tiles: [
                  for (var i = 0; i < items.length; i++)
                    SettingsTile.switchTile(
                      key: Key('settings-plugin-row-${items[i].directory.id}'),
                      leading: _PluginLeadingIcon(
                        kind: items[i].directory.kind,
                        color: scheme.primary,
                        background: scheme.primaryContainer,
                      ),
                      title: Text(items[i].directory.localizedName(locale)),
                      titleDescription: Text(_rowSecondary(l10n, items[i])),
                      // iOS/macOS: description is the section footer under the
                      // card; only the last tile carries it so the group stays
                      // one inset card (`lists-and-tables.md` grouped style).
                      description: i == items.length - 1
                          ? Text(l10n.settingsPluginsDescription)
                          : null,
                      initialValue: items[i].enabled,
                      onToggle: (value) =>
                          unawaited(_setEnabled(context, ref, items[i], value)),
                    ),
                ],
              ),
              for (final entry in items)
                if (entry.enabled &&
                    entry.directory.contributions.settings.isNotEmpty)
                  buildPluginSettingsSection(
                    context: context,
                    ref: ref,
                    entry: entry,
                  ),
              SettingsSection(
                title: Text(l10n.settingsPluginsExternalSectionTitle),
                tiles: [
                  SettingsTile.navigation(
                    key: const Key('settings-plugin-import'),
                    title: Text(l10n.settingsPluginsImportAction),
                    description: Text(l10n.settingsPluginsExternalDescription),
                    onPressed: (_) =>
                        unawaited(_importExternalPackage(context, ref)),
                  ),
                  for (final record in externalPlugins)
                    SettingsTile.navigation(
                      key: Key(
                        'settings-external-plugin-${record.directory.id}',
                      ),
                      title: Text(record.directory.localizedName(locale)),
                      titleDescription: Text(record.directory.id),
                      onPressed: (_) => unawaited(
                        _confirmUninstallExternal(context, ref, record, locale),
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  /// One short secondary line under the title (`lists-and-tables.md` succinct
  /// item text). Full blurbs stay in the section footer / enable dialog — not
  /// in the row, or multi-line descriptions blow up grouped Settings rows.
  static String _rowSecondary(AppLocalizations l10n, PluginListEntry entry) {
    final kind = switch (entry.directory.kind) {
      PluginKind.builtin => l10n.settingsPluginsKindBuiltin,
      PluginKind.declarative => l10n.settingsPluginsKindDeclarative,
      PluginKind.server => l10n.settingsPluginsKindServer,
      PluginKind.unknown => entry.directory.kind.name,
    };
    return '$kind · v${entry.directory.version}';
  }
}

/// iOS Settings–style leading glyph: filled rounded square + monochrome icon.
class _PluginLeadingIcon extends StatelessWidget {
  const _PluginLeadingIcon({
    required this.kind,
    required this.color,
    required this.background,
  });

  final PluginKind kind;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    final icon = switch (kind) {
      PluginKind.builtin => SemanticIcons.settingsPlugin,
      PluginKind.declarative => SemanticIcons.assistantKnowledge,
      PluginKind.server => SemanticIcons.assistantEntry,
      PluginKind.unknown => SemanticIcons.settingsPlugin,
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(7),
      ),
      child: SizedBox(
        width: 29,
        height: 29,
        child: Icon(icon, size: 18, color: color),
      ),
    );
  }
}

String? _localizedText(Map<String, String>? values, String locale) {
  if (values == null || values.isEmpty) return null;
  final language = locale.split('-').first;
  return values[locale] ??
      values['zh-CN'] ??
      values['en-US'] ??
      values.entries
          .where((entry) => entry.key.split('-').first == language)
          .map((entry) => entry.value)
          .firstOrNull ??
      values.values.first;
}

Future<void> _pickProfile(
  BuildContext context,
  WidgetRef ref,
  Map<String, PluginProfile> profiles,
  String currentId,
) async {
  final l10n = context.l10n;
  final locale = Localizations.localeOf(context).toLanguageTag();
  final selected = await showAppDialog<String>(
    context: context,
    maxWidth: LayoutScaleResolver.dialogStandardMaxWidth,
    builder: (dialogContext) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.settingsPluginsProfilePickerTitle,
          style: dialogContext.theme.typography.body.lg,
        ),
        const SizedBox(height: Spacing.md),
        for (final entry in profiles.entries) ...[
          FButton(
            key: Key('plugin-profile-${entry.key}'),
            variant: FButtonVariant.ghost,
            onPress: () => Navigator.of(dialogContext).pop(entry.key),
            child: Text(
              '${_localizedText(entry.value.name, locale) ?? entry.key}'
              '${entry.key == currentId ? ' ✓' : ''}',
            ),
          ),
          if (entry.value.description != null)
            Padding(
              padding: const EdgeInsets.only(left: Spacing.md),
              child: Text(
                _localizedText(entry.value.description, locale) ?? '',
                style: dialogContext.theme.typography.body.xs,
              ),
            ),
        ],
        const SizedBox(height: Spacing.xl),
        DialogActionRow(
          actions: [
            DialogActionButton(
              label: l10n.commonCancel,
              variant: FButtonVariant.ghost,
              onPress: () => Navigator.of(dialogContext).pop(),
            ),
          ],
        ),
      ],
    ),
  );
  if (selected == null || !context.mounted) return;
  await ref.read(pluginProfileSelectionProvider.notifier).select(selected);
  ref.invalidate(pluginsListProvider);
  ref.invalidate(skillsListProvider);
  ref.invalidate(connectorsListProvider);
  ref.invalidate(surfaceLayoutsProvider);
}

Future<void> _importExternalPackage(BuildContext context, WidgetRef ref) async {
  final l10n = context.l10n;
  final locale = Localizations.localeOf(context).toLanguageTag();
  try {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const <String>['json'],
    );
    if (files.isEmpty) return;
    final bytes = await files.first.readAsBytes();
    final parsed = await const ExternalPluginPackageCodec().parse(
      utf8.decode(bytes),
    );
    final package = parsed.package;
    if (package == null) {
      if (context.mounted) {
        await Toast.show(context, l10n.settingsPluginsImportFailed);
      }
      return;
    }
    final status = await ref
        .read(externalPluginsProvider.notifier)
        .install(package.directory, assets: package.assets);
    if (status == ExternalPluginInstallStatus.installed ||
        status == ExternalPluginInstallStatus.updated) {
      ref.invalidate(pluginsListProvider);
      if (context.mounted) {
        await Toast.show(
          context,
          l10n.settingsPluginsImportSuccess(
            package.directory.localizedName(locale),
          ),
        );
      }
    } else {
      if (context.mounted) {
        await Toast.show(context, l10n.settingsPluginsImportFailed);
      }
    }
  } catch (_) {
    if (context.mounted) {
      await Toast.show(context, l10n.settingsPluginsImportFailed);
    }
  }
}

Future<void> _confirmUninstallExternal(
  BuildContext context,
  WidgetRef ref,
  ExternalPluginRecord record,
  String locale,
) async {
  final l10n = context.l10n;
  final name = record.directory.localizedName(locale);
  final confirmed =
      await showAppDialog<bool>(
        context: context,
        maxWidth: LayoutScaleResolver.dialogStandardMaxWidth,
        builder: (dialogContext) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.settingsPluginsUninstallTitle(name),
              style: dialogContext.theme.typography.body.lg,
            ),
            const SizedBox(height: Spacing.md),
            Text(l10n.settingsPluginsUninstallMessage),
            const SizedBox(height: Spacing.xl),
            DialogActionRow(
              actions: [
                DialogActionButton(
                  label: l10n.commonCancel,
                  variant: FButtonVariant.ghost,
                  onPress: () => Navigator.of(dialogContext).pop(false),
                ),
                DialogActionButton(
                  label: l10n.settingsPluginsUninstallAction,
                  onPress: () => Navigator.of(dialogContext).pop(true),
                ),
              ],
            ),
          ],
        ),
      ) ??
      false;
  if (!confirmed || !context.mounted) return;
  final removed = await ref
      .read(externalPluginsProvider.notifier)
      .uninstall(record.directory.id);
  ref.invalidate(pluginsListProvider);
  if (context.mounted) {
    await Toast.show(
      context,
      removed
          ? l10n.settingsPluginsUninstallDone
          : l10n.settingsPluginsUninstallFailed,
    );
  }
}

Future<void> _setEnabled(
  BuildContext context,
  WidgetRef ref,
  PluginListEntry entry,
  bool enabled,
) async {
  final l10n = context.l10n;
  final locale = Localizations.localeOf(context).toLanguageTag();

  if (enabled && entry.directory.permissions.isNotEmpty) {
    final confirmed = await _confirmEnable(
      context,
      name: entry.directory.localizedName(locale),
      permissions: entry.directory.permissions,
    );
    if (!confirmed) {
      // Switch may have flipped visually; reload to restore off state.
      ref.invalidate(pluginsListProvider);
      return;
    }
  }

  final externals = ref.read(externalPluginsProvider.notifier);
  if (externals.contains(entry.directory.id)) {
    await externals.setEnabled(entry.directory.id, enabled);
    ref.invalidate(pluginsListProvider);
    return;
  }

  try {
    await unwrapFailure(
      ref
          .read(pluginsRepositoryProvider)
          .saveInstall(
            pluginId: entry.directory.id,
            version: entry.directory.version,
            enabled: enabled,
            ifVersion: entry.install?.revision,
          )
          .run(),
    );
    await syncPluginSkillContributions(
      directory: entry.directory,
      enabled: enabled,
      skills: ref.read(skillsRepositoryProvider),
    );
    await syncPluginConnectorContributions(
      directory: entry.directory,
      enabled: enabled,
      connectors: ref.read(connectorsRepositoryProvider),
    );
    await syncPluginLayoutContributions(
      directory: entry.directory,
      enabled: enabled,
      layouts: ref.read(layoutRepositoryProvider),
    );
    await syncPluginRulesContributions(
      directory: entry.directory,
      enabled: enabled,
    );
    // Switch state is the success feedback (`feedback.md`); no toast on OK.
    ref.invalidate(pluginsListProvider);
    ref.invalidate(skillsListProvider);
    ref.invalidate(connectorsListProvider);
    if (enabled) {
      ref.invalidate(surfaceLayoutsProvider);
    }
  } catch (error) {
    ref.invalidate(pluginsListProvider);
    if (!context.mounted) return;
    await Toast.show(
      context,
      userMessageFromError(
        error,
        fallback: l10n.settingsPluginsToggleFailedToast,
        l10n: l10n,
      ),
    );
  }
}

/// Install-time permission disclosure before enabling (`privacy.md` / plan).
Future<bool> _confirmEnable(
  BuildContext context, {
  required String name,
  required List<PluginPermission> permissions,
}) async {
  final l10n = context.l10n;
  return await showAppDialog<bool>(
        context: context,
        maxWidth: LayoutScaleResolver.dialogStandardMaxWidth,
        builder: (dialogContext) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.settingsPluginsEnableConfirmTitle(name),
              style: dialogContext.theme.typography.body.lg,
            ),
            const SizedBox(height: Spacing.md),
            Text(
              l10n.settingsPluginsPermissionsIntro,
              style: dialogContext.theme.typography.body.sm,
            ),
            const SizedBox(height: Spacing.sm),
            for (final permission in permissions) ...[
              Text(
                '• ${permission.reason}',
                style: dialogContext.theme.typography.body.sm,
              ),
              if (permission.scope.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(left: Spacing.md),
                  child: Text(
                    permission.scope,
                    style: dialogContext.theme.typography.body.xs.copyWith(
                      color: dialogContext.theme.colors.mutedForeground,
                    ),
                  ),
                ),
              const SizedBox(height: Spacing.xs),
            ],
            const SizedBox(height: Spacing.xl),
            DialogActionRow(
              actions: [
                DialogActionButton(
                  label: l10n.commonCancel,
                  variant: FButtonVariant.ghost,
                  onPress: () => Navigator.of(dialogContext).pop(false),
                ),
                DialogActionButton(
                  label: l10n.settingsPluginsEnableConfirmAction,
                  onPress: () => Navigator.of(dialogContext).pop(true),
                ),
              ],
            ),
          ],
        ),
      ) ??
      false;
}
