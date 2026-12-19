import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/features/record/presentation/providers/imported/labs.dart';
import 'package:luminous/features/record/presentation/widgets/imported/lab/cura_timeline.dart';
import 'package:luminous/features/record/presentation/widgets/imported/lab/editors/lab_report_editor.dart';
import 'package:luminous/features/record/presentation/widgets/imported/lab/editors/lab_report_sheet.dart';
import 'package:luminous/features/record/presentation/widgets/imported/lab/sections/mapping.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Section adapter for `timeline.documents`.
///
/// Maps Lucent lab-report summaries onto the vendored Cura timeline and always
/// exposes the "Add lab report" entry point once the list has loaded.
class LabTimelineSection extends ConsumerWidget {
  const LabTimelineSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reports = ref.watch(importedLabReportsProvider).asData?.value;
    if (reports == null) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context)!;
    final documents = reports
        .map(curaDocumentFromSummary)
        .toList(growable: false);
    return Padding(
      padding: const EdgeInsets.only(bottom: Spacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CuraTimeline(
            key: const Key('lab-document-timeline'),
            documents: documents,
            title: l10n.recordLabTimelineTitle,
            subtitle: l10n.recordLabTimelineSubtitle,
            emptyLabel: l10n.recordLabTimelineEmpty,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            onOpenDocument: (document) =>
                showLabReportSheet(context, document.id),
          ),
          const SizedBox(height: Spacing.sm),
          FButton(
            key: const Key('lab-timeline-add-button'),
            variant: FButtonVariant.outline,
            onPress: () => showLabReportEditorSheet(context),
            child: Text(
              l10n.recordLabAddAction,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
