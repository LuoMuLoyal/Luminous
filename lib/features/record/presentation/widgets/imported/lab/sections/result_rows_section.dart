import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/features/record/domain/entities/extensions/lab_report.dart';
import 'package:luminous/features/record/presentation/providers/imported/labs.dart';
import 'package:luminous/features/record/presentation/widgets/imported/lab/cura_result_rows.dart';
import 'package:luminous/features/record/presentation/widgets/imported/lab/editors/lab_report_editor.dart';
import 'package:luminous/features/record/presentation/widgets/imported/lab/sections/mapping.dart';
import 'package:luminous/features/record/presentation/widgets/imported/shared/touch_target.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Section adapter for the `lab.result_rows` component.
///
/// Loads the newest report's results from Lucent and renders the vendored
/// Cura result rows. Empty lists offer creating the first report, and a loaded
/// report exposes an edit entry point.
class LabResultRowsSection extends ConsumerWidget {
  const LabResultRowsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reports =
        ref.watch(importedLabReportsProvider).asData?.value ??
        const <LabReportSummary>[];
    if (reports.isEmpty) {
      return const Padding(
        padding: EdgeInsets.only(bottom: Spacing.md),
        child: LabReportAddCard(buttonKey: Key('lab-result-add-button')),
      );
    }
    final newest = reports.first;
    final report = ref
        .watch(importedLabReportProvider(newest.id))
        .asData
        ?.value;
    if (report == null || report.results.isEmpty) {
      return const SizedBox.shrink();
    }

    final l10n = AppLocalizations.of(context)!;
    final results = report.results
        .map(curaResultFromLab)
        .toList(growable: false);
    return Padding(
      padding: const EdgeInsets.only(bottom: Spacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CuraResultRows(
            key: const Key('lab-result-rows'),
            results: results,
            sectionLabel: report.title,
            note: report.note,
            checkValueLabel: l10n.recordLabCheckValue,
          ),
          const SizedBox(height: Spacing.sm),
          ImportedTouchTarget(
            child: FButton(
              key: const Key('lab-result-edit-button'),
              variant: FButtonVariant.outline,
              onPress: () => showLabReportEditorSheet(context, initial: report),
              child: Text(
                l10n.recordLabEditAction,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
