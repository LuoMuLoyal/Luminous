import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminous/core/utils/record_time_format.dart';
import 'package:luminous/features/record/domain/entities/record.dart';
import 'package:luminous/features/record/presentation/widgets/imported/shared/imported_data.dart';
import 'package:luminous/features/record/presentation/widgets/imported/vitals/weight_trend_card.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Section adapter for the `vitals.weight_trend` component.
///
/// Collects weigh-in vitals from the selected day and the previous week, then
/// renders the vendored FITNS [WeightTrendCard] (MIT). Fewer than two valid
/// weigh-ins keep the card hidden; values in pounds are converted to grams,
/// never guessed.
class WeightTrendSection extends ConsumerWidget {
  const WeightTrendSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final records =
        ref.watch(importedRecentRecordsProvider).asData?.value ??
        const <DailyRecordItem>[];
    final byId = <String, DailyRecordItem>{
      for (final record in records) record.id: record,
    };
    final weighIns = <WeighIn>[];
    for (final record in byId.values) {
      final weighIn = _weighInFor(record);
      if (weighIn != null) weighIns.add(weighIn);
    }
    if (weighIns.length < 2) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context)!;
    String formatGrams(int grams) =>
        l10n.recordWeightTrendKg((grams / 1000).toStringAsFixed(1));

    return WeightTrendCard(
      key: const Key('weight-trend-card'),
      weighIns: weighIns,
      days: importedRecentHistoryDays,
      formatWeight: formatGrams,
      collectingLabel: l10n.recordWeightTrendCollecting,
      steadyLabel: l10n.recordWeightTrendSteady,
      weeklyHeadlineBuilder: (grams, gaining) {
        final amount = formatGrams(grams);
        return gaining
            ? l10n.recordWeightTrendGaining(amount)
            : l10n.recordWeightTrendLosing(amount);
      },
      noteLabel: l10n.recordWeightTrendNote,
    );
  }

  static WeighIn? _weighInFor(DailyRecordItem record) {
    if (record.kind != DailyRecordKind.vital) return null;
    final payload = record.payload;
    final vitalType = payload?['vitalType'];
    final unit = record.unit?.trim().toLowerCase();
    final isWeight =
        vitalType == 'weight' ||
        (vitalType == null && const <String>{'kg', 'lb', 'lbs'}.contains(unit));
    if (!isWeight) return null;

    final value = double.tryParse(record.value?.trim() ?? '');
    if (value == null || !value.isFinite || value <= 0) return null;
    final grams = switch (unit) {
      'kg' || '' || null => value * 1000,
      'lb' || 'lbs' => value * 453.59237,
      _ => null,
    };
    if (grams == null || grams <= 0) return null;
    final at = parseRecordDateTime(
      record.occurredAt,
      occurredTime: record.occurredTime,
    );
    if (at == null) return null;
    return (at: at, grams: grams.round());
  }
}
