import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucent_api/lucent_api.dart' as lucent;
import 'package:luminous/features/channels/data/datasources/channels_remote.dart';
import 'package:luminous/features/channels/data/repositories/channels.dart';

import '../helpers/task_either.dart';

class _FakeChannelsRemote extends ChannelsRemoteDataSource {
  _FakeChannelsRemote() : super(api: lucent.ChannelsApi(Dio()));

  lucent.ChannelDirectoryResponse? directoryResponse;
  lucent.ChannelBindingListResponse? bindingsResponse;
  lucent.ChannelBotListResponse? botsResponse;
  lucent.ChannelPairingResponse? pairingResponse;
  lucent.ChannelBotResponse? saveBotResponse;
  String? lastDeletedId;
  String? lastSavedChannel;
  lucent.SaveChannelBotRequest? lastSaveRequest;

  @override
  Future<lucent.ChannelDirectoryResponse> listDirectory() async {
    return directoryResponse ??
        lucent.ChannelDirectoryResponse(items: const []);
  }

  @override
  Future<lucent.ChannelBindingListResponse> listBindings() async {
    return bindingsResponse ??
        lucent.ChannelBindingListResponse(items: const []);
  }

  @override
  Future<lucent.ChannelBotListResponse> listBots() async {
    return botsResponse ?? lucent.ChannelBotListResponse(items: const []);
  }

  @override
  Future<lucent.ChannelPairingResponse> createPairingCode({
    String? channel,
  }) async {
    return pairingResponse ??
        lucent.ChannelPairingResponse(
          code: 'abcd1234',
          expiresAt: '2099-01-01T00:00:00.000Z',
          channel: channel ?? 'feishu',
        );
  }

  @override
  Future<void> deleteBinding(String bindingId) async {
    lastDeletedId = bindingId;
  }

  @override
  Future<lucent.ChannelBotResponse> saveBot({
    required String channel,
    required lucent.SaveChannelBotRequest request,
  }) async {
    lastSavedChannel = channel;
    lastSaveRequest = request;
    return saveBotResponse ??
        lucent.ChannelBotResponse(
          id: 'bot-1',
          channel: channel,
          enabled: request.enabled,
          hasSecrets: request.secrets != null && request.secrets!.isNotEmpty,
          config: request.config,
          updatedAt: '2099-01-01T00:00:00.000Z',
        );
  }

  @override
  Future<void> deleteBot(String channel) async {
    lastDeletedId = channel;
  }

  String? lastSendChannel;
  String? lastSendBindingId;
  String? lastSendText;

  @override
  Future<void> sendMessage({
    required String channel,
    required String bindingId,
    required String text,
  }) async {
    lastSendChannel = channel;
    lastSendBindingId = bindingId;
    lastSendText = text;
  }
}

void main() {
  late _FakeChannelsRemote remote;
  late LucentChannelsRepository repo;

  setUp(() {
    remote = _FakeChannelsRemote();
    repo = LucentChannelsRepository(dataSource: remote);
  });

  test('listDirectory maps localized names', () async {
    remote.directoryResponse = lucent.ChannelDirectoryResponse(
      items: [
        lucent.ChannelDirectoryResponseItems(
          id: 'feishu',
          name: lucent.ChannelDirectoryResponseItemsName(
            en: 'Feishu / Lark',
            zh: '飞书',
          ),
          pluginId: 'feishu',
          version: '0.1.5',
        ),
      ],
    );

    final items = await expectTaskRight(repo.listDirectory());
    expect(items, hasLength(1));
    expect(items.single.id, 'feishu');
    expect(items.single.localizedName('zh-CN'), '飞书');
    expect(items.single.localizedName('en'), 'Feishu / Lark');
  });

  test('createPairingCode and deleteBinding', () async {
    final code = await expectTaskRight(
      repo.createPairingCode(channel: 'telegram'),
    );
    expect(code.code, 'abcd1234');
    expect(code.channel, 'telegram');

    await expectTaskRight(repo.deleteBinding('b1'));
    expect(remote.lastDeletedId, 'b1');
  });

  test('listBots and saveBot map enabled and secrets', () async {
    remote.botsResponse = lucent.ChannelBotListResponse(
      items: [
        lucent.ChannelBotListResponseItems(
          id: 'bot-1',
          channel: 'feishu',
          enabled: true,
          hasSecrets: true,
          config: const {'domain': 'open.feishu.cn'},
          updatedAt: '2099-01-01T00:00:00.000Z',
        ),
      ],
    );

    final bots = await expectTaskRight(repo.listBots());
    expect(bots, hasLength(1));
    expect(bots.single.channel, 'feishu');
    expect(bots.single.enabled, isTrue);
    expect(bots.single.hasSecrets, isTrue);
    expect(bots.single.config?['domain'], 'open.feishu.cn');

    final saved = await expectTaskRight(
      repo.saveBot(
        channel: 'feishu',
        enabled: true,
        secrets: const {'appId': 'id', 'appSecret': 'secret'},
        config: const {'domain': 'open.feishu.cn'},
      ),
    );
    expect(remote.lastSavedChannel, 'feishu');
    expect(remote.lastSaveRequest?.enabled, isTrue);
    expect(remote.lastSaveRequest?.secrets?['appId'], 'id');
    expect(saved.hasSecrets, isTrue);
    expect(saved.config?['domain'], 'open.feishu.cn');
  });

  test('sendMessage forwards channel binding and text', () async {
    await expectTaskRight(
      repo.sendMessage(
        channel: 'telegram',
        bindingId: 'bind-1',
        text: 'hello from settings',
      ),
    );
    expect(remote.lastSendChannel, 'telegram');
    expect(remote.lastSendBindingId, 'bind-1');
    expect(remote.lastSendText, 'hello from settings');
  });
}
