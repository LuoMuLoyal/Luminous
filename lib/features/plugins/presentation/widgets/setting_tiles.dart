import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/core/l10n/context_l10n.dart';
import 'package:luminous/core/widgets/common/control/settings/selected.dart';
import 'package:luminous/core/widgets/common/control/settings/tile_group.dart';
import 'package:luminous/core/widgets/common/dialog/dialog_shell.dart';
import 'package:luminous/features/plugins/domain/entities/plugin.dart';
import 'package:luminous/features/plugins/presentation/providers/data_access.dart';
import 'package:luminous/features/plugins/presentation/providers/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:settings_ui/settings_ui.dart';

/// Builds one grouped Settings section per enabled plugin that declares
/// settings.
SettingsSection buildPluginSettingsSection({
  required BuildContext context,
  required WidgetRef ref,
  required PluginListEntry entry,
}) {
  final plugin = entry.directory;
  final settings = plugin.contributions.settings;
  final locale = Localizations.localeOf(context).toLanguageTag();
  final store = ref.watch(pluginSettingsStoreProvider);
  return SettingsSection(
    key: ValueKey('plugin-settings-${plugin.id}'),
    title: Text(plugin.localizedName(locale)),
    tiles: [
      for (var i = 0; i < settings.length; i++)
        _buildTile(
          context: context,
          ref: ref,
          plugin: plugin,
          setting: settings[i],
          locale: locale,
          store: store,
          last: i == settings.length - 1,
        ),
    ],
  );
}

AbstractSettingsTile _buildTile({
  required BuildContext context,
  required WidgetRef ref,
  required PluginDirectoryItem plugin,
  required PluginSettingContribution setting,
  required String locale,
  required PluginSettingsStore store,
  required bool last,
}) {
  final l10n = context.l10n;
  final title = _localized(setting.title, locale);
  final description = setting.description == null
      ? null
      : Text(_localized(setting.description!, locale));
  final current = store.read(plugin.id, setting);
  final key = Key('plugin-setting-${plugin.id}-${setting.key}');
  Future<void> write(Object? value) async {
    await ref
        .read(pluginSettingsStoreProvider)
        .write(plugin.id, setting, value);
    ref.read(pluginSettingsRevisionProvider.notifier).bump();
  }

  switch (setting.type) {
    case 'boolean':
      return SettingsTile.switchTile(
        key: key,
        title: Text(title),
        titleDescription: description,
        initialValue: current == true,
        description: last ? null : description,
        onToggle: (value) => unawaited(write(value)),
      );
    case 'select':
      final selected = current?.toString();
      final label = _optionLabel(setting, selected, locale) ?? '—';
      return SettingsTile.navigation(
        key: key,
        title: Text(title),
        titleDescription: description,
        value: Text(label),
        onPressed: (_) => unawaited(
          _pickOption(
            context: context,
            ref: ref,
            plugin: plugin,
            setting: setting,
            locale: locale,
            write: write,
          ),
        ),
      );
    default:
      final value = current?.toString() ?? '';
      return SettingsTile.navigation(
        key: key,
        title: Text(title),
        titleDescription: description,
        value: Text(value.isEmpty ? l10n.settingsPluginsSettingUnset : value),
        onPressed: (_) => unawaited(
          _editValue(
            context: context,
            setting: setting,
            title: title,
            current: current,
            write: write,
          ),
        ),
      );
  }
}

Future<void> _pickOption({
  required BuildContext context,
  required WidgetRef ref,
  required PluginDirectoryItem plugin,
  required PluginSettingContribution setting,
  required String locale,
  required Future<void> Function(Object? value) write,
}) async {
  final selected = await showAppDialog<String>(
    context: context,
    builder: (dialogContext) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _localized(setting.title, locale),
          style: dialogContext.theme.typography.body.lg,
        ),
        const SizedBox(height: Spacing.md),
        FTileGroup(
          style: settingsTileGroup(dialogContext.theme),
          children: [
            for (final option in setting.options)
              FTile(
                title: Text(_localized(option.label, locale)),
                suffix: SelectedMark(
                  isSelected:
                      option.value ==
                      ref
                          .read(pluginSettingsStoreProvider)
                          .read(plugin.id, setting)
                          ?.toString(),
                ),
                onPress: () => Navigator.of(dialogContext).pop(option.value),
              ),
          ],
        ),
      ],
    ),
  );
  if (selected == null) return;
  await write(selected);
}

Future<void> _editValue({
  required BuildContext context,
  required PluginSettingContribution setting,
  required String title,
  required Object? current,
  required Future<void> Function(Object? value) write,
}) async {
  final value = await showAppDialog<String>(
    context: context,
    builder: (dialogContext) => _SettingTextDialog(
      title: title,
      initialValue: current?.toString() ?? '',
      isNumber: setting.type == 'number',
    ),
  );
  if (value == null) return;
  if (setting.type == 'number') {
    final parsed = num.tryParse(value);
    if (parsed == null) return;
    await write(parsed);
  } else {
    await write(value);
  }
}

class _SettingTextDialog extends StatefulWidget {
  const _SettingTextDialog({
    required this.title,
    required this.initialValue,
    required this.isNumber,
  });

  final String title;
  final String initialValue;
  final bool isNumber;

  @override
  State<_SettingTextDialog> createState() => _SettingTextDialogState();
}

class _SettingTextDialogState extends State<_SettingTextDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.title, style: context.theme.typography.body.lg),
        const SizedBox(height: Spacing.md),
        FTextField(
          control: FTextFieldControl.managed(controller: _controller),
          label: Text(widget.title),
          keyboardType: widget.isNumber
              ? TextInputType.number
              : TextInputType.text,
        ),
        const SizedBox(height: Spacing.xl),
        DialogActionRow(
          actions: [
            DialogActionButton(
              label: l10n.commonCancel,
              variant: FButtonVariant.ghost,
              onPress: () => Navigator.of(context).pop(),
            ),
            DialogActionButton(
              label: l10n.commonConfirm,
              onPress: () => Navigator.of(context).pop(_controller.text.trim()),
            ),
          ],
        ),
      ],
    );
  }
}

String _localized(Map<String, String> map, String locale) =>
    map[locale] ??
    map['zh-CN'] ??
    map['en-US'] ??
    (map.isEmpty ? '' : map.values.first);

String? _optionLabel(
  PluginSettingContribution setting,
  String? value,
  String locale,
) {
  if (value == null) return null;
  for (final option in setting.options) {
    if (option.value == value) return _localized(option.label, locale);
  }
  return value;
}
