import 'dart:ui' show PointerDeviceKind;

import 'package:forui/forui.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/core/widgets/common/dialog/dialog_shell.dart';
import 'package:luminous/core/widgets/common/dialog/sheet_drag_handle.dart';
import 'package:luminous/features/record/presentation/widgets/imported/shared/touch_target.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Presents a modal bottom sheet for one of the imported health-extension
/// editors. Every editor supplies its own [SheetSurface] via
/// [ImportedEditorScaffold].
Future<T?> showImportedEditorSheet<T>(
  BuildContext context,
  WidgetBuilder builder,
) {
  return showFSheet<T>(
    context: context,
    side: FLayout.btt,
    useSafeArea: true,
    resizeToAvoidBottomInset: true,
    mainAxisMaxRatio: null,
    builder: builder,
  );
}

/// Shared scrollable sheet shell for imported-resource create/edit forms.
class ImportedEditorScaffold extends StatelessWidget {
  const ImportedEditorScaffold({
    super.key,
    required this.title,
    required this.children,
    required this.saveLabel,
    required this.onSave,
    this.saving = false,
    this.saveKey,
    this.deleteLabel,
    this.onDelete,
    this.deleteKey,
    this.errorText,
    this.errorKey,
  });

  final String title;
  final List<Widget> children;
  final String saveLabel;
  final VoidCallback? onSave;
  final bool saving;
  final Key? saveKey;
  final String? deleteLabel;
  final VoidCallback? onDelete;
  final Key? deleteKey;
  final String? errorText;
  final Key? errorKey;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final l10n = AppLocalizations.of(context)!;
    return SheetSurface(
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.85,
        minChildSize: 0.5,
        maxChildSize: 1,
        snap: true,
        builder: (context, scrollController) => ScrollConfiguration(
          behavior: ScrollConfiguration.of(context).copyWith(
            dragDevices: const {
              PointerDeviceKind.touch,
              PointerDeviceKind.mouse,
              PointerDeviceKind.trackpad,
            },
          ),
          child: SingleChildScrollView(
            controller: scrollController,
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
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: theme.typography.body.lg.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      key: const Key('imported-editor-close'),
                      tooltip: l10n.recordEditorCancel,
                      icon: const Icon(SemanticIcons.actionClose),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: Spacing.lg),
                ...children,
                if (errorText != null) ...[
                  const SizedBox(height: Spacing.md),
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      errorText!,
                      key: errorKey,
                      style: theme.typography.body.sm.copyWith(
                        color: SemanticColor.destructive.solid(context),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: Spacing.xl),
                ImportedTouchTarget(
                  child: FButton(
                    key: saveKey,
                    onPress: saving ? null : onSave,
                    prefix: saving
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: FCircularProgress(),
                          )
                        : null,
                    child: Text(
                      saveLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
                if (onDelete != null && deleteLabel != null) ...[
                  const SizedBox(height: Spacing.md),
                  ImportedTouchTarget(
                    child: FButton(
                      key: deleteKey,
                      variant: FButtonVariant.destructive,
                      onPress: saving ? null : onDelete,
                      child: Text(
                        deleteLabel!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Confirms a destructive delete action for an imported-resource editor.
Future<bool?> showImportedDeleteDialog(
  BuildContext context, {
  required String title,
  required String body,
  required String cancelLabel,
  required String confirmLabel,
  Key confirmKey = const Key('imported-delete-confirm'),
}) {
  return showAppDialog<bool>(
    context: context,
    maxHeight: 400,
    scrollable: false,
    builder: (dialogContext) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: dialogContext.theme.dialogStyle.titleTextStyle),
        const SizedBox(height: Spacing.sm),
        Text(body, style: dialogContext.theme.dialogStyle.bodyTextStyle),
        const SizedBox(height: Spacing.xl),
        Wrap(
          alignment: WrapAlignment.end,
          spacing: Spacing.sm,
          runSpacing: Spacing.sm,
          children: [
            ImportedTouchTarget(
              child: FButton(
                variant: FButtonVariant.ghost,
                mainAxisSize: MainAxisSize.min,
                onPress: () => Navigator.of(dialogContext).pop(false),
                child: Text(
                  cancelLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            ImportedTouchTarget(
              child: FButton(
                key: confirmKey,
                variant: FButtonVariant.destructive,
                mainAxisSize: MainAxisSize.min,
                onPress: () => Navigator.of(dialogContext).pop(true),
                child: Text(
                  confirmLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}
