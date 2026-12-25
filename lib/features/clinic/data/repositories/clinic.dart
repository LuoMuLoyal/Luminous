import 'package:lucent_api/lucent_api.dart';
import 'package:luminous/core/network/client/client_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'clinic.g.dart';

/// Clinic HTTP 装配：预览、公开分享页、分享列表与撤销/创建。
class ClinicRepository {
  const ClinicRepository(this._api);

  final ClinicApi _api;

  Future<ClinicSummaryResponse> preview(
    List<PreviewClinicSummaryRequestSelectedFieldsEnum> selectedFields,
  ) async {
    final response = await _api.previewClinicSummary(
      previewClinicSummaryRequest: PreviewClinicSummaryRequest(
        selectedFields: selectedFields,
      ),
    );
    return response.data!;
  }

  Future<ClinicSummaryResponse> shared(String token) async {
    final response = await _api.getSharedClinicSummary(
      token: token,
      extra: const {'skipAuthorization': true},
    );
    return response.data!;
  }

  Future<List<ClinicSummaryShareListResponseItems>> listShares() async {
    final response = await _api.listClinicSummaryShares();
    return response.data?.items ?? const [];
  }

  Future<ClinicSummaryShareResponse> share(
    List<ShareClinicSummaryRequestSelectedFieldsEnum> selectedFields,
  ) async {
    final response = await _api.shareClinicSummary(
      shareClinicSummaryRequest: ShareClinicSummaryRequest(
        selectedFields: selectedFields,
      ),
    );
    return response.data!;
  }

  Future<void> revoke(String shareId) {
    return _api.revokeClinicSummaryShare(shareId: shareId);
  }
}

@riverpod
ClinicRepository clinicRepository(Ref ref) {
  return ClinicRepository(ref.watch(lucentClientProvider).clinic);
}
