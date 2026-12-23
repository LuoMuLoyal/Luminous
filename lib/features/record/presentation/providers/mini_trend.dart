import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminous/core/logger/log_level.dart';
import 'package:luminous/core/providers/channel.dart';
import 'package:luminous/core/providers/instrumentation/data_change_bus.dart';
import 'package:luminous/core/providers/session/auth_guarded.dart';
import 'package:luminous/features/record/application/usecases/record_trend.dart';
import 'package:luminous/features/record/domain/entities/trend_aggregate.dart';
import 'package:luminous/features/record/presentation/providers/dashboard.dart';
import 'package:luminous/features/record/presentation/providers/data_access.dart';

Duration? _noMiniTrendRetry(int retryCount, Object error) => null;

/// Week / month switch for the inline mini trend card.
class RecordTrendPeriodNotifier extends Notifier<RecordTrendPeriod> {
  @override
  RecordTrendPeriod build() => RecordTrendPeriod.week;

  void setPeriod(RecordTrendPeriod value) {
    if (state == value) return;
    state = value;
  }
}

final recordTrendPeriodProvider =
    NotifierProvider<RecordTrendPeriodNotifier, RecordTrendPeriod>(
      RecordTrendPeriodNotifier.new,
    );

/// Mini trend report anchored at the selected record date.
///
/// Mirrors `recordDashboardProvider`: watches `dailyRecords` changes, guards
/// auth, keeps the 5s timeout, and degrades signed-out preview to an empty
/// report without firing any request.
final miniTrendProvider = FutureProvider<RecordTrendReport>(
  retry: _noMiniTrendRetry,
  (ref) async {
    ref.watch(dataChangeVersionProvider(DataChangeTopic.dailyRecords));
    final anchor = ref.watch(selectedRecordDateProvider);
    final period = ref.watch(recordTrendPeriodProvider);
    final repository = ref.watch(dailyRecordRepositoryProvider);

    return authGuarded(
      ref: ref,
      fetch: () {
        final future = loadRecordTrendReport(
          repository: repository,
          anchor: anchor,
          period: period,
          onDayFailed: (date, failure) {
            appTalker.warning(
              'mini_trend: fetchRecords($date) failed: $failure',
            );
          },
        );
        return unwrapFailure(future, timeout: const Duration(seconds: 5));
      },
      signedOutFallback: () async =>
          RecordTrendReport.empty(period: period, anchor: anchor),
    );
  },
);
