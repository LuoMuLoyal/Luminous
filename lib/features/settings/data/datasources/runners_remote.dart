import 'package:dio/dio.dart';
import 'package:lucent_api/lucent_api.dart';
import 'package:luminous/core/network/contract/failure.dart';

/// Thin remote transport for lucent-runner devices.
class RunnersRemoteDataSource {
  RunnersRemoteDataSource({required this.api, required this.dio});

  final RunnersApi api;
  final Dio dio;

  Future<RunnerDeviceListResponse> listDevices() async {
    final response = await api.listRunners();
    return _require(response.data, 'listRunners');
  }

  Future<RunnerPairingCodeResponse> createPairingCode() async {
    final response = await api.createRunnerPairingCode();
    return _require(response.data, 'createRunnerPairingCode');
  }

  Future<RunnerDeviceResponse> update({
    required String runnerId,
    required PatchRunnerRequest request,
  }) async {
    final response = await api.patchRunner(
      id: runnerId,
      patchRunnerRequest: request,
    );
    return _require(response.data, 'patchRunner');
  }

  Future<void> revoke(String runnerId) async {
    await api.revokeRunner(id: runnerId);
  }

  Future<InvokeRunnerResponse> invoke({
    required String runnerId,
    required InvokeRunnerRequest request,
  }) async {
    final response = await api.invokeRunner(
      id: runnerId,
      invokeRunnerRequest: request,
    );
    return _require(response.data, 'invokeRunner');
  }

  /// Interim until OpenAPI regenerates `decideRunnerApproval`.
  Future<void> decideApproval({
    required String approvalId,
    required String decision,
  }) async {
    final response = await dio.post<Map<String, dynamic>>(
      '/api/v1/runners/approvals/$approvalId/decide',
      data: <String, dynamic>{'decision': decision},
    );
    _require(response.data, 'decideRunnerApproval');
  }

  T _require<T>(T? data, String operation) {
    if (data == null) {
      throw LucentFailure.network(
        message: 'Empty response body ($operation)',
        networkErrorCode: NetworkErrorCode.emptyResponse,
      );
    }
    return data;
  }
}
