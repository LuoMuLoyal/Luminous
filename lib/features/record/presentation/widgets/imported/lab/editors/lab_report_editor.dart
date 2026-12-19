import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:intl/intl.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/core/errors/user_message.dart';
import 'package:luminous/core/widgets/common/control/date_picker.dart';
import 'package:luminous/features/record/domain/entities/extensions/lab_report.dart';
import 'package:luminous/features/record/presentation/providers/data_access.dart';
import 'package:luminous/features/record/presentation/providers/imported/labs.dart';
import 'package:luminous/features/record/presentation/widgets/imported/shared/editor_sheet.dart';
import 'package:luminous/features/record/presentation/widgets/imported/shared/touch_target.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Opens the create/edit sheet for a lab report. Returns true when saved or
/// deleted.
Future<bool> showLabReportEditorSheet(
  BuildContext context, {
  LabReport? initial,
}) async {
  final saved = await showImportedEditorSheet<bool>(
    context,
    (_) => _LabReportEditor(initial: initial),
  );
  return saved ?? false;
}

class _LabEditorValue {
  const _LabEditorValue({required this.value, required this.error});

  final double? value;
  final String? error;
}

class _LabResultDraft {
  _LabResultDraft(LabResult? initial)
    : name = TextEditingController(text: initial?.name ?? ''),
      value = TextEditingController(
        text: initial?.value == null ? '' : _formatNumber(initial!.value!),
      ),
      text = TextEditingController(text: initial?.text ?? ''),
      unit = TextEditingController(text: initial?.unit ?? ''),
      low = TextEditingController(
        text: initial?.low == null ? '' : _formatNumber(initial!.low!),
      ),
      high = TextEditingController(
        text: initial?.high == null ? '' : _formatNumber(initial!.high!),
      ),
      rangeText = TextEditingController(text: initial?.rangeText ?? '');

  final TextEditingController name;
  final TextEditingController value;
  final TextEditingController text;
  final TextEditingController unit;
  final TextEditingController low;
  final TextEditingController high;
  final TextEditingController rangeText;

  void dispose() {
    for (final controller in [name, value, text, unit, low, high, rangeText]) {
      controller.dispose();
    }
  }

  static String _formatNumber(double value) {
    return value == value.roundToDouble()
        ? value.toStringAsFixed(0)
        : value.toString();
  }
}

class _LabReportEditor extends ConsumerStatefulWidget {
  const _LabReportEditor({this.initial});

  final LabReport? initial;

  @override
  ConsumerState<_LabReportEditor> createState() => _LabReportEditorState();
}

