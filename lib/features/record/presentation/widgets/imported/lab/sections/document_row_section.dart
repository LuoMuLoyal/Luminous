import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/features/record/domain/entities/extensions/lab_report.dart';
import 'package:luminous/features/record/presentation/providers/imported/labs.dart';
import 'package:luminous/features/record/presentation/widgets/imported/lab/cura_document_row.dart';
import 'package:luminous/features/record/presentation/widgets/imported/lab/editors/lab_report_editor.dart';
import 'package:luminous/features/record/presentation/widgets/imported/lab/editors/lab_report_sheet.dart';
import 'package:luminous/features/record/presentation/widgets/imported/lab/sections/mapping.dart';
import 'package:material_ui/material_ui.dart';

/// Section adapter for `records.document_row`.
///
/// Shows the newest lab report as a Cura document row; an empty or failed list
/// still offers creating the first report.
class LabDocumentRowSection extends ConsumerWidget {
  const LabDocumentRowSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reports =
        ref.watch(importedLabReportsProvider).asData?.value ??
        const <LabReportSummary>[];
    if (reports.isEmpty) {
      return const Padding(
        padding: EdgeInsets.only(bottom: Spacing.md),
        child: LabReportAddCard(buttonKey: Key('lab-document-row-add-button')),
      );
    }
    final document = curaDocumentFromSummary(reports.first);
    return Padding(
      padding: const EdgeInsets.only(bottom: Spacing.md),
      child: CuraDocumentRow(
        key: const Key('lab-document-row'),
        document: document,
        onTap: () => showLabReportSheet(context, document.id),
      ),
    );
  }
}
