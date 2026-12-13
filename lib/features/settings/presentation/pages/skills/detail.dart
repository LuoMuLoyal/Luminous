import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/core/errors/user_message.dart';
import 'package:luminous/core/feedback/toast.dart';
import 'package:luminous/core/providers/channel.dart';
import 'package:luminous/core/widgets/common/control/settings/label.dart';
import 'package:luminous/core/widgets/common/control/settings/tile_group.dart';
import 'package:luminous/core/widgets/common/dialog/dialog_shell.dart';
import 'package:luminous/core/widgets/common/feedback/skeleton.dart';
import 'package:luminous/core/widgets/common/feedback/state_message.dart';
import 'package:luminous/core/widgets/layout/page_scaffold.dart';
import 'package:luminous/core/widgets/layout/responsive_content_frame.dart';
import 'package:luminous/features/settings/domain/entities/skill.dart';
import 'package:luminous/features/settings/presentation/providers/data_access.dart';
import 'package:luminous/features/settings/presentation/providers/skills/detail.dart';
import 'package:luminous/features/settings/presentation/providers/skills/list.dart';
import 'package:luminous/features/settings/presentation/utils/page_padding.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// One skill: enable toggle, edit body, uninstall.
class SkillDetailPage extends ConsumerWidget {
  const SkillDetailPage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final skillAsync = ref.watch(skillByIdProvider(id));

    return PageScaffold(
      title: skillAsync.asData?.value?.name ?? l10n.settingsSkillsDetailTitle,
      child: skillAsync.when(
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
          onAction: () {
            ref.invalidate(skillByIdProvider(id));
            ref.invalidate(skillsListProvider);
          },
        ),
        data: (skill) {
          if (skill == null) {
            return StateMessageView(
              title: l10n.settingsSkillsMissingTitle,
              description: l10n.settingsSkillsMissingDescription,
              icon: SemanticIcons.statusWarning,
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
                    SectionLabel(label: l10n.settingsSkillsInfoSection),
                    SizedBox(height: context.titleContentGap),
                    FTileGroup(
                      style: settingsTileGroup(context.theme),
                      children: [
                        FTile(
                          title: Text(l10n.settingsSkillsSlugLabel),
                          details: Text(skill.slug),
                        ),
                        FTile(
                          title: Text(l10n.settingsSkillsEnabledLabel),
                          suffix: FSwitch(
                            value: skill.enabled,
                            onChange: (value) => unawaited(
                              _setEnabled(context, ref, skill, value),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: Spacing.xl),
                    SectionLabel(label: l10n.settingsSkillsContentSection),
                    SizedBox(height: context.titleContentGap),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: Spacing.sm,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            skill.description,
                            style: context.theme.typography.body.sm.copyWith(
                              color: SemanticColor.neutral.solid(context),
                            ),
                          ),
                          const SizedBox(height: Spacing.md),
                          DecoratedBox(
                            decoration: BoxDecoration(
                              color: context.theme.colors.secondary,
                              borderRadius: context.theme.style.borderRadius.sm,
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(Spacing.md),
                              child: SelectableText(
                                skill.body,
                                style: context.theme.typography.body.xs,
                              ),
                            ),
                          ),
                          const SizedBox(height: Spacing.md),
                          FButton(
                            variant: FButtonVariant.outline,
                            onPress: () =>
                                unawaited(_editSkill(context, ref, skill)),
                            child: Text(l10n.settingsSkillsEditAction),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: Spacing.xl),
                    SectionLabel(label: l10n.settingsSkillsDangerSection),
                    SizedBox(height: context.titleContentGap),
                    FTileGroup(
                      style: settingsTileGroup(context.theme),
                      children: [
                        FTile(
                          title: Text(
                            l10n.settingsSkillsUninstallAction,
                            style: TextStyle(
                              color: SemanticColor.destructive.solid(context),
                            ),
                          ),
                          onPress: () =>
                              unawaited(_uninstall(context, ref, skill)),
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

Future<void> _setEnabled(
  BuildContext context,
  WidgetRef ref,
  SkillSummary skill,
  bool enabled,
) async {
  final l10n = AppLocalizations.of(context)!;
  try {
    await unwrapFailure(
      ref
          .read(skillsRepositoryProvider)
          .update(id: skill.id, enabled: enabled)
          .run(),
    );
    ref.invalidate(skillsListProvider);
    ref.invalidate(skillByIdProvider(skill.id));
    if (!context.mounted) return;
    await Toast.show(
      context,
      enabled
          ? l10n.settingsSkillsEnabledToast
          : l10n.settingsSkillsDisabledToast,
    );
  } catch (error) {
    if (!context.mounted) return;
    await Toast.show(
      context,
      userMessageFromError(
        error,
        fallback: l10n.settingsSkillsUpdateFailedToast,
        l10n: l10n,
      ),
    );
  }
}

Future<void> _editSkill(
  BuildContext context,
  WidgetRef ref,
  SkillSummary skill,
) async {
  final l10n = AppLocalizations.of(context)!;
  final name = TextEditingController(text: skill.name);
  final description = TextEditingController(text: skill.description);
  final body = TextEditingController(text: skill.body);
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
              l10n.settingsSkillsEditTitle,
              style: innerContext.theme.typography.body.lg.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: Spacing.md),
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
                  label: l10n.commonConfirm,
                  onPress: () => Navigator.of(dialogContext).pop(true),
                ),
              ],
            ),
          ],
        ),
      ),
    );
    if (submitted != true || !context.mounted) return;
    try {
      await unwrapFailure(
        ref
            .read(skillsRepositoryProvider)
            .update(
              id: skill.id,
              name: name.text.trim(),
              description: description.text.trim(),
              body: body.text,
            )
            .run(),
      );
      ref.invalidate(skillsListProvider);
      ref.invalidate(skillByIdProvider(skill.id));
      if (!context.mounted) return;
      await Toast.show(context, l10n.settingsSkillsUpdateSuccessToast);
    } catch (error) {
      if (!context.mounted) return;
      await Toast.show(
        context,
        userMessageFromError(
          error,
          fallback: l10n.settingsSkillsUpdateFailedToast,
          l10n: l10n,
        ),
      );
    }
  } finally {
    name.dispose();
    description.dispose();
    body.dispose();
  }
}

Future<void> _uninstall(
  BuildContext context,
  WidgetRef ref,
  SkillSummary skill,
) async {
  final l10n = AppLocalizations.of(context)!;
  final confirmed = await showDangerConfirmationDialog(
    context: context,
    title: l10n.settingsSkillsUninstallConfirmTitle,
    message: l10n.settingsSkillsUninstallConfirmMessage,
    confirmLabel: l10n.settingsSkillsUninstallAction,
  );
  if (!confirmed || !context.mounted) return;
  try {
    await unwrapFailure(
      ref.read(skillsRepositoryProvider).uninstall(skill.id).run(),
    );
    ref.invalidate(skillsListProvider);
    if (!context.mounted) return;
    Navigator.of(context).pop();
    await Toast.show(context, l10n.settingsSkillsUninstallSuccessToast);
  } catch (error) {
    if (!context.mounted) return;
    await Toast.show(
      context,
      userMessageFromError(
        error,
        fallback: l10n.settingsSkillsUninstallFailedToast,
        l10n: l10n,
      ),
    );
  }
}
