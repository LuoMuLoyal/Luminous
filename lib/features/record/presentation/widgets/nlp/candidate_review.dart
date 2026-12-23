import 'package:forui/forui.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/core/l10n/context_l10n.dart';
import 'package:luminous/features/record/domain/entities/record.dart';
import 'package:luminous/features/record/presentation/controllers/nlp.dart';
import 'package:luminous/features/record/presentation/widgets/forms/form_fields.dart';
import 'package:luminous/features/record/presentation/widgets/nlp/candidate_editor.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class RecordNlpCandidateReview extends StatelessWidget {
  const RecordNlpCandidateReview({
    super.key,
    required this.state,
    required this.onToggleSelected,
    required this.onUpdateCandidate,
    required this.onRemove,
  });

  final RecordNlpState state;
  final void Function(int index, bool selected) onToggleSelected;
  final void Function(int index, RecordNlpCandidateDraft candidate)
  onUpdateCandidate;
  final ValueChanged<int> onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.theme.colors;

    final meta = state.resultMeta;
    final typography = context.theme.typography;
    if (meta == null) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.recordNlpCandidatesTitle(state.candidates.length),
          style: typography.display.xl.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: Spacing.sm),
        Text(
          meta.confirmationHint,
          style: typography.body.xs.copyWith(color: colors.foreground),
        ),
        const SizedBox(height: Spacing.sm),
        Text(
          l10n.recordNlpSelectedCountHint(state.selectedCount),
          style: typography.body.xs.copyWith(
            color: SemanticColor.neutral.solid(context),
          ),
        ),
        const SizedBox(height: Spacing.lg),
        for (var index = 0; index < state.candidates.length; index += 1) ...[
          _CandidateTile(
            index: index,
            item: state.candidates[index],
            enabled: !state.isSaving,
            onToggleSelected: (selected) => onToggleSelected(index, selected),
            onUpdate: (candidate) => onUpdateCandidate(index, candidate),
            onRemove: () => onRemove(index),
          ),
          if (index < state.candidates.length - 1)
            const SizedBox(height: Spacing.md),
        ],
      ],
    );
  }
}

class _CandidateTile extends StatelessWidget {
  const _CandidateTile({
    required this.index,
    required this.item,
    required this.enabled,
    required this.onToggleSelected,
    required this.onUpdate,
    required this.onRemove,
  });

  final int index;
  final RecordNlpCandidateDraft item;
  final bool enabled;
  final ValueChanged<bool> onToggleSelected;
  final ValueChanged<RecordNlpCandidateDraft> onUpdate;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final typography = context.theme.typography;

    return FCard(
      child: Padding(
        padding: const EdgeInsets.all(Spacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FCheckbox(
                  key: Key('record-nlp-candidate-select-$index'),
                  value: item.selected,
                  enabled: enabled,
                  onChange: enabled ? onToggleSelected : null,
                ),
                const SizedBox(width: Spacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _kindLabel(l10n, item.kind),
                        style: typography.body.md.copyWith(
                          color: SemanticColor.primary.solid(context),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: Spacing.xs),
                      Text(
                        _candidateTitle(l10n, item),
                        style: typography.body.sm.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                // 移除按钮是固有宽度:给宽度上限 + 标签省略,候选文字
                // (Expanded)才不会被挤到多行。
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 160),
                  child: FButton(
                    variant: FButtonVariant.ghost,
                    mainAxisSize: MainAxisSize.min,
                    onPress: enabled ? onRemove : null,
                    child: Flexible(
                      child: Text(
                        l10n.recordNlpRemoveAction,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: Spacing.md),
            RecordNlpCandidateEditor(
              index: index,
              item: item,
              enabled: enabled,
              onChanged: onUpdate,
            ),
            const SizedBox(height: Spacing.sm),
            Text(
              item.rationale,
              style: typography.body.xs.copyWith(
                color: SemanticColor.neutral.solid(context),
              ),
            ),
            if (item.saveFailure != null) ...[
              const SizedBox(height: Spacing.sm),
              Text(
                l10n.recordNlpCandidateSaveFailedHint,
                style: typography.body.xs.copyWith(
                  color: SemanticColor.destructive.solid(context),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _candidateTitle(AppLocalizations l10n, RecordNlpCandidateDraft item) {
    final title = item.title?.trim();
    if (title != null && title.isNotEmpty) return title;
    final value = item.value?.trim();
    final note = item.note?.trim();

    switch (item.kind) {
      case DailyRecordKind.water:
        if (value != null && value.isNotEmpty) {
          return '$value ${_waterUnitLabel(l10n, item.unit)}';
        }
      case DailyRecordKind.meal:
      case DailyRecordKind.symptom:
        if (value != null && value.isNotEmpty) return value;
      case DailyRecordKind.note:
        final preview = _previewText(note);
        if (preview != null) return preview;
      case DailyRecordKind.sleep:
        final summary = _sleepSummary(l10n, item.payload);
        if (summary != null) return summary;
      case DailyRecordKind.vital:
      case DailyRecordKind.mood:
      case DailyRecordKind.activity:
        break;
    }
    return _kindLabel(l10n, item.kind);
  }

  String _kindLabel(AppLocalizations l10n, DailyRecordKind kind) {
    return switch (kind) {
      DailyRecordKind.water => l10n.recordTypeWater,
      DailyRecordKind.meal => l10n.recordTypeMeal,
      DailyRecordKind.symptom => l10n.recordTypeSymptom,
      DailyRecordKind.note => l10n.recordCreateKindNote,
      DailyRecordKind.sleep => l10n.recordTypeSleep,
      _ => kind.name,
    };
  }

  String _waterUnitLabel(AppLocalizations l10n, String? unit) {
    return switch (normalizedWaterUnit(unit)) {
      dailyRecordWaterCupUnit => l10n.recordWaterUnitCup,
      dailyRecordWaterTimesUnit => l10n.recordWaterUnitTimes,
      _ => l10n.recordWaterUnitMl,
    };
  }

  String? _sleepSummary(AppLocalizations l10n, Map<String, dynamic>? payload) {
    final duration = payload?['durationMinutes'];
    if (duration is! num || duration <= 0) return null;
    final minutes = duration.round();
    final hoursPart = minutes ~/ 60;
    final minutePart = minutes % 60;
    if (minutePart == 0) {
      return '${l10n.recordSleepDurationLabel} $hoursPart${l10n.todayVitalSleepUnit}';
    }
    return '${l10n.recordSleepDurationLabel} $hoursPart${l10n.todayVitalSleepUnit} $minutePart${l10n.recordSleepMinutesUnit}';
  }

  String? _previewText(String? value) {
    if (value == null || value.isEmpty) return null;
    final singleLine = value.replaceAll('\n', ' ').trim();
    if (singleLine.isEmpty) return null;
    if (singleLine.length <= 24) return singleLine;
    return '${singleLine.substring(0, 24)}...';
  }
}
