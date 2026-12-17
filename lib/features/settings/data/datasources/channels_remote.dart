import 'package:lucent_api/lucent_api.dart';
import 'package:luminous/core/network/contract/failure.dart';

/// Thin remote transport for IM channel directory / bindings / bots / pairing.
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

  Future<ChannelBotListResponse> listBots() async {
    final response = await api.listChannelBots();
    return _require(response.data, 'listChannelBots');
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

  Future<ChannelBotResponse> saveBot({
    required String channel,
    required SaveChannelBotRequest request,
  }) async {
    final response = await api.saveChannelBot(
      channel: channel,
      saveChannelBotRequest: request,
    );
    return _require(response.data, 'saveChannelBot');
  }

  Future<void> deleteBot(String channel) async {
    await api.deleteChannelBot(channel: channel);
  }

  Future<void> sendMessage({
    required String channel,
    required String bindingId,
    required String text,
  }) async {
    final response = await api.sendChannelMessage(
      sendChannelMessageRequest: SendChannelMessageRequest(
        channel: channel,
        bindingId: bindingId,
        text: text,
      ),
    );
    _require(response.data, 'sendChannelMessage');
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
