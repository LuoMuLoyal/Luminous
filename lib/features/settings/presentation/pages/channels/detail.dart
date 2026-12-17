import 'dart:async';
import 'dart:convert';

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
          final bot = entry.bot;
          final enabled = bot?.enabled ?? false;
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
                title: Text(l10n.settingsChannelsBotSection),
                tiles: [
                  SettingsTile.switchTile(
                    title: Text(l10n.settingsChannelsBotEnabledTitle),
                    titleDescription: Text(
                      bot?.hasSecrets == true
                          ? l10n.settingsChannelsBotSecretsPresent
                          : l10n.settingsChannelsBotSecretsMissing,
                    ),
                    initialValue: enabled,
                    onToggle: (value) =>
                        unawaited(_setBotEnabled(context, ref, id, bot, value)),
                  ),
                  SettingsTile.navigation(
                    title: Text(l10n.settingsChannelsBotConfigTitle),
                    titleDescription: Text(
                      l10n.settingsChannelsBotConfigSubtitle,
                    ),
                    description: Text(l10n.settingsChannelsBotSectionFooter),
                    onPressed: (context) =>
                        unawaited(_showBotConfigSheet(context, ref, id, bot)),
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
              if (bindings.isNotEmpty)
                SettingsSection(
                  title: Text(l10n.settingsChannelsOutboundSection),
                  tiles: [
                    for (var i = 0; i < bindings.length; i++)
                      SettingsTile.navigation(
                        key: Key('settings-channel-send-${bindings[i].id}'),
                        title: Text(l10n.settingsChannelsOutboundSendTitle),
                        titleDescription: Text(bindings[i].platformUserId),
                        description: i == bindings.length - 1
                            ? Text(l10n.settingsChannelsOutboundSectionFooter)
                            : null,
                        onPressed: (context) => unawaited(
                          _showSendSheet(context, ref, id, bindings[i]),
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
}

Future<void> _setBotEnabled(
  BuildContext context,
  WidgetRef ref,
  String channelId,
  ChannelBot? bot,
  bool enabled,
) async {
  final l10n = AppLocalizations.of(context)!;
  try {
    await unwrapFailure(
      ref
          .read(channelsRepositoryProvider)
          .saveBot(channel: channelId, enabled: enabled, config: bot?.config)
          .run(),
    );
    ref.invalidate(channelsListProvider);
  } catch (error) {
    if (!context.mounted) return;
    await Toast.show(
      context,
      userMessageFromError(
        error,
        fallback: l10n.settingsChannelsBotSaveFailedToast,
        l10n: l10n,
      ),
    );
  }
}

Future<void> _showBotConfigSheet(
  BuildContext context,
  WidgetRef ref,
  String channelId,
  ChannelBot? bot,
) async {
  await showFSheet<void>(
    context: context,
    side: FLayout.btt,
    mainAxisMaxRatio: 0.85,
    builder: (sheetContext) =>
        _ChannelBotConfigSheet(channelId: channelId, bot: bot),
  );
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

Future<void> _showSendSheet(
  BuildContext context,
  WidgetRef ref,
  String channelId,
  ChannelBinding binding,
) async {
  await showFSheet<void>(
    context: context,
    side: FLayout.btt,
    mainAxisMaxRatio: 0.7,
    builder: (sheetContext) =>
        _ChannelSendSheet(channelId: channelId, binding: binding),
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

class _ChannelBotConfigSheet extends ConsumerStatefulWidget {
  const _ChannelBotConfigSheet({required this.channelId, required this.bot});

  final String channelId;
  final ChannelBot? bot;

  @override
  ConsumerState<_ChannelBotConfigSheet> createState() =>
      _ChannelBotConfigSheetState();
}

class _ChannelBotConfigSheetState
    extends ConsumerState<_ChannelBotConfigSheet> {
  late final TextEditingController _secretsController;
  late final TextEditingController _configController;
  var _saving = false;
  var _clearSecrets = false;

  @override
  void initState() {
    super.initState();
    _secretsController = TextEditingController();
    final config = widget.bot?.config;
    _configController = TextEditingController(
      text: config == null || config.isEmpty
          ? '{\n}\n'
          : const JsonEncoder.withIndent('  ').convert(config),
    );
  }

  @override
  void dispose() {
    _secretsController.dispose();
    _configController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    Map<String, String>? secrets;
    Map<String, Object>? config;
    String? validationError;
    final secretsRaw = _secretsController.text.trim();
    if (secretsRaw.isNotEmpty) {
      try {
        final decoded = jsonDecode(secretsRaw);
        if (decoded is! Map) {
          validationError = l10n.settingsChannelsBotSecretsInvalid;
        } else {
          secrets = <String, String>{
            for (final entry in decoded.entries)
              entry.key.toString(): entry.value.toString(),
          };
        }
      } on FormatException {
        validationError = l10n.settingsChannelsBotSecretsInvalid;
      }
    }
    final configRaw = _configController.text.trim();
    if (validationError == null && configRaw.isNotEmpty) {
      try {
        final decoded = jsonDecode(configRaw);
        if (decoded is! Map) {
          validationError = l10n.settingsChannelsBotConfigInvalid;
        } else {
          config = <String, Object>{
            for (final entry in decoded.entries)
              if (entry.value != null)
                entry.key.toString(): entry.value as Object,
          };
        }
      } on FormatException {
        validationError = l10n.settingsChannelsBotConfigInvalid;
      }
    }
    if (validationError != null) {
      await Toast.show(context, validationError);
      return;
    }

    setState(() => _saving = true);
    try {
      await unwrapFailure(
        ref
            .read(channelsRepositoryProvider)
            .saveBot(
              channel: widget.channelId,
              enabled: widget.bot?.enabled ?? false,
              secrets: secrets,
              clearSecrets: _clearSecrets ? true : null,
              config: config,
            )
            .run(),
      );
      ref.invalidate(channelsListProvider);
      if (!mounted) return;
      Navigator.of(context).pop();
      await Toast.show(context, l10n.settingsChannelsBotSaveDoneToast);
    } catch (error) {
      if (!mounted) return;
      await Toast.show(
        context,
        userMessageFromError(
          error,
          fallback: l10n.settingsChannelsBotSaveFailedToast,
          l10n: l10n,
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          Spacing.xl,
          Spacing.lg,
          Spacing.xl,
          Spacing.xl,
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Center(child: SheetDragHandle()),
              Text(
                l10n.settingsChannelsBotConfigSheetTitle,
                style: context.theme.typography.display.sm,
              ),
              const SizedBox(height: Spacing.sm),
              Text(
                l10n.settingsChannelsBotConfigSheetHint,
                style: context.theme.typography.body.sm.copyWith(
                  color: SemanticColor.neutral.solid(context),
                ),
              ),
              const SizedBox(height: Spacing.lg),
              FTextField(
                control: FTextFieldControl.managed(
                  controller: _secretsController,
                ),
                label: Text(l10n.settingsChannelsBotSecretsLabel),
                hint: l10n.settingsChannelsBotSecretsHint,
                minLines: 4,
                maxLines: 6,
              ),
              const SizedBox(height: Spacing.sm),
              Row(
                children: [
                  FCheckbox(
                    value: _clearSecrets,
                    onChange: (value) => setState(() => _clearSecrets = value),
                  ),
                  const SizedBox(width: Spacing.sm),
                  Expanded(
                    child: Text(
                      l10n.settingsChannelsBotClearSecrets,
                      style: context.theme.typography.body.sm,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: Spacing.lg),
              FTextField(
                control: FTextFieldControl.managed(
                  controller: _configController,
                ),
                label: Text(l10n.settingsChannelsBotConfigLabel),
                hint: l10n.settingsChannelsBotConfigHint,
                minLines: 4,
                maxLines: 8,
              ),
              const SizedBox(height: Spacing.xl),
              Row(
                children: [
                  FButton(
                    variant: FButtonVariant.ghost,
                    onPress: _saving ? null : () => Navigator.of(context).pop(),
                    child: Text(l10n.commonCancel),
                  ),
                  const Spacer(),
                  FButton(
                    onPress: _saving ? null : () => unawaited(_save()),
                    child: Text(l10n.settingsChannelsBotSaveAction),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChannelSendSheet extends ConsumerStatefulWidget {
  const _ChannelSendSheet({required this.channelId, required this.binding});

  final String channelId;
  final ChannelBinding binding;

  @override
  ConsumerState<_ChannelSendSheet> createState() => _ChannelSendSheetState();
}

class _ChannelSendSheetState extends ConsumerState<_ChannelSendSheet> {
  late final TextEditingController _textController;
  var _sending = false;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController();
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final l10n = AppLocalizations.of(context)!;
    final text = _textController.text.trim();
    if (text.isEmpty) {
      await Toast.show(context, l10n.settingsChannelsOutboundEmptyToast);
      return;
    }
    setState(() => _sending = true);
    try {
      await unwrapFailure(
        ref
            .read(channelsRepositoryProvider)
            .sendMessage(
              channel: widget.channelId,
              bindingId: widget.binding.id,
              text: text,
            )
            .run(),
      );
      if (!mounted) return;
      Navigator.of(context).pop();
      await Toast.show(context, l10n.settingsChannelsOutboundDoneToast);
    } catch (error) {
      if (!mounted) return;
      await Toast.show(
        context,
        userMessageFromError(
          error,
          fallback: l10n.settingsChannelsOutboundFailedToast,
          l10n: l10n,
        ),
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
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
              l10n.settingsChannelsOutboundSheetTitle,
              style: context.theme.typography.display.sm,
            ),
            const SizedBox(height: Spacing.sm),
            Text(
              l10n.settingsChannelsOutboundSheetHint(
                widget.binding.platformUserId,
              ),
              style: context.theme.typography.body.sm.copyWith(
                color: SemanticColor.neutral.solid(context),
              ),
            ),
            const SizedBox(height: Spacing.lg),
            FTextField(
              control: FTextFieldControl.managed(controller: _textController),
              label: Text(l10n.settingsChannelsOutboundTextLabel),
              hint: l10n.settingsChannelsOutboundTextHint,
              minLines: 3,
              maxLines: 6,
            ),
            const SizedBox(height: Spacing.xl),
            Row(
              children: [
                FButton(
                  variant: FButtonVariant.ghost,
                  onPress: _sending ? null : () => Navigator.of(context).pop(),
                  child: Text(l10n.commonCancel),
                ),
                const Spacer(),
                FButton(
                  onPress: _sending ? null : () => unawaited(_send()),
                  child: Text(l10n.settingsChannelsOutboundSendAction),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
