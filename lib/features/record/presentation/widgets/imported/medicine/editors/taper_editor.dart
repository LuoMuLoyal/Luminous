import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:intl/intl.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/core/errors/user_message.dart';
import 'package:luminous/core/widgets/common/control/date_picker.dart';
import 'package:luminous/features/record/domain/entities/extensions/med_stock.dart';
import 'package:luminous/features/record/presentation/providers/data_access.dart';
import 'package:luminous/features/record/presentation/providers/imported/meds.dart';
import 'package:luminous/features/record/presentation/widgets/imported/shared/editor_sheet.dart';
import 'package:luminous/features/record/presentation/widgets/imported/shared/touch_target.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Opens the taper-plan editor for any medicine in [stock].
Future<bool> showTaperEditorSheet(
  BuildContext context, {
  required List<MedStockItem> stock,
  required String initialMedId,
  TaperData? initialTaper,
}) async {
  final saved = await showImportedEditorSheet<bool>(
    context,
    (_) => _TaperEditor(
      stock: stock,
      initialMedId: initialMedId,
      initialTaper: initialTaper,
    ),
  );
  return saved ?? false;
}

class _TaperPhaseDraft {
  _TaperPhaseDraft([TaperPhase? phase])
    : dose = TextEditingController(
        text: phase == null ? '' : _formatNumber(phase.dose),
      ),
      unit = TextEditingController(text: phase?.unit ?? ''),
      days = TextEditingController(text: phase?.days?.toString() ?? '');

  final TextEditingController dose;
  final TextEditingController unit;
  final TextEditingController days;

  void dispose() {
    dose.dispose();
    unit.dispose();
    days.dispose();
  }

  static String _formatNumber(double value) =>
      value == value.roundToDouble() ? value.toStringAsFixed(0) : '$value';
}

class _TaperEditor extends ConsumerStatefulWidget {
  const _TaperEditor({
    required this.stock,
    required this.initialMedId,
    this.initialTaper,
  });

  final List<MedStockItem> stock;
  final String initialMedId;
  final TaperData? initialTaper;

  @override
  ConsumerState<_TaperEditor> createState() => _TaperEditorState();
}

