import 'package:lucent_api/lucent_api.dart' as lucent;
import 'package:luminous/core/network/contract/failure.dart';
import 'package:luminous/core/network/wire_time.dart';
import 'package:luminous/shared/domain/failure.dart';

/// Remote data source for `/api/v1/cycle`.
///
/// Transport only: generated-client calls plus the empty-response guard.
class CycleRemoteDataSource {
  CycleRemoteDataSource({required this.api});

  final lucent.CycleApi api;

  Future<lucent.CycleListResponse> listCycle({
    required DateTime from,
    required DateTime to,
    int? limit,
  }) async {
    final response = await api.listCycle(
      from: formatWireDateKey(from),
      to: formatWireDateKey(to),
      limit: limit,
    );
    return _requireData(response.data, operation: 'listCycle');
  }

  Future<lucent.CycleResponse> createCycle(
    lucent.CreateCycleRequest request,
  ) async {
    final response = await api.createCycle(createCycleRequest: request);
    return _requireData(response.data, operation: 'createCycle');
  }

  Future<lucent.CycleResponse> getCycle(String id) async {
    final response = await api.getCycle(id: id);
    return _requireData(response.data, operation: 'getCycle');
  }

  Future<lucent.CycleResponse> updateCycle(
    String id,
    lucent.UpdateCycleRequest request,
  ) async {
    final response = await api.updateCycle(id: id, updateCycleRequest: request);
    return _requireData(response.data, operation: 'updateCycle');
  }

  Future<void> deleteCycle(String id) async {
    await api.deleteCycle(id: id);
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
