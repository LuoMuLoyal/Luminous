import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:fpdart/fpdart.dart';
import 'package:luminous/app/composition/components/registry.dart';
import 'package:luminous/app/composition/record/record_access.dart';
import 'package:luminous/features/record/domain/entities/trend_aggregate.dart';
import 'package:luminous/features/record/domain/repositories/daily.dart';
import 'package:luminous/shared/domain/failure.dart';

import 'layout_remote.dart';

/// Component-system overrides for widget tests.
///
/// The app installs the same overrides in `main.dart` (composition root). A test
/// that renders a whole page or a section needs them too, otherwise
/// `ComponentHost` finds an empty registry and renders nothing.
///
/// 布局仓储也在这里兜底：生产装配会发 `GET /layouts`，测试里没有网络与
/// token，请求会挂着并留下未完成的 Timer（表现为「A Timer is still pending」）。
List<Override> compositionTestOverrides() => [
  ...compositionProviderOverrides(),
  fakeLayoutRepositoryOverride(),
  dailyRecordTrendRepositoryProvider.overrideWithValue(
    const _EmptyDailyRecordTrendRepository(),
  ),
];

/// Test-only trend read stub: page tests focus on the existing sections and
/// keep the mini trend card in its signed-in empty state without network I/O.
class _EmptyDailyRecordTrendRepository implements DailyRecordTrendRepository {
  const _EmptyDailyRecordTrendRepository();

  @override
  TaskEither<LucentFailure, RecordTrendReport> fetchTrends({
    required DateTime date,
    required RecordTrendPeriod period,
  }) {
    return TaskEither.right(
      RecordTrendReport.empty(period: period, anchor: date),
    );
  }
}
