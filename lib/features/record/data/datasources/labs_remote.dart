import 'package:lucent_api/lucent_api.dart' as lucent;
import 'package:luminous/core/network/contract/failure.dart';
import 'package:luminous/core/network/wire_time.dart';
import 'package:luminous/shared/domain/failure.dart';

/// Remote data source for `/api/v1/labs`.
///
/// Transport only: generated-client calls plus the empty-response guard.
class LabsRemoteDataSource {
  LabsRemoteDataSource({required this.api});

  final lucent.LabsApi api;

  Future<lucent.LabListResponse> listLabs({
    DateTime? from,
    DateTime? to,
    int? limit,
  }) async {
    final response = await api.listLabs(
      from: from == null ? null : formatWireDateKey(from),
      to: to == null ? null : formatWireDateKey(to),
      limit: limit,
    );
    return _requireData(response.data, operation: 'listLabs');
  }

  Future<lucent.LabReportResponse> createLab(
    lucent.CreateLabRequest request,
  ) async {
    final response = await api.createLab(createLabRequest: request);
    return _requireData(response.data, operation: 'createLab');
  }

  Future<lucent.LabReportResponse> getLab(String id) async {
    final response = await api.getLab(id: id);
    return _requireData(response.data, operation: 'getLab');
  }

  Future<lucent.LabReportResponse> updateLab(
    String id,
    lucent.UpdateLabRequest request,
  ) async {
    final response = await api.updateLab(id: id, updateLabRequest: request);
    return _requireData(response.data, operation: 'updateLab');
  }

  Future<void> deleteLab(String id) async {
    await api.deleteLab(id: id);
  }

  Future<lucent.LabTrendResponse> listLabTrends({
    DateTime? from,
    DateTime? to,
    String? name,
    int? limit,
  }) async {
    final response = await api.listLabTrends(
      from: from == null ? null : formatWireDateKey(from),
      to: to == null ? null : formatWireDateKey(to),
      name: name,
      limit: limit,
    );
    return _requireData(response.data, operation: 'listLabTrends');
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
