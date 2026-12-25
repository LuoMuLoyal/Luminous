import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/core/l10n/context_l10n.dart';
import 'package:luminous/core/widgets/common/hit_target.dart';
import 'package:luminous/features/labs/domain/entities/report.dart';
import 'package:luminous/features/labs/presentation/providers/labs.dart';
import 'package:luminous/features/labs/presentation/widgets/cura_result_rows.dart';
import 'package:luminous/features/labs/presentation/widgets/editors/lab_report_editor.dart';
import 'package:luminous/features/labs/presentation/widgets/sections/mapping.dart';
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

    final l10n = context.l10n;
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
          HitTarget(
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
