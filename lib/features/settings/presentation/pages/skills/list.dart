import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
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
import 'package:luminous/features/settings/data/services/skill_package_loader.dart';
import 'package:luminous/features/settings/data/services/skill_roots.dart';
import 'package:luminous/features/settings/domain/entities/skill.dart';
import 'package:luminous/features/settings/domain/services/skill_package.dart';
import 'package:luminous/features/settings/presentation/providers/data_access.dart';
import 'package:luminous/features/settings/presentation/providers/skills/list.dart';
import 'package:luminous/features/settings/presentation/routes.dart';
import 'package:luminous/features/settings/presentation/utils/page_padding.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Installed assistant skills: disk-first import (DSH/harness roots) + manual.
class SkillsSettingsPage extends ConsumerWidget {
  const SkillsSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final asyncList = ref.watch(skillsListProvider);

    return PageScaffold(
      title: l10n.settingsSkillsTitle,
      actions: [
        if (!kIsWeb) ...[
          FButton(
            variant: FButtonVariant.ghost,
            onPress: () => unawaited(_showLocalSkillsSheet(context, ref)),
            child: Text(l10n.settingsSkillsImportLocalAction),
          ),
          FButton(
            variant: FButtonVariant.ghost,
            onPress: () => unawaited(_importSkillFolder(context, ref)),
            child: Text(l10n.settingsSkillsImportFolderAction),
          ),
        ],
        FButton(
          variant: FButtonVariant.ghost,
          onPress: () => unawaited(_showInstallDialog(context, ref)),
          child: Text(l10n.settingsSkillsInstallAction),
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
          title: l10n.settingsSkillsLoadErrorTitle,
          description: userMessageFromError(
            error,
            fallback: l10n.settingsSkillsLoadErrorDescription,
            l10n: l10n,
          ),
          icon: SemanticIcons.statusWarning,
          tone: StateTone.danger,
          actionLabel: l10n.commonRetry,
          onAction: () => ref.invalidate(skillsListProvider),
        ),
        data: (items) {
          if (items.isEmpty) {
            return StateMessageView(
              title: l10n.settingsSkillsEmptyTitle,
              description: l10n.settingsSkillsEmptyDescription,
              icon: SemanticIcons.assistantEntry,
              actionLabel: kIsWeb
                  ? l10n.settingsSkillsInstallAction
                  : l10n.settingsSkillsImportLocalAction,
              onAction: () => unawaited(
                kIsWeb
                    ? _showInstallDialog(context, ref)
                    : _showLocalSkillsSheet(context, ref),
              ),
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
                        l10n.settingsSkillsDescription,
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
                            key: Key('settings-skill-row-${item.id}'),
                            title: Text(item.name),
                            subtitle: Text(
                              '${item.enabled ? l10n.settingsSkillsEnabledLabel : l10n.settingsSkillsDisabledLabel} · ${item.slug}',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            prefix: Icon(
                              SemanticIcons.assistantEntry,
                              color: item.enabled
                                  ? SemanticColor.primary.solid(context)
                                  : SemanticColor.neutral.solid(context),
                            ),
                            suffix: const Icon(SemanticIcons.actionNext),
                            onPress: () => unawaited(
                              SettingsSkillDetailRoute(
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
}

Future<void> _showLocalSkillsSheet(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context)!;
  if (kIsWeb) {
    await Toast.show(context, l10n.settingsSkillsImportFolderUnsupportedToast);
    return;
  }
  final candidates = await discoverLocalSkills();
  if (!context.mounted) return;
  await showFSheet<void>(
    context: context,
    side: FLayout.btt,
    mainAxisMaxRatio: 0.75,
    builder: (sheetContext) => SheetSurface(
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            Spacing.xl,
            Spacing.lg,
            Spacing.xl,
            Spacing.xl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Center(child: SheetDragHandle()),
              Text(
                l10n.settingsSkillsImportLocalTitle,
                style: sheetContext.theme.typography.body.lg.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: Spacing.md),
              if (candidates.isEmpty)
                Expanded(
                  child: StateMessageView(
                    title: l10n.settingsSkillsImportLocalEmptyTitle,
                    description: l10n.settingsSkillsImportLocalEmptyDescription,
                    icon: SemanticIcons.assistantEntry,
                    actionLabel: l10n.settingsSkillsImportFolderAction,
                    onAction: () {
                      Navigator.of(sheetContext).pop();
                      unawaited(_importSkillFolder(context, ref));
                    },
                  ),
                )
              else
                Expanded(
                  child: ListView.builder(
                    itemCount: candidates.length,
                    itemBuilder: (context, index) {
                      final item = candidates[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: Spacing.sm),
                        child: FTile(
                          key: Key('settings-skill-local-${item.name}'),
                          title: Text(item.name),
                          subtitle: Text(item.rootLabel),
                          prefix: const Icon(SemanticIcons.assistantEntry),
                          suffix: const Icon(SemanticIcons.actionNext),
                          onPress: () {
                            Navigator.of(sheetContext).pop();
                            unawaited(
                              _installParsedSkill(
                                context,
                                ref,
                                () => loadLocalSkillCandidate(item),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}

Future<void> _importSkillFolder(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context)!;
  if (kIsWeb) {
    await Toast.show(context, l10n.settingsSkillsImportFolderUnsupportedToast);
    return;
  }
  final uri = await FilePicker.pickDirectory(
    dialogTitle: l10n.settingsSkillsImportFolderAction,
  );
  if (uri == null) return;
  if (!context.mounted) return;
  final path = uri.scheme == 'file' ? uri.toFilePath() : uri.path;
  if (path.isEmpty) {
    await Toast.show(context, l10n.settingsSkillsImportFolderInvalidToast);
    return;
  }
  await _installParsedSkill(
    context,
    ref,
    () => loadSkillPackageDirectory(path),
  );
}

Future<void> _installParsedSkill(
  BuildContext context,
  WidgetRef ref,
  Future<SkillPackageParseResult> Function() load,
) async {
  final l10n = AppLocalizations.of(context)!;
  try {
    final parsed = await load();
    await unwrapFailure(
      ref.read(skillsRepositoryProvider).install(parsed.draft).run(),
    );
    ref.invalidate(skillsListProvider);
    if (!context.mounted) return;
    await Toast.show(context, l10n.settingsSkillsInstallSuccessToast);
  } on FormatException {
    if (!context.mounted) return;
    await Toast.show(context, l10n.settingsSkillsImportFolderInvalidToast);
  } catch (error) {
    if (!context.mounted) return;
    await Toast.show(
      context,
      userMessageFromError(
        error,
        fallback: l10n.settingsSkillsInstallFailedToast,
        l10n: l10n,
      ),
    );
  }
}

Future<void> _showInstallDialog(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context)!;
  final slug = TextEditingController();
  final name = TextEditingController();
  final description = TextEditingController();
  final body = TextEditingController();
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
              l10n.settingsSkillsInstallTitle,
              style: innerContext.theme.typography.body.lg.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: Spacing.sm),
            Text(
              l10n.settingsSkillsInstallDescription,
              style: innerContext.theme.typography.body.sm.copyWith(
                color: SemanticColor.neutral.solid(innerContext),
              ),
            ),
            const SizedBox(height: Spacing.md),
            FTextField(
              control: FTextFieldControl.managed(controller: slug),
              label: Text(l10n.settingsSkillsSlugLabel),
            ),
            const SizedBox(height: Spacing.sm),
            FTextField(
              control: FTextFieldControl.managed(controller: name),
              label: Text(l10n.settingsSkillsNameLabel),
            ),
            const SizedBox(height: Spacing.sm),
            FTextField(
              control: FTextFieldControl.managed(controller: description),
              label: Text(l10n.settingsSkillsDescriptionLabel),
            ),
            const SizedBox(height: Spacing.sm),
            FTextField(
              control: FTextFieldControl.managed(controller: body),
              minLines: 4,
              maxLines: 8,
              label: Text(l10n.settingsSkillsBodyLabel),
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
                  label: l10n.settingsSkillsInstallConfirmAction,
                  onPress: () => Navigator.of(dialogContext).pop(true),
                ),
              ],
            ),
          ],
        ),
      ),
    );
    if (submitted != true || !context.mounted) return;
    final draft = SkillDraft(
      slug: slug.text.trim(),
      name: name.text.trim(),
      description: description.text.trim(),
      body: body.text,
    );
    if (draft.slug.isEmpty || draft.name.isEmpty || draft.body.trim().isEmpty) {
      await Toast.show(context, l10n.settingsSkillsInstallIncompleteToast);
      return;
    }
    try {
      await unwrapFailure(
        ref.read(skillsRepositoryProvider).install(draft).run(),
      );
      ref.invalidate(skillsListProvider);
      if (!context.mounted) return;
      await Toast.show(context, l10n.settingsSkillsInstallSuccessToast);
    } catch (error) {
      if (!context.mounted) return;
      await Toast.show(
        context,
        userMessageFromError(
          error,
          fallback: l10n.settingsSkillsInstallFailedToast,
          l10n: l10n,
        ),
      );
    }
  } finally {
    slug.dispose();
    name.dispose();
    description.dispose();
    body.dispose();
  }
}
