import 'package:lucent_api/lucent_api.dart' as lucent;
import 'package:luminous/core/network/contract/failure.dart';
import 'package:luminous/shared/domain/failure.dart';

/// Remote data source for `/api/v1/plans`.
///
/// Transport only: generated-client calls plus the empty-response guard; the
/// repository boundary maps failures to `LucentFailure` Lefts.
class PlansRemoteDataSource {
  PlansRemoteDataSource({required this.api});

  final lucent.PlansApi api;

  Future<lucent.PlanListResponse> listPlans({
    bool? active,
    int? limit,
  }) async {
    final response = await api.listPlans(
      active: active?.toString(),
      limit: limit,
    );
    return _requireData(response.data, operation: 'listPlans');
  }

  Future<lucent.PlanResponse> createPlan(lucent.CreatePlanRequest request) async {
    final response = await api.createPlan(createPlanRequest: request);
    return _requireData(response.data, operation: 'createPlan');
  }

  Future<lucent.PlanResponse> getPlan(String id) async {
    final response = await api.getPlan(id: id);
    return _requireData(response.data, operation: 'getPlan');
  }

  Future<lucent.PlanResponse> updatePlan(
    String id,
    lucent.UpdatePlanRequest request,
  ) async {
    final response = await api.updatePlan(id: id, updatePlanRequest: request);
    return _requireData(response.data, operation: 'updatePlan');
  }

  Future<void> deletePlan(String id) async {
    await api.deletePlan(id: id);
  }

  T _requireData<T>(T? data, {required String operation}) {
    if (data == null) {
      throw LucentFailure.network(
        message: 'Empty response body ($operation)',
        networkErrorCode: NetworkErrorCode.emptyResponse,
      );
    }
    return data;
  }
}
