import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:intl/intl.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/core/errors/user_message.dart';
import 'package:luminous/core/widgets/common/control/date_picker.dart';
import 'package:luminous/core/widgets/common/control/pill_chip.dart';
import 'package:luminous/features/record/domain/entities/extensions/cycle_entry.dart';
import 'package:luminous/features/record/presentation/providers/data_access.dart';
import 'package:luminous/features/record/presentation/providers/imported/cycle.dart';
import 'package:luminous/features/record/presentation/widgets/imported/shared/editor_sheet.dart';
import 'package:luminous/features/record/presentation/widgets/imported/shared/touch_target.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Opens the create/edit sheet for a cycle event.
Future<bool> showCycleEventEditorSheet(
  BuildContext context, {
  required DateTime initialDate,
  CycleEntry? initial,
}) async {
  final saved = await showImportedEditorSheet<bool>(
    context,
    (_) => _CycleEventEditor(initialDate: initialDate, initial: initial),
  );
  return saved ?? false;
}

class _CycleEventEditor extends ConsumerStatefulWidget {
  const _CycleEventEditor({required this.initialDate, this.initial});

  final DateTime initialDate;
  final CycleEntry? initial;

  @override
  ConsumerState<_CycleEventEditor> createState() => _CycleEventEditorState();
}