class _TaperEditorState extends ConsumerState<_TaperEditor> {
  late String _medId;
  late DateTime _startDate;
  final List<_TaperPhaseDraft> _phases = [];
  bool _hasExistingTaper = false;
  bool _loadingMed = false;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _medId = widget.initialMedId;
    _applyTaper(widget.initialTaper);
  }

  @override
  void dispose() {
    for (final phase in _phases) {
      phase.dispose();
    }
    super.dispose();
  }

  void _applyTaper(TaperData? taper) {
    for (final phase in _phases) {
      phase.dispose();
    }
    _phases.clear();
    _hasExistingTaper = taper != null && taper.phases.isNotEmpty;
    if (taper != null && taper.phases.isNotEmpty) {
      _startDate = taper.startDate ?? _dateOnly(DateTime.now());
      _phases.addAll(taper.phases.map(_TaperPhaseDraft.new));
    } else {
      _startDate = _dateOnly(DateTime.now());
      _phases.add(_TaperPhaseDraft());
    }
  }

  DateTime _dateOnly(DateTime value) =>
      DateTime(value.year, value.month, value.day);

  Future<void> _chooseMedicine(String? medId) async {
    if (medId == null || medId == _medId || _loadingMed) return;
    setState(() {
      _medId = medId;
      _loadingMed = true;
      _error = null;
    });
    final either = await ref.read(medsRepositoryProvider).getTaper(medId).run();
    if (!mounted || medId != _medId) return;
    final failure = either.fold((failure) => failure, (_) => null);
    if (failure != null) {
      setState(() {
        _loadingMed = false;
        _error = userMessageFromError(
          failure,
          l10n: AppLocalizations.of(context)!,
        );
      });
      return;
    }
    final taper = either.getRight().toNullable();
    setState(() {
      _loadingMed = false;
      _applyTaper(taper);
    });
  }

  Future<void> _pickStartDate() async {
    final now = _dateOnly(DateTime.now());
    final picked = await showForuiDatePicker(
      context,
      initial: _startDate,
      first: DateTime(now.year - 5),
      last: DateTime(now.year + 10, 12, 31),
    );
    if (picked == null) return;
    setState(() => _startDate = _dateOnly(picked));
  }

  void _addPhase() {
    if (_phases.length >= 20) return;
    setState(() => _phases.add(_TaperPhaseDraft()));
  }

  void _removePhase(int index) {
    if (_phases.length <= 1) return;
    setState(() => _phases.removeAt(index).dispose());
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    if (_loadingMed) return;
    if (_phases.isEmpty || _phases.length > 20) {
      return _showError(l10n.recordTaperInvalidPhases);
    }
    final inputs = <TaperPhaseInput>[];
    for (final draft in _phases) {
      final dose = double.tryParse(draft.dose.text.trim());
      if (dose == null || dose <= 0 || dose > 10000) {
        return _showError(l10n.recordTaperInvalidDose);
      }
      final unit = draft.unit.text.trim();
      if (unit.isEmpty || unit.length > 16) {
        return _showError(l10n.recordTaperInvalidUnit);
      }
      final daysText = draft.days.text.trim();
      final days = daysText.isEmpty ? null : int.tryParse(daysText);
      if (daysText.isNotEmpty && (days == null || days < 1 || days > 365)) {
        return _showError(l10n.recordTaperInvalidDays);
      }
      inputs.add(TaperPhaseInput(dose: dose, unit: unit, days: days));
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    final either = await ref
        .read(medsRepositoryProvider)
        .saveTaper(
          _medId,
          SaveTaperInput(startDate: _startDate, phases: inputs),
        )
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
    ref.invalidate(importedMedTaperProvider(_medId));
    ref.invalidate(importedFirstTaperProvider);
    Navigator.of(context).pop(true);
  }

  Future<void> _delete() async {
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
        .read(medsRepositoryProvider)
        .deleteTaper(_medId)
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
    ref.invalidate(importedMedTaperProvider(_medId));
    ref.invalidate(importedFirstTaperProvider);
    Navigator.of(context).pop(true);
  }

  Future<void> _showError(String message) async {
    setState(() => _error = message);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final names = {for (final item in widget.stock) item.medId: item.name};
    return ImportedEditorScaffold(
      title: l10n.recordTaperEditorTitle,
      saveLabel: l10n.recordEditorSave,
      saveKey: const Key('taper-editor-save'),
      onSave: _save,
      saving: _saving,
      deleteLabel: _hasExistingTaper ? l10n.recordEditorDelete : null,
      deleteKey: const Key('taper-editor-delete'),
      onDelete: _hasExistingTaper ? _delete : null,
      errorText: _error,
      errorKey: const Key('taper-editor-error'),
      children: [
        ImportedTouchTarget(
          child: FSelect<String>.rich(
            key: const Key('taper-field-medicine'),
            label: Text(l10n.recordTaperFieldMedicine),
            format: (value) => names[value] ?? value,
            control: FSelectControl.lifted(
              value: _medId,
              onChange: (value) => unawaited(_chooseMedicine(value)),
            ),
            children: [
              for (final item in widget.stock)
                FSelectItem.item(title: Text(item.name), value: item.medId),
            ],
          ),
        ),
        const SizedBox(height: Spacing.md),
        Text(
          l10n.recordTaperFieldStartDate,
          style: context.theme.typography.body.xs.copyWith(
            color: SemanticColor.neutral.solid(context),
          ),
        ),
        const SizedBox(height: Spacing.xs),
        ImportedTouchTarget(
          child: FButton(
            key: const Key('taper-field-start-date'),
            variant: FButtonVariant.outline,
            onPress: _pickStartDate,
            child: Text(
              DateFormat('yyyy-MM-dd').format(_startDate),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
        const SizedBox(height: Spacing.lg),
        Text(
          l10n.recordTaperFieldPhases,
          style: context.theme.typography.body.sm.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: Spacing.sm),
        if (_loadingMed)
          Padding(
            padding: const EdgeInsets.all(Spacing.md),
            child: Text(l10n.recordTaperLoading),
          )
        else
          for (var index = 0; index < _phases.length; index++) ...[
            _PhaseCard(
              index: index,
              draft: _phases[index],
              canRemove: _phases.length > 1,
              onRemove: () => _removePhase(index),
            ),
            const SizedBox(height: Spacing.md),
          ],
        ImportedTouchTarget(
          child: FButton(
            key: const Key('taper-add-phase-button'),
            variant: FButtonVariant.outline,
            onPress: _loadingMed ? null : _addPhase,
            child: Text(
              l10n.recordTaperAddPhaseAction,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ],
    );
  }
}

class _PhaseCard extends StatelessWidget {
  const _PhaseCard({
    required this.index,
    required this.draft,
    required this.canRemove,
    required this.onRemove,
  });

  final int index;
  final _TaperPhaseDraft draft;
  final bool canRemove;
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
            Row(
              children: [
                Expanded(
                  child: ImportedTouchTarget(
                    child: FTextField(
                      key: Key('taper-phase-dose-$index'),
                      control: FTextFieldControl.managed(
                        controller: draft.dose,
                      ),
                      label: Text(l10n.recordTaperFieldDose),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: Spacing.sm),
                Expanded(
                  child: ImportedTouchTarget(
                    child: FTextField(
                      key: Key('taper-phase-unit-$index'),
                      control: FTextFieldControl.managed(
                        controller: draft.unit,
                      ),
                      label: Text(l10n.recordTaperFieldUnit),
                      maxLength: 16,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: Spacing.sm),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: ImportedTouchTarget(
                    child: FTextField(
                      key: Key('taper-phase-days-$index'),
                      control: FTextFieldControl.managed(
                        controller: draft.days,
                      ),
                      label: Text(l10n.recordTaperFieldDays),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ),
                if (canRemove) ...[
                  const SizedBox(width: Spacing.sm),
                  ImportedTouchTarget(
                    child: FButton(
                      key: Key('taper-phase-remove-$index'),
                      variant: FButtonVariant.destructive,
                      onPress: onRemove,
                      child: Text(
                        l10n.recordTaperRemovePhaseAction,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
