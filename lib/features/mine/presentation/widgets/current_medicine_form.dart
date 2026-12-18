import 'package:forui/forui.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/core/widgets/common/control/settings/label.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// The editable form for a current medicine entry.
///
/// Renders the medicine info, dosage, and timeline sections (display name,
/// strength, dose, route, started-at date, note) plus the save/delete
/// actions. State lives in the owning page; this widget only renders.
class CurrentMedicineForm extends StatelessWidget {
  const CurrentMedicineForm({
    super.key,
    required this.l10n,
    required this.displayNameController,
    required this.strengthTextController,
    required this.doseTextController,
    required this.routeController,
    required this.startedAt,
    required this.onStartedAtChanged,
    required this.noteController,
    required this.onSave,
    required this.onDelete,
    required this.onRestore,
    required this.showDelete,
    required this.isArchived,
  });

  final AppLocalizations l10n;
  final TextEditingController displayNameController;
  final TextEditingController strengthTextController;
  final TextEditingController doseTextController;
  final TextEditingController routeController;
  final DateTime? startedAt;
  final ValueChanged<DateTime?> onStartedAtChanged;
  final TextEditingController noteController;
  final VoidCallback onSave;
  final VoidCallback onDelete;
  final VoidCallback onRestore;
  final bool showDelete;
  final bool isArchived;

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isArchived) ...[
          DecoratedBox(
            key: const Key('medicine-archived-notice'),
            decoration: BoxDecoration(
              color: SemanticColor.neutral.subtle(context),
              borderRadius: context.theme.style.borderRadius.md,
            ),
            child: Padding(
              padding: const EdgeInsets.all(Spacing.md),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    SemanticIcons.statusInfo,
                    size: IconSizeTokens.sm,
                    color: colors.foreground,
                  ),
                  const SizedBox(width: Spacing.sm),
                  Expanded(
                    child: Text(
                      l10n.mineEditMedicineArchivedNotice,
                      style: context.theme.typography.body.sm.copyWith(
                        color: colors.foreground,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: Spacing.lg),
        ],
        // Group 1 — 药品信息
        SectionLabel(label: l10n.mineEditMedicineSectionInfo),
        FCard(
          child: Padding(
            padding: const EdgeInsets.all(Spacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FTextField(
                  key: const Key('medicine-displayname-field'),
                  control: FTextFieldControl.managed(
                    controller: displayNameController,
                  ),
                  label: Text(l10n.mineEditFieldDisplayName),
                ),
                const SizedBox(height: Spacing.md),
                FTextField(
                  control: FTextFieldControl.managed(
                    controller: strengthTextController,
                  ),
                  label: Text(l10n.mineEditFieldStrengthText),
                  hint: l10n.mineEditFieldStrengthTextHint,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: Spacing.xl),

        // Group 2 — 用法用量
        SectionLabel(label: l10n.mineEditMedicineSectionDosage),
        FCard(
          child: Padding(
            padding: const EdgeInsets.all(Spacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FTextField(
                  control: FTextFieldControl.managed(
                    controller: doseTextController,
                  ),
                  label: Text(l10n.mineEditFieldDoseText),
                  hint: l10n.mineEditFieldDoseTextHint,
                ),
                const SizedBox(height: Spacing.sm),
                Wrap(
                  spacing: Spacing.sm,
                  runSpacing: Spacing.sm,
                  children: [
                    for (final v in [
                      l10n.mineEditDoseQuick1Tablet,
                      l10n.mineEditDoseQuick2Tablets,
                      l10n.mineEditDoseQuick5ml,
                      l10n.mineEditDoseQuick10ml,
                    ])
                      QuickSelectChip(
                        label: v,
                        onTap: () => doseTextController.text = v,
                      ),
                  ],
                ),
                const SizedBox(height: Spacing.md),
                FTextField(
                  control: FTextFieldControl.managed(
                    controller: routeController,
                  ),
                  label: Text(l10n.mineEditFieldRoute),
                  hint: l10n.mineEditFieldRouteHint,
                ),
                const SizedBox(height: Spacing.sm),
                Wrap(
                  spacing: Spacing.sm,
                  runSpacing: Spacing.sm,
                  children: [
                    for (final v in [
                      l10n.mineEditRouteQuickOral,
                      l10n.mineEditRouteQuickTopical,
                      l10n.mineEditRouteQuickInhaled,
                      l10n.mineEditRouteQuickInjection,
                    ])
                      QuickSelectChip(
                        label: v,
                        onTap: () => routeController.text = v,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: Spacing.xl),

        // Group 3 — 时间与备注
        SectionLabel(label: l10n.mineEditMedicineSectionTimeline),
        FCard(
          child: Padding(
            padding: const EdgeInsets.all(Spacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FDateField.calendar(
                  key: const Key('medicine-started-at-field'),
                  label: Text(l10n.mineEditFieldStartedAt),
                  selectionControl: FDateSelectionControl.managedSingle(
                    initial: startedAt,
                    toggleable: true,
                    onChange: onStartedAtChanged,
                  ),
                ),
                const SizedBox(height: Spacing.md),
                FTextField(
                  control: FTextFieldControl.managed(
                    controller: noteController,
                  ),
                  label: Text(l10n.mineEditFieldNote),
                  maxLines: 3,
                ),
                const SizedBox(height: Spacing.xl),
                FButton(
                  key: const Key('medicine-save-button'),
                  onPress: onSave,
                  child: Text(l10n.mineEditSaveAction),
                ),
                // Stopping is reversible (the row stays in the archive and can
                // be restored), so it uses a normal outline button with no
                // confirmation alert or destructive styling.
                if (showDelete && !isArchived) ...[
                  const SizedBox(height: Spacing.md),
                  FButton(
                    key: const Key('medicine-archive-button'),
                    variant: FButtonVariant.outline,
                    onPress: onDelete,
                    child: Text(l10n.mineEditMedicineArchiveAction),
                  ),
                ],
                if (isArchived) ...[
                  const SizedBox(height: Spacing.md),
                  FButton(
                    key: const Key('medicine-restore-button'),
                    variant: FButtonVariant.outline,
                    onPress: onRestore,
                    child: Text(l10n.mineEditMedicineRestoreAction),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// A small tappable chip that fills a quick-select value into a text field.
class QuickSelectChip extends StatelessWidget {
  const QuickSelectChip({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return FTappable(
      onPress: onTap,
      builder: (context, data, child) => DecoratedBox(
        decoration: BoxDecoration(
          color: SemanticColor.neutral.subtle(context),
          borderRadius: context.theme.style.borderRadius.md,
          border: Border.all(color: SemanticColor.neutral.border(context)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Spacing.md,
            vertical: Spacing.xs,
          ),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.theme.typography.body.xs.copyWith(
              color: SemanticColor.neutral.solid(context),
            ),
          ),
        ),
      ),
    );
  }
}
