import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/core/errors/user_message.dart';
import 'package:luminous/core/feedback/toast.dart';
import 'package:luminous/core/l10n/context_l10n.dart';
import 'package:luminous/core/providers/channel.dart';
import 'package:luminous/core/router/app_routes.dart';
import 'package:luminous/core/widgets/auth/required_dialog.dart';
import 'package:luminous/core/widgets/common/control/settings/label.dart';
import 'package:luminous/core/widgets/common/control/settings/tile_group.dart';
import 'package:luminous/core/widgets/common/dialog/dialog_shell.dart';
import 'package:luminous/core/widgets/layout/page_scaffold.dart';
import 'package:luminous/core/widgets/layout/responsive_content_frame.dart';
import 'package:luminous/features/settings/domain/entities/user_settings.dart';
import 'package:luminous/features/settings/presentation/providers/data_access.dart';
import 'package:luminous/features/settings/presentation/providers/user_settings.dart';
import 'package:luminous/features/settings/presentation/routes.dart';
import 'package:luminous/features/settings/presentation/utils/page_padding.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class AssistantBackendSettingsPage extends ConsumerStatefulWidget {
  const AssistantBackendSettingsPage({super.key});

  @override
  ConsumerState<AssistantBackendSettingsPage> createState() =>
      _AssistantBackendSettingsPageState();
}

