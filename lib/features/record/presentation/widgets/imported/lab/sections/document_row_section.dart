import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/features/record/domain/entities/extensions/lab_report.dart';
import 'package:luminous/features/record/presentation/providers/imported/labs.dart';
import 'package:luminous/features/record/presentation/widgets/imported/lab/cura_document_row.dart';
import 'package:luminous/features/record/presentation/widgets/imported/lab/cura_result_rows.dart';
import 'package:luminous/features/record/presentation/widgets/imported/lab/sections/mapping.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Section adapter for `records.document_row`.
///
/// Shows the newest lab report as a Cura document row; an empty timeline
/// hides the component.
class LabDocumentRowSection extends ConsumerWidget {
  const LabDocumentRowSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reports =
        ref.watch(importedLabReportsProvider).asData?.value ??
        const <LabReportSummary>[];
    if (reports.isEmpty) return const SizedBox.shrink();
    final document = curaDocumentFromSummary(reports.first);
    return Padding(
      padding: const EdgeInsets.only(bottom: Spacing.md),
      child: CuraDocumentRow(
        key: const Key('lab-document-row'),
        document: document,
        onTap: () {
          showModalBottomSheet<void>(
            context: context,
            isScrollControlled: true,
            builder: (_) => _LabReportSheet(reportId: document.id),
          );
        },
      ),
    );
  }
}

class _LabReportSheet extends ConsumerWidget {
  const _LabReportSheet({required this.reportId});

  final String reportId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final async = ref.watch(importedLabReportProvider(reportId));
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(Spacing.lg),
        child: async.when(
          data: (report) => report.results.isEmpty
              ? Text(l10n.recordLabTimelineEmpty)
              : SingleChildScrollView(
                  child: CuraResultRows(
                    results: report.results
                        .map(curaResultFromLab)
                        .toList(growable: false),
                    sectionLabel: report.title,
                    note: report.note,
                    checkValueLabel: l10n.recordLabCheckValue,
                  ),
                ),
          loading: () => Text(l10n.recordLabLoading),
          error: (_, _) => Text(l10n.recordLabLoadFailed),
        ),
      ),
    );
  }
}
