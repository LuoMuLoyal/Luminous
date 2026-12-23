import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:luminous/app/auth_session_adapter.dart';
import 'package:luminous/app/composition/record/record_access.dart';
import 'package:luminous/core/providers/instrumentation/data_change_bus.dart';
import 'package:luminous/features/auth/domain/entities/session.dart';
import 'package:luminous/features/record/application/usecases/record_trend.dart';
import 'package:luminous/features/record/domain/entities/record.dart';
import 'package:luminous/features/record/domain/entities/trend_aggregate.dart';
import 'package:luminous/features/record/domain/repositories/daily.dart';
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

  test('miniTrendProvider returns report when signed in', () async {
    final repository = _CountingDailyRepository();
    final container = ProviderContainer(
      overrides: [
        authSessionProvider.overrideWith(_SignedInAuthSessionNotifier.new),
        dailyRecordRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);

    final report = await container.read(miniTrendProvider.future);
    expect(report.aggregates, hasLength(recordTrendKinds.length));
    expect(repository.fetchCalls, greaterThan(0));
  });

  test('signed-out preview never fetches records', () async {
    final repository = _CountingDailyRepository();
    final container = ProviderContainer(
      overrides: [
        authSessionProvider.overrideWith(_SignedOutAuthSessionNotifier.new),
        dailyRecordRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);

    final report = await container.read(miniTrendProvider.future);
    expect(report.aggregates, isEmpty);
    expect(repository.fetchCalls, 0);
  });

  test(
    'dailyRecords data change and period switch reload the report',
    () async {
      final repository = _CountingDailyRepository();
      final container = ProviderContainer(
        overrides: [
          authSessionProvider.overrideWith(_SignedInAuthSessionNotifier.new),
          dailyRecordRepositoryProvider.overrideWithValue(repository),
        ],
      );
      addTearDown(container.dispose);
      container.listen(miniTrendProvider, (_, _) {});

      await container.read(miniTrendProvider.future);
      final initial = repository.fetchCalls;
      container
          .read(dataChangeBusProvider.notifier)
          .emit(DataChangeTopic.dailyRecords);
      await container.read(miniTrendProvider.future);
      expect(repository.fetchCalls, greaterThan(initial));

      final beforePeriod = repository.fetchCalls;
      container
          .read(recordTrendPeriodProvider.notifier)
          .setPeriod(RecordTrendPeriod.month);
      await container.read(miniTrendProvider.future);
      expect(repository.fetchCalls, greaterThan(beforePeriod));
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

class _CountingDailyRepository implements DailyRecordRepository {
  int fetchCalls = 0;

  @override
  TaskEither<LucentFailure, DailyRecordListData> fetchRecords(
    String date, {
    String? kind,
    int page = 1,
    int pageSize = 50,
  }) {
    fetchCalls += 1;
    return TaskEither.right(
      const DailyRecordListData(items: <DailyRecordItem>[], total: 0),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
