import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/core/errors/user_message.dart';
import 'package:luminous/features/record/domain/entities/extensions/meal_plan.dart';
import 'package:luminous/features/record/presentation/providers/data_access.dart';
import 'package:luminous/features/record/presentation/providers/imported/plan.dart';
import 'package:luminous/features/record/presentation/widgets/imported/shared/editor_sheet.dart';
import 'package:luminous/features/record/presentation/widgets/imported/shared/touch_target.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Opens the create/edit sheet for a meal plan. Returns true when saved or
/// deleted so callers can refresh.
Future<bool> showPlanEditorSheet(
  BuildContext context, {
  MealPlan? initial,
}) async {
  final saved = await showImportedEditorSheet<bool>(
    context,
    (_) => _PlanEditor(initial: initial),
  );
  return saved ?? false;
}

class _PlanEditor extends ConsumerStatefulWidget {
  const _PlanEditor({this.initial});

  final MealPlan? initial;

  @override
  ConsumerState<_PlanEditor> createState() => _PlanEditorState();
}

class _PlanEditorState extends ConsumerState<_PlanEditor> {
  late final TextEditingController _title;
  late final TextEditingController _goal;
  late final TextEditingController _subtitle;
  late final TextEditingController _calories;
  late final TextEditingController _days;
  late final TextEditingController _mealsPerDay;
  late final TextEditingController _protein;
  late final TextEditingController _carbs;
  late final TextEditingController _fat;
  late final TextEditingController _tags;
  late final TextEditingController _difficulty;
  late final TextEditingController _day;
  late bool _active;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final p = widget.initial;
    _title = TextEditingController(text: p?.title ?? '');
    _goal = TextEditingController(text: p?.goal ?? '');
    _subtitle = TextEditingController(text: p?.subtitle ?? '');
    _calories = TextEditingController(text: p?.calories.toString() ?? '');
    _days = TextEditingController(text: p?.days.toString() ?? '');
    _mealsPerDay = TextEditingController(text: p?.mealsPerDay.toString() ?? '');
    _protein = TextEditingController(text: p?.proteinG?.toString() ?? '');
    _carbs = TextEditingController(text: p?.carbsG?.toString() ?? '');
    _fat = TextEditingController(text: p?.fatG?.toString() ?? '');
    _tags = TextEditingController(text: p?.tags.join(', ') ?? '');
    _difficulty = TextEditingController(text: p?.difficulty ?? '');
    _day = TextEditingController(text: p?.day.toString() ?? '');
    _active = p?.active ?? true;
  }

  @override
  void dispose() {
    for (final controller in [
      _title,
      _goal,
      _subtitle,
      _calories,
      _days,
      _mealsPerDay,
      _protein,
      _carbs,
      _fat,
      _tags,
      _difficulty,
      _day,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  String? _nonEmpty(TextEditingController c) {
    final text = c.text.trim();
    return text.isEmpty ? null : text;
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    final title = _title.text.trim();
    if (title.isEmpty) return _showError(l10n.recordEditorRequiredField);
    final calories = int.tryParse(_calories.text.trim());
    if (calories == null || calories < 1 || calories > 20000) {
      return _showError(l10n.recordPlanInvalidCalories);
    }
    final days = int.tryParse(_days.text.trim());
    if (days == null || days < 1 || days > 365) {
      return _showError(l10n.recordPlanInvalidDays);
    }
    final mealsPerDay = int.tryParse(_mealsPerDay.text.trim());
    if (mealsPerDay == null || mealsPerDay < 1 || mealsPerDay > 12) {
      return _showError(l10n.recordPlanInvalidMeals);
    }
    int? optionalMacro(TextEditingController c) {
      final text = c.text.trim();
      if (text.isEmpty) return null;
      final value = int.tryParse(text);
      return value != null && value >= 0 && value <= 2000 ? value : -1;
    }

    final protein = optionalMacro(_protein);
    final carbs = optionalMacro(_carbs);
    final fat = optionalMacro(_fat);
    if ([protein, carbs, fat].any((value) => value != null && value < 0)) {
      return _showError(l10n.recordPlanInvalidMacro);
    }
    final tags = _tags.text
        .split(RegExp(r'[,，]'))
        .map((tag) => tag.trim())
        .where((tag) => tag.isNotEmpty)
        .toList(growable: false);
    if (tags.length > 10 || tags.any((tag) => tag.length > 24)) {
      return _showError(l10n.recordPlanInvalidTags);
    }
    final dayText = _day.text.trim();
    final day = dayText.isEmpty ? 1 : int.tryParse(dayText);
    if (day == null || day < 1 || day > days) {
      return _showError(l10n.recordPlanInvalidDay);
    }

    setState(() {
      _saving = true;
      _error = null;
    });
    final repository = ref.read(planRepositoryProvider);
    final initial = widget.initial;
    final result = initial == null
        ? repository.createPlan(
            CreateMealPlanInput(
              title: title,
              goal: _nonEmpty(_goal),
              subtitle: _nonEmpty(_subtitle),
              calories: calories,
              days: days,
              mealsPerDay: mealsPerDay,
              proteinG: protein,
              carbsG: carbs,
              fatG: fat,
              tags: tags,
              difficulty: _nonEmpty(_difficulty),
              active: _active,
              day: day,
            ),
          )
        : repository.updatePlan(
            initial.id,
            UpdateMealPlanInput(
              title: title,
              goal: _nonEmpty(_goal),
              subtitle: _nonEmpty(_subtitle),
              calories: calories,
              days: days,
              mealsPerDay: mealsPerDay,
              proteinG: protein,
              carbsG: carbs,
              fatG: fat,
              tags: tags,
              difficulty: _nonEmpty(_difficulty),
              active: _active,
              day: day,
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
    ref.invalidate(activeMealPlanProvider);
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
        .read(planRepositoryProvider)
        .deletePlan(initial.id)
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
    ref.invalidate(activeMealPlanProvider);
    Navigator.of(context).pop(true);
  }

  Future<void> _showError(String message) async {
    setState(() => _error = message);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final editing = widget.initial != null;
    return ImportedEditorScaffold(
      title: editing
          ? l10n.recordPlanEditorEditTitle
          : l10n.recordPlanEditorCreateTitle,
      saveLabel: l10n.recordEditorSave,
      saveKey: const Key('plan-editor-save'),
      onSave: _save,
      saving: _saving,
      deleteLabel: editing ? l10n.recordEditorDelete : null,
      deleteKey: const Key('plan-editor-delete'),
      onDelete: editing ? _delete : null,
      errorText: _error,
      errorKey: const Key('plan-editor-error'),
      children: [
        ImportedTouchTarget(
          child: FTextField(
            key: const Key('plan-field-title'),
            control: FTextFieldControl.managed(controller: _title),
            label: Text(l10n.recordPlanFieldTitle),
            maxLength: 80,
          ),
        ),
        const SizedBox(height: Spacing.md),
        ImportedTouchTarget(
          child: FTextField(
            key: const Key('plan-field-goal'),
            control: FTextFieldControl.managed(controller: _goal),
            label: Text(l10n.recordPlanFieldGoal),
            maxLength: 40,
          ),
        ),
        const SizedBox(height: Spacing.md),
        ImportedTouchTarget(
          child: FTextField(
            key: const Key('plan-field-subtitle'),
            control: FTextFieldControl.managed(controller: _subtitle),
            label: Text(l10n.recordPlanFieldSubtitle),
            maxLength: 120,
          ),
        ),
        const SizedBox(height: Spacing.md),
        Row(
          children: [
            Expanded(
              child: ImportedTouchTarget(
                child: FTextField(
                  key: const Key('plan-field-calories'),
                  control: FTextFieldControl.managed(controller: _calories),
                  label: Text(l10n.recordPlanFieldCalories),
                  keyboardType: TextInputType.number,
                ),
              ),
            ),
            const SizedBox(width: Spacing.md),
            Expanded(
              child: ImportedTouchTarget(
                child: FTextField(
                  key: const Key('plan-field-days'),
                  control: FTextFieldControl.managed(controller: _days),
                  label: Text(l10n.recordPlanFieldDays),
                  keyboardType: TextInputType.number,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: Spacing.md),
        Row(
          children: [
            Expanded(
              child: ImportedTouchTarget(
                child: FTextField(
                  key: const Key('plan-field-meals-per-day'),
                  control: FTextFieldControl.managed(controller: _mealsPerDay),
                  label: Text(l10n.recordPlanFieldMealsPerDay),
                  keyboardType: TextInputType.number,
                ),
              ),
            ),
            const SizedBox(width: Spacing.md),
            Expanded(
              child: ImportedTouchTarget(
                child: FTextField(
                  key: const Key('plan-field-day'),
                  control: FTextFieldControl.managed(controller: _day),
                  label: Text(l10n.recordPlanFieldDay),
                  keyboardType: TextInputType.number,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: Spacing.md),
        Row(
          children: [
            Expanded(
              child: ImportedTouchTarget(
                child: FTextField(
                  key: const Key('plan-field-protein'),
                  control: FTextFieldControl.managed(controller: _protein),
                  label: Text(l10n.recordPlanFieldProtein),
                  keyboardType: TextInputType.number,
                ),
              ),
            ),
            const SizedBox(width: Spacing.md),
            Expanded(
              child: ImportedTouchTarget(
                child: FTextField(
                  key: const Key('plan-field-carbs'),
                  control: FTextFieldControl.managed(controller: _carbs),
                  label: Text(l10n.recordPlanFieldCarbs),
                  keyboardType: TextInputType.number,
                ),
              ),
            ),
            const SizedBox(width: Spacing.md),
            Expanded(
              child: ImportedTouchTarget(
                child: FTextField(
                  key: const Key('plan-field-fat'),
                  control: FTextFieldControl.managed(controller: _fat),
                  label: Text(l10n.recordPlanFieldFat),
                  keyboardType: TextInputType.number,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: Spacing.md),
        ImportedTouchTarget(
          child: FTextField(
            key: const Key('plan-field-tags'),
            control: FTextFieldControl.managed(controller: _tags),
            label: Text(l10n.recordPlanFieldTags),
          ),
        ),
        const SizedBox(height: Spacing.md),
        ImportedTouchTarget(
          child: FTextField(
            key: const Key('plan-field-difficulty'),
            control: FTextFieldControl.managed(controller: _difficulty),
            label: Text(l10n.recordPlanFieldDifficulty),
            maxLength: 24,
          ),
        ),
        const SizedBox(height: Spacing.md),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: Spacing.md,
          runSpacing: Spacing.sm,
          children: [
            Text(
              l10n.recordPlanFieldActive,
              style: context.theme.typography.body.sm,
            ),
            ImportedTouchTarget(
              child: FSwitch(
                key: const Key('plan-field-active'),
                value: _active,
                onChange: (value) => setState(() => _active = value),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
