import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:luminous/app/auth_session_adapter.dart';
import 'package:luminous/app/composition/record/record_access.dart';
import 'package:luminous/core/providers/instrumentation/data_change_bus.dart';
import 'package:luminous/features/auth/domain/entities/session.dart';
import 'package:luminous/features/record/domain/entities/trend_aggregate.dart';
import 'package:luminous/features/record/domain/repositories/daily.dart';
import 'package:luminous/features/record/presentation/providers/dashboard.dart';
import 'package:luminous/features/record/presentation/providers/mini_trend.dart';
import 'package:luminous/shared/domain/failure.dart';

void main() {
  test('recordTrendPeriodProvider defaults to week and switches to month', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(container.read(recordTrendPeriodProvider), RecordTrendPeriod.week);
    container
        .read(recordTrendPeriodProvider.notifier)
        .setPeriod(RecordTrendPeriod.month);
    expect(container.read(recordTrendPeriodProvider), RecordTrendPeriod.month);
  });

  test(
    'miniTrendProvider fetches the selected date and period when signed in',
    () async {
      final repository = _CountingTrendRepository();
      final container = ProviderContainer(
        overrides: [
          authSessionProvider.overrideWith(_SignedInAuthSessionNotifier.new),
          dailyRecordTrendRepositoryProvider.overrideWithValue(repository),
          selectedRecordDateProvider.overrideWith(
            () => _FixedSelectedRecordDateNotifier(DateTime(2026, 7, 7)),
          ),
        ],
      );
      addTearDown(container.dispose);

      final report = await container.read(miniTrendProvider.future);
      expect(report.period, RecordTrendPeriod.week);
      expect(report.previousWindowStart, DateTime(2026, 6, 24));
      expect(report.previousWindowEnd, DateTime(2026, 6, 30));
      expect(repository.calls, hasLength(1));
      expect(repository.calls.single.date, DateTime(2026, 7, 7));
      expect(repository.calls.single.period, RecordTrendPeriod.week);
    },
  );

  test('signed-out preview never fetches trends', () async {
    final repository = _CountingTrendRepository();
    final container = ProviderContainer(
      overrides: [
        authSessionProvider.overrideWith(_SignedOutAuthSessionNotifier.new),
        dailyRecordTrendRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);

    final report = await container.read(miniTrendProvider.future);
    expect(report.aggregates, isEmpty);
    expect(repository.calls, isEmpty);
  });

  test(
    'dailyRecords change and period switch reload the trend report',
    () async {
      final repository = _CountingTrendRepository();
      final container = ProviderContainer(
        overrides: [
          authSessionProvider.overrideWith(_SignedInAuthSessionNotifier.new),
          dailyRecordTrendRepositoryProvider.overrideWithValue(repository),
          selectedRecordDateProvider.overrideWith(
            () => _FixedSelectedRecordDateNotifier(DateTime(2026, 7, 7)),
          ),
        ],
      );
      addTearDown(container.dispose);
      container.listen(miniTrendProvider, (_, _) {});

      await container.read(miniTrendProvider.future);
      final initial = repository.calls.length;
      container
          .read(dataChangeBusProvider.notifier)
          .emit(DataChangeTopic.dailyRecords);
      await container.read(miniTrendProvider.future);
      expect(repository.calls.length, greaterThan(initial));

      final beforePeriod = repository.calls.length;
      container
          .read(recordTrendPeriodProvider.notifier)
          .setPeriod(RecordTrendPeriod.month);
      await container.read(miniTrendProvider.future);
      expect(repository.calls.length, greaterThan(beforePeriod));
      expect(repository.calls.last.period, RecordTrendPeriod.month);
    },
  );
}

class _SignedInAuthSessionNotifier extends AuthSessionNotifier {
  @override
  AuthSessionState build() => AuthSessionState(
    isAuthenticated: true,
    isLoading: false,
    user: AuthUser(
      id: 'user-1',
      email: 'user@example.com',
      nickname: 'Lumi',
      avatar: null,
      emailVerifiedAt: DateTime.parse('2026-01-01T00:00:00Z'),
      createdAt: DateTime.parse('2026-01-01T00:00:00Z'),
      updatedAt: DateTime.parse('2026-01-02T00:00:00Z'),
    ),
  );
}

class _SignedOutAuthSessionNotifier extends AuthSessionNotifier {
  @override
  AuthSessionState build() => const AuthSessionState();
}

class _FixedSelectedRecordDateNotifier extends SelectedRecordDateNotifier {
  _FixedSelectedRecordDateNotifier(this.initialDate);

  final DateTime initialDate;

  @override
  DateTime build() => initialDate;
}

class _CountingTrendRepository implements DailyRecordTrendRepository {
  final List<({DateTime date, RecordTrendPeriod period})> calls = [];

  @override
  TaskEither<LucentFailure, RecordTrendReport> fetchTrends({
    required DateTime date,
    required RecordTrendPeriod period,
  }) {
    calls.add((date: date, period: period));
    return TaskEither.right(
      RecordTrendReport(
        period: period,
        windowStart: DateTime(2026, 7, 1),
        windowEnd: DateTime(2026, 7, 7),
        previousWindowStart: DateTime(2026, 6, 24),
        previousWindowEnd: DateTime(2026, 6, 30),
        aggregates: const [],
      ),
    );
  }
}
