import 'package:lucent_api/lucent_api.dart';
import 'package:luminous/core/network/contract/failure.dart';

/// Thin remote transport for assistant skills.
class SkillsRemoteDataSource {
  SkillsRemoteDataSource({required this.api});

  final SkillsApi api;

  Future<SkillListResponse> listInstalled({int? limit}) async {
    final response = await api.listSkills(limit: limit);
    return _require(response.data, 'listSkills');
  }

  Future<SkillResponse> create({required CreateSkillRequest request}) async {
    final response = await api.createSkill(createSkillRequest: request);
    return _require(response.data, 'createSkill');
  }

  Future<SkillResponse> update({
    required String id,
    required UpdateSkillRequest request,
  }) async {
    final response = await api.updateSkill(id: id, updateSkillRequest: request);
    return _require(response.data, 'updateSkill');
  }

  Future<void> delete(String id) async {
    await api.deleteSkill(id: id);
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
