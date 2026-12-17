import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/core/errors/user_message.dart';
import 'package:luminous/core/widgets/common/control/settings/tile_group.dart';
import 'package:luminous/core/widgets/common/dialog/sheet_drag_handle.dart';
import 'package:luminous/core/widgets/common/feedback/skeleton.dart';
import 'package:luminous/core/widgets/common/feedback/state_message.dart';
import 'package:luminous/core/widgets/layout/page_scaffold.dart';
import 'package:luminous/core/widgets/layout/responsive_content_frame.dart';
import 'package:luminous/features/settings/domain/entities/runner.dart';
import 'package:luminous/features/settings/presentation/providers/data_access.dart';
import 'package:luminous/features/settings/presentation/providers/runners/list.dart';
import 'package:luminous/features/settings/presentation/routes.dart';
import 'package:luminous/features/settings/presentation/utils/page_padding.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Paired lucent-runner devices: list + brief pairing sheet (Apple HIG settings).
class RunnersSettingsPage extends ConsumerWidget {
  const RunnersSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final asyncList = ref.watch(runnersListProvider);

    return PageScaffold(
      title: l10n.settingsRunnersTitle,
      actions: [
        FButton(
          variant: FButtonVariant.ghost,
          onPress: () => unawaited(_showPairSheet(context, ref)),
          child: Text(l10n.settingsRunnersPairAction),
        ),
      ],
      child: asyncList.when(
        loading: () => const StateSkeletonView(
          blocks: <StateSkeletonBlock>[
            StateSkeletonBlock(height: 64),
            StateSkeletonBlock(height: 64),
          ],
        ),
        error: (error, _) => StateErrorView(
          title: l10n.settingsRunnersLoadErrorTitle,
          description: userMessageFromError(
            error,
            fallback: l10n.settingsRunnersLoadErrorDescription,
            l10n: l10n,
          ),
          icon: SemanticIcons.statusWarning,
          tone: StateTone.danger,
          actionLabel: l10n.commonRetry,
          onAction: () => ref.invalidate(runnersListProvider),
        ),
        data: (items) {
          if (items.isEmpty) {
            return StateMessageView(
              title: l10n.settingsRunnersEmptyTitle,
              description: l10n.settingsRunnersEmptyDescription,
              icon: SemanticIcons.settingsRunner,
              actionLabel: l10n.settingsRunnersPairAction,
              onAction: () => unawaited(_showPairSheet(context, ref)),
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
                        l10n.settingsRunnersDescription,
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
                            key: Key('settings-runner-row-${item.id}'),
                            title: Text(item.displayName),
                            subtitle: Text(
                              _subtitle(l10n, item),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            prefix: Icon(
                              SemanticIcons.settingsRunner,
                              color: item.online
                                  ? SemanticColor.primary.solid(context)
                                  : SemanticColor.neutral.solid(context),
                            ),
                            suffix: const Icon(SemanticIcons.actionNext),
                            onPress: () => unawaited(
                              SettingsRunnerDetailRoute(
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

  static String _subtitle(AppLocalizations l10n, RunnerDevice item) {
    final status = item.online
        ? l10n.settingsRunnersStatusOnline
        : l10n.settingsRunnersStatusOffline;
    return '$status · ${item.platform}';
  }
}

Future<void> _showPairSheet(BuildContext context, WidgetRef ref) async {
  await showFSheet<void>(
    context: context,
    side: FLayout.btt,
    mainAxisMaxRatio: 0.55,
    builder: (sheetContext) => const _RunnerPairSheet(),
  );
}

class _RunnerPairSheet extends ConsumerStatefulWidget {
  const _RunnerPairSheet();

  @override
  ConsumerState<_RunnerPairSheet> createState() => _RunnerPairSheetState();
}

class _RunnerPairSheetState extends ConsumerState<_RunnerPairSheet> {
  RunnerPairingCode? _code;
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
        .read(runnersRepositoryProvider)
        .createPairingCode()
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
        : l10n.settingsRunnersPairExpiresLabel(
            '${expires.hour.toString().padLeft(2, '0')}:'
            '${expires.minute.toString().padLeft(2, '0')}',
          );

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
              l10n.settingsRunnersPairSheetTitle,
              style: context.theme.typography.display.sm,
            ),
            const SizedBox(height: Spacing.md),
            Text(
              l10n.settingsRunnersPairSheetHint,
              style: context.theme.typography.body.sm.copyWith(
                color: SemanticColor.neutral.solid(context),
              ),
            ),
            const SizedBox(height: Spacing.xs),
            SelectableText(
              l10n.settingsRunnersPairSheetCommand,
              style: context.theme.typography.body.md.copyWith(
                fontFamily: 'monospace',
              ),
            ),
            const SizedBox(height: Spacing.xl),
            if (_loading)
              const Center(child: FCircularProgress())
            else if (_loadError != null)
              StateErrorView(
                title: l10n.settingsRunnersPairFailedToast,
                description: userMessageFromError(
                  _loadError!,
                  fallback: l10n.settingsRunnersLoadErrorDescription,
                  l10n: l10n,
                ),
                icon: SemanticIcons.statusWarning,
                tone: StateTone.danger,
                actionLabel: l10n.settingsRunnersPairRefreshAction,
                onAction: () => unawaited(_loadCode()),
              )
            else if (_code != null) ...[
              Text(
                l10n.settingsRunnersPairCodeLabel,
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
            ],
            const SizedBox(height: Spacing.xl),
            Row(
              children: [
                FButton(
                  variant: FButtonVariant.ghost,
                  onPress: _loading ? null : () => unawaited(_loadCode()),
                  child: Text(l10n.settingsRunnersPairRefreshAction),
                ),
                const Spacer(),
                FButton(
                  onPress: () {
                    ref.invalidate(runnersListProvider);
                    Navigator.of(context).pop();
                  },
                  child: Text(l10n.settingsRunnersPairDoneAction),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
