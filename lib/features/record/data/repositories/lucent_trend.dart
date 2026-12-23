import 'package:fpdart/fpdart.dart';
import 'package:luminous/core/network/contract/error_mapper.dart';
import 'package:luminous/core/network/wire_time.dart';
import 'package:luminous/features/record/data/datasources/record.dart';
import 'package:luminous/features/record/domain/entities/trend_aggregate.dart';
import 'package:luminous/features/record/domain/repositories/daily.dart';
import 'package:luminous/shared/domain/failure.dart';

/// Server-backed implementation of [DailyRecordTrendRepository].
///
/// Transport failures are mapped at this repository boundary with
/// [LucentErrorMapper.fromObject]; malformed trend payloads stay protocol
/// exceptions and surface as `Left(unknown)`.
class LucentRecordTrendRepository implements DailyRecordTrendRepository {
  const LucentRecordTrendRepository({required this.dataSource});

  final DailyRecordRemoteDataSource dataSource;

  @override
  TaskEither<LucentFailure, RecordTrendReport> fetchTrends({
    required DateTime date,
    required RecordTrendPeriod period,
  }) {
    return TaskEither.tryCatch(
      () =>
          dataSource.fetchTrends(date: formatWireDateKey(date), period: period),
      (error, stackTrace) => LucentErrorMapper.fromObject(error),
    );
  }
}
