import 'package:lucent_api/lucent_api.dart' as lucent;
import 'package:luminous/core/network/contract/failure.dart';
import 'package:luminous/shared/domain/failure.dart';

/// Remote data source for `/api/v1/user/meal`.
///
/// Transport only: generated-client calls plus the empty-response guard.
class MealRemoteDataSource {
  MealRemoteDataSource({required this.api});

  final lucent.MealApi api;

  Future<lucent.MealAnalysisResponse> get(String recordId) async {
    final response = await api.getMealAnalysis(recordId: recordId);
    return _requireData(response.data, operation: 'get');
  }

  Future<lucent.MealAnalysisResponse> analyze(String recordId) async {
    final response = await api.analyzeMeal(recordId: recordId);
    return _requireData(response.data, operation: 'analyze');
  }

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