class _CycleEventEditorState extends ConsumerState<_CycleEventEditor> {
  late DateTime _date;
  late CycleEntryType _type;
  late CycleFlow? _flow;
  late final TextEditingController _symptoms;
  late bool _predicted;
  late bool _uncertain;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _date = _dateOnly(initial?.date ?? widget.initialDate);
    _type = initial?.type ?? CycleEntryType.period;
    _flow =
        initial?.flow ??
        (_type == CycleEntryType.period ? CycleFlow.medium : null);
    _symptoms = TextEditingController(text: initial?.symptoms.join(', ') ?? '');
    _predicted = initial?.predicted ?? false;
    _uncertain = initial?.uncertain ?? false;
  }

  @override
  void dispose() {
    _symptoms.dispose();
    super.dispose();
  }

  static DateTime _dateOnly(DateTime value) =>
      DateTime(value.year, value.month, value.day);

  Future<void> _pickDate() async {
    final now = _dateOnly(DateTime.now());
    final picked = await showForuiDatePicker(
      context,
      initial: _date,
      first: DateTime(now.year - 5),
      last: DateTime(now.year + 2, 12, 31),
    );
    if (picked == null) return;
    setState(() => _date = _dateOnly(picked));
  }

  CycleFlow? _parseFlow(CycleFlow? flow) {
    if (_type != CycleEntryType.period) return null;
    return flow;
  }

  void _invalidateMonths(CycleEntry? initial) {
    final months = <DateTime>{
      DateTime(_date.year, _date.month),
      DateTime(widget.initialDate.year, widget.initialDate.month),
      if (initial != null) DateTime(initial.date.year, initial.date.month),
    };
    for (final month in months) {
      ref.invalidate(importedCycleEventsProvider(month));
    }
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    final symptoms = _symptoms.text
        .split(RegExp(r'[,，]'))
        .map((symptom) => symptom.trim())
        .where((symptom) => symptom.isNotEmpty)
        .toSet()
        .toList(growable: false);
    if (symptoms.length > 20 || symptoms.any((s) => s.length > 40)) {
      return _showError(l10n.recordCycleInvalidSymptoms);
    }
    final effectiveSymptoms = _type == CycleEntryType.symptoms
        ? symptoms
        : const <String>[];
    final flow =
        _parseFlow(_flow) ??
        (_type == CycleEntryType.period ? CycleFlow.medium : null);

    setState(() {
      _saving = true;
      _error = null;
    });
    final repository = ref.read(cycleRepositoryProvider);
    final initial = widget.initial;
    final result = initial == null
        ? repository.createCycle(
            CreateCycleInput(
              date: _date,
              type: _type,
              flow: flow,
              symptoms: effectiveSymptoms,
              predicted: _predicted,
              uncertain: _uncertain,
            ),
          )
        : repository.updateCycle(
            initial.id,
            UpdateCycleInput(
              date: _date,
              type: _type,
              flow: flow,
              symptoms: effectiveSymptoms,
              predicted: _predicted,
              uncertain: _uncertain,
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
    _invalidateMonths(initial);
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
        .read(cycleRepositoryProvider)
        .deleteCycle(initial.id)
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
    _invalidateMonths(initial);
    Navigator.of(context).pop(true);
  }

  Future<void> _showError(String message) async {
    setState(() => _error = message);
  }

  String _typeLabel(AppLocalizations l10n, CycleEntryType type) =>
      switch (type) {
        CycleEntryType.period => l10n.recordCycleTypePeriod,
        CycleEntryType.symptoms => l10n.recordCycleTypeSymptoms,
        CycleEntryType.intimacy => l10n.recordCycleTypeIntimacy,
        CycleEntryType.fertile => l10n.recordCycleTypeFertile,
      };

  String _flowLabel(AppLocalizations l10n, CycleFlow flow) => switch (flow) {
    CycleFlow.none => l10n.recordCycleFlowNone,
    CycleFlow.light => l10n.recordCycleFlowLight,
    CycleFlow.medium => l10n.recordCycleFlowMedium,
    CycleFlow.heavy => l10n.recordCycleFlowHeavy,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final editing = widget.initial != null;
    return ImportedEditorScaffold(
      title: editing
          ? l10n.recordCycleEditorEditTitle
          : l10n.recordCycleEditorCreateTitle,
      saveLabel: l10n.recordEditorSave,
      saveKey: const Key('cycle-editor-save'),
      onSave: _save,
      saving: _saving,
      deleteLabel: editing ? l10n.recordEditorDelete : null,
      deleteKey: const Key('cycle-editor-delete'),
      onDelete: editing ? _delete : null,
      errorText: _error,
      errorKey: const Key('cycle-editor-error'),
      children: [
        Text(
          l10n.recordCycleFieldDate,
          style: context.theme.typography.body.xs.copyWith(
            color: SemanticColor.neutral.solid(context),
          ),
        ),
        const SizedBox(height: Spacing.xs),
        ImportedTouchTarget(
          child: FButton(
            key: const Key('cycle-field-date'),
            variant: FButtonVariant.outline,
            onPress: _pickDate,
            child: Text(
              DateFormat('yyyy-MM-dd').format(_date),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
        const SizedBox(height: Spacing.md),
        Text(
          l10n.recordCycleFieldType,
          style: context.theme.typography.body.xs.copyWith(
            color: SemanticColor.neutral.solid(context),
          ),
        ),
        const SizedBox(height: Spacing.xs),
        Wrap(
          spacing: Spacing.sm,
          runSpacing: Spacing.sm,
          children: [
            for (final type in CycleEntryType.values)
              ImportedTouchTarget(
                child: PillChip(
                  key: Key('cycle-type-${type.name}'),
                  label: _typeLabel(l10n, type),
                  selected: _type == type,
                  onPress: () => setState(() {
                    _type = type;
                    if (type == CycleEntryType.period && _flow == null) {
                      _flow = CycleFlow.medium;
                    }
                  }),
                ),
              ),
          ],
        ),
        if (_type == CycleEntryType.period) ...[
          const SizedBox(height: Spacing.md),
          Text(
            l10n.recordCycleFieldFlow,
            style: context.theme.typography.body.xs.copyWith(
              color: SemanticColor.neutral.solid(context),
            ),
          ),
          const SizedBox(height: Spacing.xs),
          Wrap(
            spacing: Spacing.sm,
            runSpacing: Spacing.sm,
            children: [
              for (final flow in CycleFlow.values)
                ImportedTouchTarget(
                  child: PillChip(
                    key: Key('cycle-flow-${flow.name}'),
                    label: _flowLabel(l10n, flow),
                    selected: _flow == flow,
                    onPress: () => setState(() => _flow = flow),
                  ),
                ),
            ],
          ),
        ],
        if (_type == CycleEntryType.symptoms) ...[
          const SizedBox(height: Spacing.md),
          ImportedTouchTarget(
            child: FTextField(
              key: const Key('cycle-field-symptoms'),
              control: FTextFieldControl.managed(controller: _symptoms),
              label: Text(l10n.recordCycleFieldSymptoms),
              hint: l10n.recordCycleFieldSymptomsHint,
            ),
          ),
        ],
        const SizedBox(height: Spacing.md),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: Spacing.md,
          runSpacing: Spacing.sm,
          children: [
            Text(
              l10n.recordCycleFieldPredicted,
              style: context.theme.typography.body.sm,
            ),
            ImportedTouchTarget(
              child: FSwitch(
                key: const Key('cycle-field-predicted'),
                value: _predicted,
                onChange: (value) => setState(() => _predicted = value),
              ),
            ),
          ],
        ),
        const SizedBox(height: Spacing.sm),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: Spacing.md,
          runSpacing: Spacing.sm,
          children: [
            Text(
              l10n.recordCycleFieldUncertain,
              style: context.theme.typography.body.sm,
            ),
            ImportedTouchTarget(
              child: FSwitch(
                key: const Key('cycle-field-uncertain'),
                value: _uncertain,
                onChange: (value) => setState(() => _uncertain = value),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
