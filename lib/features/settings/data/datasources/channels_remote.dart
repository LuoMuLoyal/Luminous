import 'package:lucent_api/lucent_api.dart';
import 'package:luminous/core/network/contract/failure.dart';

/// Thin remote transport for IM channel directory / bindings / pairing.
class ChannelsRemoteDataSource {
  ChannelsRemoteDataSource({required this.api});

  final ChannelsApi api;

  Future<ChannelDirectoryResponse> listDirectory() async {
    final response = await api.listChannelDirectory();
    return _require(response.data, 'listChannelDirectory');
  }

  Future<ChannelBindingListResponse> listBindings() async {
    final response = await api.listChannelBindings();
    return _require(response.data, 'listChannelBindings');
  }

  Future<ChannelPairingResponse> createPairingCode({String? channel}) async {
    final response = await api.createChannelPairingCode(
      createChannelPairingCodeRequest: CreateChannelPairingCodeRequest(
        channel: channel,
      ),
    );
    return _require(response.data, 'createChannelPairingCode');
  }

  Future<void> deleteBinding(String bindingId) async {
    await api.deleteChannelBinding(bindingId: bindingId);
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
