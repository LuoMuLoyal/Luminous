import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/core/errors/user_message.dart';
import 'package:luminous/core/feedback/toast.dart';
import 'package:luminous/core/providers/channel.dart';
import 'package:luminous/core/widgets/common/feedback/skeleton.dart';
import 'package:luminous/core/widgets/common/feedback/state_message.dart';
import 'package:luminous/core/widgets/layout/page_scaffold.dart';
import 'package:luminous/features/settings/domain/entities/plugin.dart';
import 'package:luminous/features/settings/presentation/providers/data_access.dart';
import 'package:luminous/features/settings/presentation/providers/plugins/list.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:settings_ui/settings_ui.dart';

/// Official plugin directory as a grouped Settings list (Apple HIG).
///
/// Switches live only in list rows (`toggles.md`); section copy is a footer on
/// the last tile (`settings.md` / iOS grouped style); row secondary text uses
/// [SettingsTile.titleDescription] so the card stays one group.
class PluginsSettingsPage extends ConsumerWidget {
  const PluginsSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final asyncList = ref.watch(pluginsListProvider);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final scheme = Theme.of(context).colorScheme;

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
                      titleDescription: Text(
                        _rowSecondary(l10n, locale, items[i]),
                      ),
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
            ],
          );
        },
      ),
    );
  }

  /// One short secondary line under the title — not a multi-line blurb.
  static String _rowSecondary(
    AppLocalizations l10n,
    String locale,
    PluginListEntry entry,
  ) {
    final description = entry.directory.localizedDescription(locale);
    if (description != null && description.isNotEmpty) {
      return description;
    }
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

Future<void> _setEnabled(
  BuildContext context,
  WidgetRef ref,
  PluginListEntry entry,
  bool enabled,
) async {
  final l10n = AppLocalizations.of(context)!;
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
    // Switch state is the success feedback (`feedback.md`); no toast on OK.
    ref.invalidate(pluginsListProvider);
  } catch (error) {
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