class _AssistantBackendSettingsPageState
    extends ConsumerState<AssistantBackendSettingsPage> {
  /// Tracks any in-flight PATCH on this page. While true, every toggle is
  /// disabled so two rapid taps cannot both compute "flip false→true" off the
  /// same stale snapshot — the first tap flips this to `true` and the second
  /// tap's tile is disabled before its `onChange`/`onPress` can fire.
  bool _isPatching = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final settingsAsync = ref.watch(userSettingsControllerProvider);
    final settings = settingsAsync.asData?.value;
    final signedIn = settings != null;
    final assistantEnabled = settings?.assistantEnabled ?? false;
    final disabled = _isPatching || settingsAsync.isLoading;
    final contextDisabled = !assistantEnabled || disabled;
    // The server always answers with the *stored* preference (`default` included),
    // so the selected radio is simply what it sent — the client never guesses
    // which concrete engine a `default` resolves to. Engine selection is its own
    // gate: it stays usable while the assistant is off, because it is a
    // preference for the next time the assistant is used, not a data-permission
    // toggle that must degrade with it.
    final effectiveMode =
        settings?.assistantAgentMode ?? AssistantAgentMode.followOperator;
    final engineEnabled = !disabled;

    return PageScaffold(
      title: l10n.settingsAssistantBackendTitle,
      child: SingleChildScrollView(
        child: ResponsiveContentFrame(
          child: Padding(
            padding: EdgeInsets.symmetric(
              vertical: settingsPageVerticalPadding(context),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FTileGroup(
                  style: settingsTileGroup(context.theme),
                  children: [
                    _buildToggleTile(
                      context: context,
                      l10n: l10n,
                      signedIn: signedIn,
                      disabled: disabled,
                      title: l10n.settingsAssistantBackendSummariesTitle,
                      subtitle: l10n.settingsAssistantBackendSummariesSubtitle,
                      value: settings?.digestEnabled ?? false,
                      read: (r) =>
                          r
                              .read(userSettingsControllerProvider)
                              .value
                              ?.digestEnabled ??
                          false,
                      apply: (next) => ref
                          .read(userSettingsControllerProvider.notifier)
                          .setDigestEnabled(next),
                    ),
                    _buildToggleTile(
                      context: context,
                      l10n: l10n,
                      signedIn: signedIn,
                      disabled: disabled,
                      title: l10n.settingsAssistantBackendAssistantTitle,
                      subtitle: l10n.settingsAssistantBackendAssistantSubtitle,
                      value: settings?.assistantEnabled ?? false,
                      read: (r) =>
                          r
                              .read(userSettingsControllerProvider)
                              .value
                              ?.assistantEnabled ??
                          false,
                      apply: (next) => ref
                          .read(userSettingsControllerProvider.notifier)
                          .setAssistantEnabled(next),
                    ),
                    _buildToggleTile(
                      context: context,
                      l10n: l10n,
                      signedIn: signedIn,
                      disabled: disabled,
                      title: l10n.settingsAssistantBackendMemoryTitle,
                      subtitle: l10n.settingsAssistantBackendMemorySubtitle,
                      value: settings?.assistantMemoryEnabled ?? false,
                      read: (r) =>
                          r
                              .read(userSettingsControllerProvider)
                              .value
                              ?.assistantMemoryEnabled ??
                          false,
                      apply: (next) => ref
                          .read(userSettingsControllerProvider.notifier)
                          .setAssistantMemoryEnabled(next),
                    ),
                  ],
                ),
                const SizedBox(height: Spacing.xl),
                SectionLabel(
                  label: l10n.settingsAssistantBackendEngineSectionTitle,
                ),
                SizedBox(height: context.titleContentGap),
                FTileGroup(
                  style: settingsTileGroup(context.theme),
                  children: [
                    FTile(
                      title: FRadio(
                        value:
                            effectiveMode == AssistantAgentMode.followOperator,
                        label: Text(l10n.settingsAssistantBackendEngineDefault),
                        description: Text(
                          l10n.settingsAssistantBackendEngineDefaultSubtitle,
                        ),
                        enabled: engineEnabled,
                        onChange: engineEnabled
                            ? (_) => unawaited(
                                _selectAgentMode(
                                  context: context,
                                  l10n: l10n,
                                  signedIn: signedIn,
                                  mode: AssistantAgentMode.followOperator,
                                ),
                              )
                            : null,
                      ),
                    ),
                    FTile(
                      title: FRadio(
                        value: effectiveMode == AssistantAgentMode.graph,
                        label: Text(l10n.settingsAssistantBackendEngineGraph),
                        description: Text(
                          l10n.settingsAssistantBackendEngineGraphSubtitle,
                        ),
                        enabled: engineEnabled,
                        onChange: engineEnabled
                            ? (_) => unawaited(
                                _selectAgentMode(
                                  context: context,
                                  l10n: l10n,
                                  signedIn: signedIn,
                                  mode: AssistantAgentMode.graph,
                                ),
                              )
                            : null,
                      ),
                    ),
                    FTile(
                      title: FRadio(
                        value: effectiveMode == AssistantAgentMode.deepAgents,
                        label: Text(
                          l10n.settingsAssistantBackendEngineDeepAgents,
                        ),
                        description: Text(
                          l10n.settingsAssistantBackendEngineDeepAgentsSubtitle,
                        ),
                        enabled: engineEnabled,
                        onChange: engineEnabled
                            ? (_) => unawaited(
                                _selectAgentMode(
                                  context: context,
                                  l10n: l10n,
                                  signedIn: signedIn,
                                  mode: AssistantAgentMode.deepAgents,
                                ),
                              )
                            : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: Spacing.xl),
                SectionLabel(label: l10n.settingsLocalModelTitle),
                SizedBox(height: context.titleContentGap),
                FTileGroup(
                  style: settingsTileGroup(context.theme),
                  children: [
                    FTile(
                      key: const Key('settings-models-entry'),
                      title: Text(l10n.modelsTitle),
                      subtitle: Text(l10n.modelsSettingsEntryHint),
                      suffix: const Icon(FLucideIcons.chevronRight),
                      onPress: () =>
                          unawaited(context.push(Routes.settingsModels)),
                    ),
                    FTile(
                      title: Text(l10n.settingsLocalModelEntry),
                      subtitle: Text(l10n.settingsLocalModelEntryHint),
                      suffix: const Icon(FLucideIcons.chevronRight),
                      // Always enabled: the model list is usable whether or not the
                      // server assistant is on — a user evaluating on-device
                      // capability should not have to enable the cloud path first.
                      onPress: () =>
                          const SettingsLocalModelRoute().push(context),
                    ),
                  ],
                ),
                const SizedBox(height: Spacing.xl),
                SectionLabel(
                  label: l10n.settingsAssistantBackendContextSectionTitle,
                ),
                SizedBox(height: context.titleContentGap),
                if (!assistantEnabled)
                  Padding(
                    padding: const EdgeInsets.only(
                      left: Spacing.sm,
                      right: Spacing.sm,
                      bottom: Spacing.md,
                    ),
                    child: Text(
                      l10n.settingsAssistantBackendContextDisabledHint,
                      style: context.theme.typography.body.xs.copyWith(
                        color: SemanticColor.neutral.solid(context),
                      ),
                    ),
                  ),
                FTileGroup(
                  style: settingsTileGroup(context.theme),
                  children: [
                    _buildContextTile(
                      context: context,
                      l10n: l10n,
                      signedIn: signedIn,
                      enabled: !contextDisabled,
                      title: l10n.settingsAssistantBackendContextHealthProfile,
                      subtitle: l10n
                          .settingsAssistantBackendContextHealthProfileSubtitle,
                      value: settings?.assistantContext.healthProfile ?? false,
                      field: _AssistantContextField.healthProfile,
                    ),
                    _buildContextTile(
                      context: context,
                      l10n: l10n,
                      signedIn: signedIn,
                      enabled: !contextDisabled,
                      title: l10n.settingsAssistantBackendContextDailyRecords,
                      subtitle: l10n
                          .settingsAssistantBackendContextDailyRecordsSubtitle,
                      value: settings?.assistantContext.dailyRecords ?? false,
                      field: _AssistantContextField.dailyRecords,
                    ),
                    _buildContextTile(
                      context: context,
                      l10n: l10n,
                      signedIn: signedIn,
                      enabled: !contextDisabled,
                      title: l10n.settingsAssistantBackendContextSleepRecords,
                      subtitle: l10n
                          .settingsAssistantBackendContextSleepRecordsSubtitle,
                      value: settings?.assistantContext.sleepRecords ?? false,
                      field: _AssistantContextField.sleepRecords,
                    ),
                    _buildContextTile(
                      context: context,
                      l10n: l10n,
                      signedIn: signedIn,
                      enabled: !contextDisabled,
                      title:
                          l10n.settingsAssistantBackendContextCurrentMedicines,
                      subtitle: l10n
                          .settingsAssistantBackendContextCurrentMedicinesSubtitle,
                      value:
                          settings?.assistantContext.currentMedicines ?? false,
                      field: _AssistantContextField.currentMedicines,
                    ),
                  ],
                ),
                const SizedBox(height: Spacing.xl),
                SectionLabel(
                  label: l10n.settingsAssistantBackendPrivacySectionTitle,
                ),
                SizedBox(height: context.titleContentGap),
                // Carded like every other block on this page: as bare text the
                // paragraph had no boundary against the switch group above it.
                FCard(
                  child: Padding(
                    padding: const EdgeInsets.all(Spacing.xl),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _privacyNote(
                          context,
                          l10n.settingsAssistantBackendPrivacyMemoryNote,
                        ),
                        const SizedBox(height: Spacing.md),
                        _privacyNote(
                          context,
                          l10n.settingsAssistantBackendPrivacyContextNote,
                        ),
                        const SizedBox(height: Spacing.md),
                        _privacyNote(
                          context,
                          l10n.settingsAssistantBackendPrivacyHistoricalNote,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: Spacing.md),
                FTileGroup(
                  style: settingsTileGroup(context.theme),
                  children: [
                    FTile(
                      key: const Key('settings-assistant-memory-erase'),
                      title: Text(
                        l10n.settingsAssistantBackendMemoryEraseTitle,
                        style: context.theme.typography.body.md.copyWith(
                          color: SemanticColor.destructive.solid(context),
                        ),
                      ),
                      subtitle: Text(
                        l10n.settingsAssistantBackendMemoryEraseSubtitle,
                      ),
                      enabled: signedIn && !disabled,
                      suffix: Icon(
                        SemanticIcons.actionDelete,
                        size: IconSizeTokens.sm,
                        color: SemanticColor.destructive.solid(context),
                      ),
                      onPress: signedIn && !disabled
                          ? () => unawaited(
                              _eraseAssistantMemory(
                                context: context,
                                l10n: l10n,
                                signedIn: signedIn,
                              ),
                            )
                          : null,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// A muted small-text line inside the AI privacy section. Describes what
  /// data (memory points / selected context sources) is sent to the AI and
  /// that turning a switch off never deletes historical data.
  Widget _privacyNote(BuildContext context, String text) {
    return Text(
      text,
      style: context.theme.typography.body.xs.copyWith(
        color: SemanticColor.neutral.solid(context),
      ),
    );
  }

  /// A boolean settings tile whose `onPress` always reads the latest value
  /// from the controller state (via [read]) instead of capturing a build-time
  /// snapshot, so rapid taps cannot flip the same field twice with a stale
  /// value. PATCH failures are surfaced as a toast.
  FTile _buildToggleTile({
    required BuildContext context,
    required AppLocalizations l10n,
    required bool signedIn,
    required bool disabled,
    required String title,
    required String subtitle,
    required bool value,
    required bool Function(WidgetRef ref) read,
    required Future<void> Function(bool next) apply,
  }) {
    return FTile(
      title: Text(title),
      subtitle: Text(subtitle),
      enabled: !disabled,
      onPress: disabled
          ? null
          : () => unawaited(
              _guardedApply(
                context: context,
                l10n: l10n,
                signedIn: signedIn,
                apply: () => apply(!read(ref)),
              ),
            ),
      suffix: FSwitch(
        value: value,
        enabled: !disabled,
        onChange: disabled
            ? null
            : (next) => unawaited(
                _guardedApply(
                  context: context,
                  l10n: l10n,
                  signedIn: signedIn,
                  apply: () => apply(next),
                ),
              ),
      ),
    );
  }

  FTile _buildContextTile({
    required BuildContext context,
    required AppLocalizations l10n,
    required bool signedIn,
    required bool enabled,
    required String title,
    required String subtitle,
    required bool value,
    required _AssistantContextField field,
  }) {
    return FTile(
      title: Text(title),
      subtitle: Text(subtitle),
      enabled: enabled,
      onPress: enabled
          ? () => unawaited(
              _toggleAssistantContextField(
                context: context,
                l10n: l10n,
                signedIn: signedIn,
                field: field,
              ),
            )
          : null,
      suffix: FSwitch(
        value: value,
        enabled: enabled,
        onChange: enabled
            ? (_) => unawaited(
                _toggleAssistantContextField(
                  context: context,
                  l10n: l10n,
                  signedIn: signedIn,
                  field: field,
                ),
              )
            : null,
      ),
    );
  }

  /// Applies a settings patch, returning `true` when the patch succeeded and
  /// `false` when it was skipped (auth required, another patch in flight) or
  /// failed (failure toast already shown here). Callers that need to react to
  /// success (e.g. the context-toggle next-turn toast) branch on the returned
  /// value; generic toggles ignore it.
  Future<bool> _guardedApply({
    required BuildContext context,
    required AppLocalizations l10n,
    required bool signedIn,
    required Future<void> Function() apply,
  }) async {
    if (!signedIn) {
      unawaited(
        pushAuthRequiredRoute(context, Routes.settingsAssistantBackend),
      );
      return false;
    }
    if (_isPatching) return false;
    setState(() => _isPatching = true);
    try {
      await apply();
      return true;
    } catch (error) {
      if (!context.mounted) return false;
      await Toast.show(
        context,
        userMessageFromError(
          error,
          fallback: l10n.settingsSyncFailed,
          l10n: l10n,
        ),
      );
      return false;
    } finally {
      if (mounted) {
        setState(() => _isPatching = false);
      }
    }
  }

  /// Applies the assistant-engine choice.
  ///
  /// No-op when the tapped option is already selected: the backend treats a
  /// PATCH with identical values as a write, which would bump `updatedAt` and
  /// emit a settings change event for a tap that changed nothing.
  Future<void> _selectAgentMode({
    required BuildContext context,
    required AppLocalizations l10n,
    required bool signedIn,
    required AssistantAgentMode mode,
  }) async {
    final current = ref.read(userSettingsControllerProvider).value;
    if (current == null) return;
    if (current.assistantAgentMode == mode) return;

    final applied = await _guardedApply(
      context: context,
      l10n: l10n,
      signedIn: signedIn,
      apply: () => ref
          .read(userSettingsControllerProvider.notifier)
          .setAssistantAgentMode(mode),
    );
    // The runtime is chosen per turn, so a switch does not retroactively
    // change an in-flight or already-answered conversation. Say so on success
    // only — on failure `_guardedApply` already showed the error toast.
    if (applied && context.mounted) {
      await Toast.show(
        context,
        l10n.settingsAssistantBackendEngineChangeNextTurnToast,
      );
    }
  }

  Future<void> _eraseAssistantMemory({
    required BuildContext context,
    required AppLocalizations l10n,
    required bool signedIn,
  }) async {
    if (!signedIn) {
      unawaited(
        pushAuthRequiredRoute(context, Routes.settingsAssistantBackend),
      );
      return;
    }
    if (_isPatching) return;
    final confirmed = await showDangerConfirmationDialog(
      context: context,
      title: l10n.settingsAssistantBackendMemoryEraseConfirmTitle,
      message: l10n.settingsAssistantBackendMemoryEraseConfirmMessage,
      confirmLabel: l10n.settingsAssistantBackendMemoryEraseConfirmAction,
    );
    if (!confirmed || !context.mounted) return;
    setState(() => _isPatching = true);
    try {
      await unwrapFailure(
        ref.read(assistantMemoryRepositoryProvider).clearMemory().run(),
      );
      if (!context.mounted) return;
      await Toast.show(
        context,
        l10n.settingsAssistantBackendMemoryEraseSuccessToast,
      );
    } catch (error) {
      if (!context.mounted) return;
      await Toast.show(
        context,
        userMessageFromError(
          error,
          fallback: l10n.settingsAssistantBackendMemoryEraseFailedToast,
          l10n: l10n,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isPatching = false);
      }
    }
  }

  Future<void> _toggleAssistantContextField({
    required BuildContext context,
    required AppLocalizations l10n,
    required bool signedIn,
    required _AssistantContextField field,
  }) async {
    if (!signedIn) {
      unawaited(
        pushAuthRequiredRoute(context, Routes.settingsAssistantBackend),
      );
      return;
    }
    // Read the freshest snapshot at click time. Combined with the
    // `_isPatching`-driven disable above, this guarantees that even two taps
    // in quick succession cannot both compute "flip false→true" off the same
    // stale snapshot: the first tap flips `_isPatching` to true and the
    // second tap's tile is disabled before it can fire.
    final current = ref.read(userSettingsControllerProvider).value;
    if (current == null) return;
    final ctx = current.assistantContext;
    final patch = switch (field) {
      _AssistantContextField.healthProfile => AssistantContextPatch(
        healthProfile: !ctx.healthProfile,
        dailyRecords: ctx.dailyRecords,
        sleepRecords: ctx.sleepRecords,
        currentMedicines: ctx.currentMedicines,
      ),
      _AssistantContextField.dailyRecords => AssistantContextPatch(
        healthProfile: ctx.healthProfile,
        dailyRecords: !ctx.dailyRecords,
        sleepRecords: ctx.sleepRecords,
        currentMedicines: ctx.currentMedicines,
      ),
      _AssistantContextField.sleepRecords => AssistantContextPatch(
        healthProfile: ctx.healthProfile,
        dailyRecords: ctx.dailyRecords,
        sleepRecords: !ctx.sleepRecords,
        currentMedicines: ctx.currentMedicines,
      ),
      _AssistantContextField.currentMedicines => AssistantContextPatch(
        healthProfile: ctx.healthProfile,
        dailyRecords: ctx.dailyRecords,
        sleepRecords: ctx.sleepRecords,
        currentMedicines: !ctx.currentMedicines,
      ),
    };
    final applied = await _guardedApply(
      context: context,
      l10n: l10n,
      signedIn: signedIn,
      apply: () => ref
          .read(userSettingsControllerProvider.notifier)
          .setAssistantContext(patch),
    );
    // The change only takes effect from the next conversation; historical
    // messages keep their already-injected context. Only surface this on
    // success — on failure `_guardedApply` already showed the error toast.
    if (applied && context.mounted) {
      await Toast.show(
        context,
        l10n.settingsAssistantBackendContextChangeNextTurnToast,
      );
    }
  }
}

/// Identifies a single field inside [AssistantContextSettings] so callers can
/// request a toggle without having to construct a full [AssistantContextPatch]
/// at build time (which is what caused the stale-snapshot bug).
enum _AssistantContextField {
  healthProfile,
  dailyRecords,
  sleepRecords,
  currentMedicines,
}
