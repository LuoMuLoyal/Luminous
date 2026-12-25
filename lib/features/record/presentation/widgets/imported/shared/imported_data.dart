import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminous/core/providers/instrumentation/data_change_bus.dart';
import 'package:luminous/core/utils/record_time_format.dart';
import 'package:luminous/features/record/domain/entities/record.dart';
import 'package:luminous/features/record/presentation/providers/dashboard.dart';
import 'package:luminous/features/record/presentation/providers/data_access.dart';
import 'package:luminous/features/record/presentation/utils/meal_analysis_view_data.dart';

export 'package:luminous/app/composition/record/health_trails.dart'
    show importedTrailProvider;

/// How many calendar days [importedRecentRecordsProvider] loads, including the
/// selected day: today plus the previous seven days (enough for a one-week
/// weigh-in slope and a seven-night sleep average).
const int importedRecentHistoryDays = 8;

/// Loads full records (including payloads) for the selected record date.
///
/// Used by imported meal/sleep/activity components that need structured payload
/// fields not carried by the timeline projection.
final importedDayRecordsProvider =
    FutureProvider.autoDispose<List<DailyRecordItem>>((ref) async {
      ref.watch(dataChangeVersionProvider(DataChangeTopic.dailyRecords));
      final selectedDate = ref.watch(selectedRecordDateProvider);
      final result = await ref
          .watch(dailyRecordRepositoryProvider)
          .fetchRecords(formatRecordDate(selectedDate), pageSize: 200)
          .run();
      return result.fold((failure) => throw failure, (data) => data.items);
    });

/// Full meal analyses for the selected day's meal records.
final importedDayMealAnalysesProvider =
    FutureProvider.autoDispose<List<MealAnalysisViewData>>((ref) async {
      final records = await ref.watch(importedDayRecordsProvider.future);
      final analyses = <MealAnalysisViewData>[];
      for (final record in records) {
        if (record.kind != DailyRecordKind.meal) continue;
        final analysis = await ref.watch(
          mealAnalysisProvider(record.id).future,
        );
        if (analysis != null) analyses.add(analysis);
      }
      return analyses;
    });

/// Loads the selected day plus the previous seven calendar days.
///
/// Reuses [DailyRecordRepository]'s cache-first per-day read instead of
/// fabricating history; callers skip missing nights/weigh-ins rather than
/// synthesizing values. Mounted only by opt-in imported components.
final importedRecentRecordsProvider =
    FutureProvider.autoDispose<List<DailyRecordItem>>((ref) async {
      ref.watch(dataChangeVersionProvider(DataChangeTopic.dailyRecords));
      final selectedDate = ref.watch(selectedRecordDateProvider);
      final repository = ref.watch(dailyRecordRepositoryProvider);
      final dates = <DateTime>[
        for (var offset = 0; offset < importedRecentHistoryDays; offset += 1)
          DateTime(
            selectedDate.year,
            selectedDate.month,
            selectedDate.day - offset,
          ),
      ];
      final pages = await Future.wait(
        dates.map(
          (date) => repository
              .fetchRecords(formatRecordDate(date), pageSize: 100)
              .run(),
        ),
      );
      return <DailyRecordItem>[
        for (final page in pages)
          ...page.fold((failure) => throw failure, (data) => data.items),
      ];
    });
