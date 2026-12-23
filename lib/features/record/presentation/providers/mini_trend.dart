import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminous/core/providers/channel.dart';
import 'package:luminous/core/providers/instrumentation/data_change_bus.dart';
import 'package:luminous/core/providers/session/auth_guarded.dart';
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
/// report without firing any request. Data comes from the server-side
/// `/record/trends` aggregation through [DailyRecordTrendRepository].
final miniTrendProvider = FutureProvider<RecordTrendReport>(
  retry: _noMiniTrendRetry,
  (ref) async {
    ref.watch(dataChangeVersionProvider(DataChangeTopic.dailyRecords));
    final anchor = ref.watch(selectedRecordDateProvider);
    final period = ref.watch(recordTrendPeriodProvider);
    final repository = ref.watch(dailyRecordTrendRepositoryProvider);

    return authGuarded(
      ref: ref,
      fetch: () => unwrapFailure(
        repository.fetchTrends(date: anchor, period: period).run(),
        timeout: const Duration(seconds: 5),
      ),
      signedOutFallback: () async =>
          RecordTrendReport.empty(period: period, anchor: anchor),
    );
  },
);
