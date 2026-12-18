import 'package:dio/dio.dart';
import 'package:intl/intl.dart';
import 'package:lucent_api/lucent_api.dart' as lucent;
import 'package:luminous/core/network/contract/failure.dart';
import 'package:luminous/features/review/domain/entities/dashboard.dart';
import 'package:luminous/shared/domain/failure.dart';

class ReviewDashboardRemoteDataSource {
  ReviewDashboardRemoteDataSource({required this.api, required this.dio});

  final lucent.ReportsApi api;
  final Dio dio;

  static final _dateOnlyFormat = DateFormat('yyyy-MM-dd');

  Future<lucent.ReportDashboardResponse> fetchDashboard(
    ReviewDashboardQuery query,
  ) async {
    final startDate = query.startDate;
    final endDate = query.endDate;
    final response = await api.getDashboard(
      range: query.range.apiValue,
      startDate: query.isCustom && startDate != null
          ? _dateOnlyFormat.format(startDate)
          : null,
      endDate: query.isCustom && endDate != null
          ? _dateOnlyFormat.format(endDate)
          : null,
    );
    return _requireData(response.data, operation: 'fetchDashboard');
  }

  Future<void> submitInsightFeedback({
    required ReviewInsightTargetType targetType,
    required String targetId,
    required ReviewInsightFeedback feedback,
  }) async {
    final response = await api.submitReportInsightFeedback(
      submitReportInsightFeedbackRequest:
          lucent.SubmitReportInsightFeedbackRequest(
            targetType: switch (targetType) {
              ReviewInsightTargetType.finding =>
                lucent.SubmitReportInsightFeedbackRequestTargetTypeEnum.finding,
              ReviewInsightTargetType.pattern =>
                lucent.SubmitReportInsightFeedbackRequestTargetTypeEnum.pattern,
            },
            targetId: targetId,
            feedback: switch (feedback) {
              ReviewInsightFeedback.useful =>
                lucent.SubmitReportInsightFeedbackRequestFeedbackEnum.useful,
              ReviewInsightFeedback.notApplicable =>
                lucent
                    .SubmitReportInsightFeedbackRequestFeedbackEnum
                    .notApplicable,
            },
          ),
    );
    _requireData(response.data, operation: 'submitInsightFeedback');
  }

  /// Extracts a non-null generated-client payload, throwing
  /// [LucentFailure.network] (emptyResponse) when the success body is absent
  /// (settings / notification `_requireData` precedent).
  T _requireData<T>(T? data, {String? operation}) {
    if (data == null) {
      final context = operation != null ? ' ($operation)' : '';
      throw LucentFailure.network(
        message: 'Empty response body$context',
        networkErrorCode: NetworkErrorCode.emptyResponse,
      );
    }
    return data;
  }
}