class _LabReportEditorState extends ConsumerState<_LabReportEditor> {
  late final TextEditingController _title;
  late final TextEditingController _type;
  late final TextEditingController _lab;
  late final TextEditingController _note;
  late DateTime _occurredAt;
  late final List<_LabResultDraft> _results;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _title = TextEditingController(text: initial?.title ?? '');
    _type = TextEditingController(text: initial?.type ?? '');
    _lab = TextEditingController(text: initial?.lab ?? '');
    _note = TextEditingController(text: initial?.note ?? '');
    _occurredAt = initial?.occurredAt ?? _dateOnly(DateTime.now());
    _results = [
      for (final result in initial?.results ?? const <LabResult>[])
        _LabResultDraft(result),
    ];
  }

  @override
  void dispose() {
    _title.dispose();
    _type.dispose();
    _lab.dispose();
    _note.dispose();
    for (final result in _results) {
      result.dispose();
    }
    super.dispose();
  }

  static DateTime _dateOnly(DateTime value) =>
      DateTime(value.year, value.month, value.day);

  String? _trimmed(TextEditingController controller) {
    final text = controller.text.trim();
    return text.isEmpty ? null : text;
  }

  _LabEditorValue _parseDouble(TextEditingController controller) {
    final text = controller.text.trim();
    if (text.isEmpty) {
      return const _LabEditorValue(value: null, error: null);
    }
    final value = double.tryParse(text);
    if (value == null || !value.isFinite) {
      return const _LabEditorValue(value: null, error: 'invalid');
    }
    return _LabEditorValue(value: value, error: null);
  }

  Future<void> _pickDate() async {
    final now = _dateOnly(DateTime.now());
    final picked = await showForuiDatePicker(
      context,
      initial: _occurredAt,
      first: DateTime(now.year - 20),
      last: now.add(const Duration(days: 365)),
    );
    if (picked == null) return;
    setState(() => _occurredAt = _dateOnly(picked));
  }

  void _addResult() {
    setState(() => _results.add(_LabResultDraft(null)));
  }

  void _removeResult(int index) {
    setState(() {
      _results.removeAt(index).dispose();
    });
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    final title = _title.text.trim();
    if (title.isEmpty) {
      return _showError(l10n.recordEditorRequiredField);
    }
    final results = <LabResultInput>[];
    for (final draft in _results) {
      final name = draft.name.text.trim();
      if (name.isEmpty) {
        return _showError(l10n.recordLabInvalidResultName);
      }
      final value = _parseDouble(draft.value);
      final low = _parseDouble(draft.low);
      final high = _parseDouble(draft.high);
      if (value.error != null || low.error != null || high.error != null) {
        return _showError(l10n.recordEditorInvalidNumber);
      }
      final text = _trimmed(draft.text);
      if (value.value == null && text == null) {
        return _showError(l10n.recordLabInvalidResultValue);
      }
      final bounds = (low.value == null) != (high.value == null);
      if (bounds ||
          (low.value != null &&
              high.value != null &&
              low.value! > high.value!)) {
        return _showError(l10n.recordLabInvalidRange);
      }
      results.add(
        LabResultInput(
          name: name,
          value: value.value,
          text: text,
          unit: _trimmed(draft.unit),
          low: low.value,
          high: high.value,
          rangeText: _trimmed(draft.rangeText),
          position: results.length,
        ),
      );
    }

    setState(() {
      _saving = true;
      _error = null;
    });
    final repository = ref.read(labsRepositoryProvider);
    final initial = widget.initial;
    final result = initial == null
        ? repository.createLab(
            CreateLabInput(
              title: title,
              occurredAt: _occurredAt,
              type: _trimmed(_type),
              lab: _trimmed(_lab),
              note: _trimmed(_note),
              source: null,
              results: results,
            ),
          )
        : repository.updateLab(
            initial.id,
            UpdateLabInput(
              title: title,
              occurredAt: _occurredAt,
              type: _trimmed(_type),
              lab: _trimmed(_lab),
              note: _trimmed(_note),
              source: initial.source,
              results: results,
            ),
          );
    final either = await result.run();
    if (!mounted) return;
    final failure = either.fold((failure) => failure, (_) => null);
    if (failure != null) {
      setState(() {
        _saving = false;
        _error = userMessageFromError(failure, l10n: l10n);
      });
      return;
    }
    ref.invalidate(importedLabReportsProvider);
    ref.invalidate(importedLabTrendsProvider);
    if (initial != null) {
      ref.invalidate(importedLabReportProvider(initial.id));
    }
    Navigator.of(context).pop(true);
  }

  Future<void> _delete() async {
    final initial = widget.initial;
    if (initial == null) return;
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showImportedDeleteDialog(
      context,
      title: l10n.recordEditorDeleteConfirmTitle,
      body: l10n.recordEditorDeleteConfirmBody,
      cancelLabel: l10n.recordEditorCancel,
      confirmLabel: l10n.recordEditorDelete,
    );
    if (confirmed != true || !mounted) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final either = await ref
        .read(labsRepositoryProvider)
        .deleteLab(initial.id)
        .run();
    if (!mounted) return;
    final failure = either.fold((failure) => failure, (_) => null);
    if (failure != null) {
      setState(() {
        _saving = false;
        _error = userMessageFromError(failure, l10n: l10n);
      });
      return;
    }
    ref.invalidate(importedLabReportsProvider);
    ref.invalidate(importedLabTrendsProvider);
    Navigator.of(context).pop(true);
  }

  Future<void> _showError(String message) async {
    setState(() => _error = message);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final editing = widget.initial != null;
    final dateText = DateFormat('yyyy-MM-dd').format(_occurredAt);
    return ImportedEditorScaffold(
      title: editing
          ? l10n.recordLabEditorEditTitle
          : l10n.recordLabEditorCreateTitle,
      saveLabel: l10n.recordEditorSave,
      saveKey: const Key('lab-editor-save'),
      onSave: _save,
      saving: _saving,
      deleteLabel: editing ? l10n.recordEditorDelete : null,
      deleteKey: const Key('lab-editor-delete'),
      onDelete: editing ? _delete : null,
      errorText: _error,
      errorKey: const Key('lab-editor-error'),
      children: [
        ImportedTouchTarget(
          child: FTextField(
            key: const Key('lab-field-title'),
            control: FTextFieldControl.managed(controller: _title),
            label: Text(l10n.recordLabFieldTitle),
            maxLength: 120,
          ),
        ),
        const SizedBox(height: Spacing.md),
        Row(
          children: [
            Expanded(
              child: ImportedTouchTarget(
                child: FTextField(
                  key: const Key('lab-field-type'),
                  control: FTextFieldControl.managed(controller: _type),
                  label: Text(l10n.recordLabFieldType),
                  maxLength: 32,
                ),
              ),
            ),
            const SizedBox(width: Spacing.md),
            Expanded(
              child: ImportedTouchTarget(
                child: FTextField(
                  key: const Key('lab-field-lab'),
                  control: FTextFieldControl.managed(controller: _lab),
                  label: Text(l10n.recordLabFieldLab),
                  maxLength: 80,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: Spacing.md),
        Text(
          l10n.recordLabFieldOccurredAt,
          style: context.theme.typography.body.xs.copyWith(
            color: SemanticColor.neutral.solid(context),
          ),
        ),
        const SizedBox(height: Spacing.xs),
        ImportedTouchTarget(
          child: FButton(
            key: const Key('lab-field-date'),
            variant: FButtonVariant.outline,
            onPress: _pickDate,
            child: Text(dateText, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
        ),
        const SizedBox(height: Spacing.md),
        ImportedTouchTarget(
          child: FTextField(
            key: const Key('lab-field-note'),
            control: FTextFieldControl.managed(controller: _note),
            label: Text(l10n.recordLabFieldNote),
            maxLength: 500,
            maxLines: 3,
          ),
        ),
        const SizedBox(height: Spacing.lg),
        Text(
          l10n.recordLabFieldResults,
          style: context.theme.typography.body.sm.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: Spacing.sm),
        for (var index = 0; index < _results.length; index++) ...[
          _ResultCard(
            index: index,
            draft: _results[index],
            onRemove: () => _removeResult(index),
          ),
          const SizedBox(height: Spacing.md),
        ],
        ImportedTouchTarget(
          child: FButton(
            key: const Key('lab-add-result-button'),
            variant: FButtonVariant.outline,
            onPress: _addResult,
            child: Text(
              l10n.recordLabAddResultAction,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ],
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({
    required this.index,
    required this.draft,
    required this.onRemove,
  });

  final int index;
  final _LabResultDraft draft;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return FCard(
      child: Padding(
        padding: const EdgeInsets.all(Spacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ImportedTouchTarget(
              child: FTextField(
                key: Key('lab-result-name-$index'),
                control: FTextFieldControl.managed(controller: draft.name),
                label: Text(l10n.recordLabResultName),
                maxLength: 80,
              ),
            ),
            const SizedBox(height: Spacing.sm),
            Row(
              children: [
                Expanded(
                  child: ImportedTouchTarget(
                    child: FTextField(
                      key: Key('lab-result-value-$index'),
                      control: FTextFieldControl.managed(
                        controller: draft.value,
                      ),
                      label: Text(l10n.recordLabResultValue),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                        signed: true,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: Spacing.sm),
                Expanded(
                  child: ImportedTouchTarget(
                    child: FTextField(
                      key: Key('lab-result-text-$index'),
                      control: FTextFieldControl.managed(
                        controller: draft.text,
                      ),
                      label: Text(l10n.recordLabResultText),
                      maxLength: 80,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: Spacing.sm),
            Row(
              children: [
                Expanded(
                  child: ImportedTouchTarget(
                    child: FTextField(
                      key: Key('lab-result-unit-$index'),
                      control: FTextFieldControl.managed(
                        controller: draft.unit,
                      ),
                      label: Text(l10n.recordLabResultUnit),
                      maxLength: 24,
                    ),
                  ),
                ),
                const SizedBox(width: Spacing.sm),
                Expanded(
                  child: ImportedTouchTarget(
                    child: FTextField(
                      key: Key('lab-result-low-$index'),
                      control: FTextFieldControl.managed(controller: draft.low),
                      label: Text(l10n.recordLabResultLow),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                        signed: true,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: Spacing.sm),
                Expanded(
                  child: ImportedTouchTarget(
                    child: FTextField(
                      key: Key('lab-result-high-$index'),
                      control: FTextFieldControl.managed(
                        controller: draft.high,
                      ),
                      label: Text(l10n.recordLabResultHigh),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                        signed: true,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: Spacing.sm),
            ImportedTouchTarget(
              child: FTextField(
                key: Key('lab-result-range-$index'),
                control: FTextFieldControl.managed(controller: draft.rangeText),
                label: Text(l10n.recordLabResultRangeText),
                maxLength: 80,
              ),
            ),
            const SizedBox(height: Spacing.sm),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: ImportedTouchTarget(
                child: FButton(
                  key: Key('lab-result-remove-$index'),
                  variant: FButtonVariant.destructive,
                  onPress: onRemove,
                  child: Text(
                    l10n.recordLabRemoveResultAction,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Empty-state card with the create-lab-report entry point.
class LabReportAddCard extends StatelessWidget {
  const LabReportAddCard({
    super.key,
    this.buttonKey = const Key('lab-add-button'),
  });

  final Key buttonKey;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return FCard(
      child: Padding(
        padding: const EdgeInsets.all(Spacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.recordLabTimelineEmpty,
              style: context.theme.typography.body.sm.copyWith(
                color: SemanticColor.neutral.solid(context),
              ),
            ),
            const SizedBox(height: Spacing.md),
            ImportedTouchTarget(
              child: FButton(
                key: buttonKey,
                variant: FButtonVariant.outline,
                onPress: () => showLabReportEditorSheet(context),
                child: Text(
                  l10n.recordLabAddAction,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
