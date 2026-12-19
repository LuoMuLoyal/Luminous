import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/features/record/domain/entities/extensions/lab_report.dart';
import 'package:luminous/features/record/presentation/providers/imported/labs.dart';
import 'package:luminous/features/record/presentation/widgets/imported/lab/cura_result_rows.dart';
import 'package:luminous/features/record/presentation/widgets/imported/lab/sections/mapping.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Section adapter for the `lab.result_rows` component.
///
/// Loads the newest report's results from Lucent and renders the vendored
/// Cura result rows. Empty reports hide the component.
class LabResultRowsSection extends ConsumerWidget {
  const LabResultRowsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reports =
        ref.watch(importedLabReportsProvider).asData?.value ??
        const <LabReportSummary>[];
    if (reports.isEmpty) return const SizedBox.shrink();
    final newest = reports.first;
    final report = ref.watch(importedLabReportProvider(newest.id)).asData?.value;
    if (report == null || report.results.isEmpty) {
      return const SizedBox.shrink();
    }

    final l10n = AppLocalizations.of(context)!;
    final results = report.results
        .map(curaResultFromLab)
        .toList(growable: false);
    return Padding(
      padding: const EdgeInsets.only(bottom: Spacing.md),
      child: CuraResultRows(
        key: const Key('lab-result-rows'),
        results: results,
        sectionLabel: report.title,
        note: report.note,
        checkValueLabel: l10n.recordLabCheckValue,
      ),
    );
  }
}
