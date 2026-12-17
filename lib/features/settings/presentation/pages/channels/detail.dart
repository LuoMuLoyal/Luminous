import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/core/errors/user_message.dart';
import 'package:luminous/core/feedback/toast.dart';
import 'package:luminous/core/providers/channel.dart';
import 'package:luminous/core/widgets/common/dialog/dialog_shell.dart';
import 'package:luminous/core/widgets/common/dialog/sheet_drag_handle.dart';
import 'package:luminous/core/widgets/common/feedback/skeleton.dart';
import 'package:luminous/core/widgets/common/feedback/state_message.dart';
import 'package:luminous/core/widgets/layout/page_scaffold.dart';
import 'package:luminous/features/settings/domain/entities/channel.dart';
import 'package:luminous/features/settings/presentation/providers/channels/list.dart';
import 'package:luminous/features/settings/presentation/providers/data_access.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:settings_ui/settings_ui.dart';

/// One IM channel: bindings + pairing (QwenPaw channel card → HIG Settings).
class ChannelDetailPage extends ConsumerWidget {
  const ChannelDetailPage({required this.id, super.key});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final asyncEntry = ref.watch(channelDetailProvider(id));
    final locale = Localizations.localeOf(context).toLanguageTag();

    return PageScaffold(
      title: l10n.settingsChannelsDetailTitle,
      actions: [
        FButton(
          variant: FButtonVariant.ghost,
          onPress: () => unawaited(_showPairSheet(context, ref, id)),
          child: Text(l10n.settingsChannelsPairAction),
        ),
      ],
      child: asyncEntry.when(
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
          onAction: () => ref.invalidate(channelDetailProvider(id)),
        ),
        data: (entry) {
          if (entry == null) {
            return StateMessageView(
              title: l10n.settingsChannelsMissingTitle,
              description: l10n.settingsChannelsMissingDescription,
              icon: SemanticIcons.settingsChannel,
            );
          }
          final name = entry.directory.localizedName(locale);
          final bindings = entry.bindings;
          return SettingsList(
            applicationType: ApplicationType.both,
            sections: [
              SettingsSection(
                title: Text(l10n.settingsChannelsAboutSection),
                tiles: [
                  SettingsTile(
                    title: Text(name),
                    value: Text('v${entry.directory.version}'),
                    description: Text(
                      '${entry.directory.id} · ${l10n.settingsChannelsAboutFooter}',
                    ),
                  ),
                ],
              ),
              SettingsSection(
                title: Text(l10n.settingsChannelsBindingsSection),
                tiles: [
                  if (bindings.isEmpty)
                    SettingsTile.navigation(
                      title: Text(l10n.settingsChannelsBindingsEmptyTitle),
                      titleDescription: Text(
                        l10n.settingsChannelsBindingsEmptyDescription,
                      ),
                      description: Text(l10n.settingsChannelsPairHint),
                      onPressed: (context) =>
                          unawaited(_showPairSheet(context, ref, id)),
                    )
                  else
                    for (var i = 0; i < bindings.length; i++)
                      SettingsTile.navigation(
                        key: Key('settings-channel-binding-${bindings[i].id}'),
                        title: Text(bindings[i].platformUserId),
                        titleDescription: Text(
                          bindings[i].enabled
                              ? l10n.settingsChannelsBindingEnabled
                              : l10n.settingsChannelsBindingDisabled,
                        ),
                        description: i == bindings.length - 1
                            ? Text(l10n.settingsChannelsBindingsFooter)
                            : null,
                        onPressed: (context) =>
                            unawaited(_unbind(context, ref, bindings[i])),
                      ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

Future<void> _unbind(
  BuildContext context,
  WidgetRef ref,
  ChannelBinding binding,
) async {
  final l10n = AppLocalizations.of(context)!;
  final confirmed = await showDangerConfirmationDialog(
    context: context,
    title: l10n.settingsChannelsUnbindConfirmTitle,
    message: l10n.settingsChannelsUnbindConfirmMessage,
    confirmLabel: l10n.settingsChannelsUnbindAction,
  );
  if (!confirmed || !context.mounted) return;

  try {
    await unwrapFailure(
      ref.read(channelsRepositoryProvider).deleteBinding(binding.id).run(),
    );
    ref.invalidate(channelsListProvider);
    if (!context.mounted) return;
    await Toast.show(context, l10n.settingsChannelsUnbindDoneToast);
  } catch (error) {
    if (!context.mounted) return;
    await Toast.show(
      context,
      userMessageFromError(
        error,
        fallback: l10n.settingsChannelsUnbindFailedToast,
        l10n: l10n,
      ),
    );
  }
}

Future<void> _showPairSheet(
  BuildContext context,
  WidgetRef ref,
  String channelId,
) async {
  await showFSheet<void>(
    context: context,
    side: FLayout.btt,
    mainAxisMaxRatio: 0.6,
    builder: (sheetContext) => _ChannelPairSheet(channelId: channelId),
  );
}

class _ChannelPairSheet extends ConsumerStatefulWidget {
  const _ChannelPairSheet({required this.channelId});

  final String channelId;

  @override
  ConsumerState<_ChannelPairSheet> createState() => _ChannelPairSheetState();
}

class _ChannelPairSheetState extends ConsumerState<_ChannelPairSheet> {
  ChannelPairingCode? _code;
  Object? _loadError;
  var _loading = true;

  @override
  void initState() {
    super.initState();
    unawaited(_loadCode());
  }

  Future<void> _loadCode() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    final either = await ref
        .read(channelsRepositoryProvider)
        .createPairingCode(channel: widget.channelId)
        .run();
    if (!mounted) return;
    either.fold(
      (failure) {
        setState(() {
          _loading = false;
          _loadError = failure;
          _code = null;
        });
      },
      (value) {
        setState(() {
          _loading = false;
          _code = value;
        });
        unawaited(Clipboard.setData(ClipboardData(text: value.code)));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final expires = _code?.expiresAt.toLocal();
    final expiresLabel = expires == null
        ? ''
        : l10n.settingsChannelsPairExpiresLabel(
            '${expires.hour.toString().padLeft(2, '0')}:'
            '${expires.minute.toString().padLeft(2, '0')}',
          );
    final sample = _code == null
        ? ''
        : l10n.settingsChannelsPairSample(_code!.code);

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
          mainAxisSize: MainAxisSize.min,
          children: [
            const Center(child: SheetDragHandle()),
            Text(
              l10n.settingsChannelsPairSheetTitle,
              style: context.theme.typography.display.sm,
            ),
            const SizedBox(height: Spacing.md),
            Text(
              l10n.settingsChannelsPairSheetHint,
              style: context.theme.typography.body.sm.copyWith(
                color: SemanticColor.neutral.solid(context),
              ),
            ),
            const SizedBox(height: Spacing.xl),
            if (_loading)
              const Center(child: FCircularProgress())
            else if (_loadError != null)
              StateErrorView(
                title: l10n.settingsChannelsPairFailedToast,
                description: userMessageFromError(
                  _loadError!,
                  fallback: l10n.settingsChannelsLoadErrorDescription,
                  l10n: l10n,
                ),
                icon: SemanticIcons.statusWarning,
                tone: StateTone.danger,
                actionLabel: l10n.settingsChannelsPairRefreshAction,
                onAction: () => unawaited(_loadCode()),
              )
            else if (_code != null) ...[
              Text(
                l10n.settingsChannelsPairCodeLabel,
                style: context.theme.typography.body.sm.copyWith(
                  color: SemanticColor.neutral.solid(context),
                ),
              ),
              const SizedBox(height: Spacing.sm),
              SelectableText(
                _code!.code,
                style: context.theme.typography.display.md,
              ),
              if (expiresLabel.isNotEmpty) ...[
                const SizedBox(height: Spacing.sm),
                Text(
                  expiresLabel,
                  style: context.theme.typography.body.xs.copyWith(
                    color: SemanticColor.neutral.solid(context),
                  ),
                ),
              ],
              const SizedBox(height: Spacing.lg),
              Text(
                l10n.settingsChannelsPairImHint,
                style: context.theme.typography.body.sm.copyWith(
                  color: SemanticColor.neutral.solid(context),
                ),
              ),
              const SizedBox(height: Spacing.xs),
              SelectableText(
                sample,
                style: context.theme.typography.body.md.copyWith(
                  fontFamily: 'monospace',
                ),
              ),
            ],
            const SizedBox(height: Spacing.xl),
            Row(
              children: [
                FButton(
                  variant: FButtonVariant.ghost,
                  onPress: _loading ? null : () => unawaited(_loadCode()),
                  child: Text(l10n.settingsChannelsPairRefreshAction),
                ),
                const Spacer(),
                FButton(
                  onPress: () {
                    ref.invalidate(channelsListProvider);
                    Navigator.of(context).pop();
                  },
                  child: Text(l10n.settingsChannelsPairDoneAction),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
