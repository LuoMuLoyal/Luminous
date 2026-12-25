import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/core/errors/user_message.dart';
import 'package:luminous/core/l10n/context_l10n.dart';
import 'package:luminous/core/router/app_routes.dart';
import 'package:luminous/core/widgets/common/feedback/skeleton.dart';
import 'package:luminous/core/widgets/common/feedback/state_message.dart';
import 'package:luminous/core/widgets/layout/page_scaffold.dart';
import 'package:luminous/features/channels/domain/entities/channel.dart';
import 'package:luminous/features/channels/presentation/providers/list.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:settings_ui/settings_ui.dart';

/// Official IM channel catalog (QwenPaw-shaped list, Apple HIG Settings chrome).
///
/// Rows navigate to detail for pairing / bindings (`settings.md` infrequent
/// options; `lists-and-tables.md` grouped list). Switches stay off this list —
/// enable lives with the sidecar, not a silent host toggle (`toggles.md`).
class ChannelsSettingsPage extends ConsumerWidget {
  const ChannelsSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final asyncList = ref.watch(channelsListProvider);
    final locale = Localizations.localeOf(context).toLanguageTag();

    return PageScaffold(
      title: l10n.settingsChannelsTitle,
      child: asyncList.when(
        loading: () => const StateSkeletonView(
          blocks: <StateSkeletonBlock>[
            StateSkeletonBlock(height: 64),
            StateSkeletonBlock(height: 64),
          ],
        ),
        error: (error, _) => StateErrorView(
          title: l10n.settingsChannelsLoadErrorTitle,
          description: userMessageFromError(
            error,
            fallback: l10n.settingsChannelsLoadErrorDescription,
            l10n: l10n,
          ),
          icon: SemanticIcons.statusWarning,
          tone: StateTone.danger,
          actionLabel: l10n.commonRetry,
          onAction: () => ref.invalidate(channelsListProvider),
        ),
        data: (items) {
          if (items.isEmpty) {
            return StateMessageView(
              title: l10n.settingsChannelsEmptyTitle,
              description: l10n.settingsChannelsEmptyDescription,
              icon: SemanticIcons.settingsChannel,
            );
          }
          return SettingsList(
            applicationType: ApplicationType.both,
            sections: [
              SettingsSection(
                title: Text(l10n.settingsChannelsSectionTitle),
                tiles: [
                  for (var i = 0; i < items.length; i++)
                    SettingsTile.navigation(
                      key: Key('settings-channel-row-${items[i].directory.id}'),
                      leading: Icon(
                        SemanticIcons.settingsChannel,
                        color: items[i].bindingCount > 0
                            ? Theme.of(context).colorScheme.primary
                            : Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      title: Text(items[i].directory.localizedName(locale)),
                      titleDescription: Text(_rowSecondary(l10n, items[i])),
                      description: i == items.length - 1
                          ? Text(l10n.settingsChannelsDescription)
                          : null,
                      onPressed: (context) => unawaited(
                        context.push(
                          '${Routes.settingsChannels}/${items[i].directory.id}',
                        ),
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

  static String _rowSecondary(AppLocalizations l10n, ChannelListEntry entry) {
    final count = entry.bindingCount;
    final bound = count == 0
        ? l10n.settingsChannelsStatusUnbound
        : l10n.settingsChannelsStatusBound(count);
    final bot = entry.botEnabled
        ? l10n.settingsChannelsStatusBotOn
        : l10n.settingsChannelsStatusBotOff;
    return '$bot · $bound · v${entry.directory.version}';
  }
}
