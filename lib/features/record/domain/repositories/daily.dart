import 'package:fpdart/fpdart.dart';
import 'package:luminous/features/record/domain/entities/candidates.dart';
import 'package:luminous/features/record/domain/entities/inputs.dart';
import 'package:luminous/features/record/domain/entities/record.dart';
import 'package:luminous/features/record/domain/entities/trend_aggregate.dart';
import 'package:luminous/shared/domain/failure.dart';

/// Domain interface for reading and writing daily records.
///
/// Repository boundary: every expected recoverable failure (network, server
/// business failure) is a `TaskEither` Left produced via
/// `LucentErrorMapper.fromObject`; a legal empty page / empty summary stays a
/// Right. A non-`problem+json` or malformed HTTP error body keeps the mapper's
/// `FormatException` (protocol invariant) and propagates directly from
/// `.run()`.
abstract class DailyRecordRepository {
  TaskEither<LucentFailure, DailyRecordListData> fetchRecords(
    String date, {
    String? kind,
    int page = 1,
    int pageSize = 50,
  });
  TaskEither<LucentFailure, DailyRecordSummaryData> fetchSummary(String date);
  TaskEither<LucentFailure, DailyRecordItem> get(String id);
  TaskEither<LucentFailure, DailyRecordAttachmentInput> uploadImage(
    DailyRecordImageUploadInput input,
  );
  TaskEither<LucentFailure, DailyRecordCandidateResult> generateCandidates({
    required String text,
    required String occurredAt,
  });
  TaskEither<LucentFailure, DailyRecordItem> create(
    DailyRecordCreateInput input,
  );
  TaskEither<LucentFailure, DailyRecordItem> update(
    String id,
    DailyRecordUpdateInput input,
  );
  TaskEither<LucentFailure, void> delete(String id);
}

/// Domain read port for the server-side daily-record trend aggregation.
///
/// Kept separate from [DailyRecordRepository] so existing record fakes and
/// write-path tests do not need to implement trend reads. Recoverable failures
/// are `TaskEither` Left via `LucentErrorMapper.fromObject`.
abstract interface class DailyRecordTrendRepository {
  TaskEither<LucentFailure, RecordTrendReport> fetchTrends({
    required DateTime date,
    required RecordTrendPeriod period,
  });
}
