import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/core/errors/user_message.dart';
import 'package:luminous/core/feedback/toast.dart';
import 'package:luminous/core/widgets/common/dialog/sheet_drag_handle.dart';
import 'package:luminous/features/record/domain/entities/extensions/lab_report.dart';
import 'package:luminous/features/record/presentation/providers/data_access.dart';
import 'package:luminous/features/record/presentation/providers/imported/labs.dart';
import 'package:luminous/features/record/presentation/widgets/imported/lab/cura_result_rows.dart';
import 'package:luminous/features/record/presentation/widgets/imported/lab/editors/lab_report_editor.dart';
import 'package:luminous/features/record/presentation/widgets/imported/lab/sections/mapping.dart';
import 'package:luminous/features/record/presentation/widgets/imported/shared/editor_sheet.dart';
import 'package:luminous/features/record/presentation/widgets/imported/shared/touch_target.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Opens the lab report detail sheet with edit/delete entry points.
Future<void> showLabReportSheet(BuildContext context, String reportId) {
  return showImportedEditorSheet<void>(
    context,
    (_) => _LabReportSheet(reportId: reportId),
  );
}

class _LabReportSheet extends ConsumerWidget {
  const _LabReportSheet({required this.reportId});

  final String reportId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final async = ref.watch(importedLabReportProvider(reportId));
    return SheetSurface(
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            Spacing.lg,
            0,
            Spacing.lg,
            Spacing.xl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SheetDragHandle(),
              async.when(
                data: (report) => _ReportDetail(report: report),
                loading: () => Padding(
                  padding: const EdgeInsets.all(Spacing.lg),
                  child: Text(l10n.recordLabLoading),
                ),
                error: (_, _) => Padding(
                  padding: const EdgeInsets.all(Spacing.lg),
                  child: Text(l10n.recordLabLoadFailed),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReportDetail extends ConsumerWidget {
  const _ReportDetail({required this.report});

  final LabReport report;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CuraResultRows(
          results: report.results
              .map(curaResultFromLab)
              .toList(growable: false),
          sectionLabel: report.title,
          note: report.note,
          checkValueLabel: l10n.recordLabCheckValue,
        ),
        const SizedBox(height: Spacing.md),
        Wrap(
          spacing: Spacing.sm,
          runSpacing: Spacing.sm,
          children: [
            ImportedTouchTarget(
              child: FButton(
                key: const Key('lab-report-edit-button'),
                variant: FButtonVariant.outline,
                onPress: () async {
                  final changed = await showLabReportEditorSheet(
                    context,
                    initial: report,
                  );
                  if (changed && context.mounted) {
                    Navigator.of(context).pop();
                  }
                },
                child: Text(
                  l10n.recordLabEditAction,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            ImportedTouchTarget(
              child: FButton(
                key: const Key('lab-report-delete-button'),
                variant: FButtonVariant.destructive,
                onPress: () => _delete(context, ref, l10n),
                child: Text(
                  l10n.recordEditorDelete,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
  ) async {
    final confirmed = await showImportedDeleteDialog(
      context,
      title: l10n.recordEditorDeleteConfirmTitle,
      body: l10n.recordEditorDeleteConfirmBody,
      cancelLabel: l10n.recordEditorCancel,
      confirmLabel: l10n.recordEditorDelete,
    );
    if (confirmed != true || !context.mounted) return;
    final either = await ref
        .read(labsRepositoryProvider)
        .deleteLab(report.id)
        .run();
    if (!context.mounted) return;
    final failure = either.fold((failure) => failure, (_) => null);
    if (failure != null) {
      await Toast.show(context, userMessageFromError(failure, l10n: l10n));
      return;
    }
    ref.invalidate(importedLabReportsProvider);
    ref.invalidate(importedLabTrendsProvider);
    if (context.mounted) Navigator.of(context).pop();
  }
}
