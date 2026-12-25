import 'dart:async';
import 'package:luminous/features/record/domain/entities/record.dart';
import 'package:luminous/features/record/domain/services/quick_entry.dart';
import 'package:luminous/features/record/domain/undo/quick_entry_undo.dart';

/// Outcome of [DeleteRecordUseCase.call].
sealed class DeleteRecordOutcome {
  const DeleteRecordOutcome();
}

/// The record was deleted.
final class DeleteRecordSucceeded extends DeleteRecordOutcome {
  const DeleteRecordSucceeded();
}

/// The delete failed; the caller surfaces a "delete failed" toast.
final class DeleteRecordFailed extends DeleteRecordOutcome {
  const DeleteRecordFailed(this.error);

  final Object error;
}

/// Deletes one daily record and broadcasts the change.
///
/// Confirmation dialogs, toasts and popping the page are presentation concerns;
/// this use case only removes the record.
class DeleteRecordUseCase {
  const DeleteRecordUseCase({
    required this.repository,
    required this.emitDataChange,
  });

  final DailyRecordWriter repository;
  final EmitDataChangeTopic emitDataChange;

  Future<DeleteRecordOutcome> call(String recordId) async {
    try {
      await repository.delete(recordId);
    } catch (error) {
      return DeleteRecordFailed(error);
    }
    emitDataChange(QuickEntryDataChange.dailyRecords);
    return const DeleteRecordSucceeded();
  }
}

/// Outcome of [RetryMealAnalysisUseCase.call].
sealed class RetryMealAnalysisOutcome {
  const RetryMealAnalysisOutcome();
}

/// The retry request was accepted (the server re-queued the analysis).
final class RetryMealAnalysisQueued extends RetryMealAnalysisOutcome {
  const RetryMealAnalysisQueued();
}

/// The record has no single image to re-analyze, so the server would not
/// re-queue anything — reported instead of pretending it worked.
final class RetryMealAnalysisNoImage extends RetryMealAnalysisOutcome {
  const RetryMealAnalysisNoImage();
}

/// The update failed; the caller surfaces a retry-failed toast.
final class RetryMealAnalysisFailed extends RetryMealAnalysisOutcome {
  const RetryMealAnalysisFailed(this.error);

  final Object error;
}

/// Re-runs AI analysis for a failed / stale meal record.
///
/// Calls `POST /api/v1/user/meal/:recordId/analyze`. Without exactly one image
/// the server cannot analyze, so the use case reports that instead of faking
/// success.
class RetryMealAnalysisUseCase {
  const RetryMealAnalysisUseCase({
    required this.analyze,
    required this.emitDataChange,
  });

  final Future<void> Function(String recordId) analyze;
  final EmitDataChangeTopic emitDataChange;

  Future<RetryMealAnalysisOutcome> call(DailyRecordItem record) async {
    final imageCount = record.attachments
        .where((item) => item.kind == DailyRecordAttachmentKind.image)
        .length;

    if (imageCount != 1) {
      return const RetryMealAnalysisNoImage();
    }

    try {
      await analyze(record.id);
    } catch (error) {
      return RetryMealAnalysisFailed(error);
    }
    emitDataChange(QuickEntryDataChange.dailyRecords);
    return const RetryMealAnalysisQueued();
  }
}
