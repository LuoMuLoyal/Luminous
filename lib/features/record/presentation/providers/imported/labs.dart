import 'package:luminous/features/record/domain/entities/extensions/lab_report.dart';
import 'package:luminous/features/record/presentation/providers/data_access.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'labs.g.dart';

/// Recent lab reports for the timeline component.
@riverpod
Future<List<LabReportSummary>> importedLabReports(Ref ref) async {
  final result = await ref
      .watch(labsRepositoryProvider)
      .listLabs(limit: 20)
      .run();
  return result.fold((failure) => throw failure, (data) => data.items);
}

/// Full lab report for result rows / detail sheet.
@riverpod
Future<LabReport> importedLabReport(Ref ref, String id) async {
  final result = await ref.watch(labsRepositoryProvider).getLab(id).run();
  return result.fold((failure) => throw failure, (data) => data);
}

/// Cross-report numeric trends for imported lab components.
@riverpod
Future<LabTrendData> importedLabTrends(Ref ref) async {
  final result = await ref
      .watch(labsRepositoryProvider)
      .listLabTrends(limit: 20)
      .run();
  return result.fold((failure) => throw failure, (data) => data);
}
