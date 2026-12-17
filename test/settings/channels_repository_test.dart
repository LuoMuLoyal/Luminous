import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucent_api/lucent_api.dart' as lucent;
import 'package:luminous/features/settings/data/datasources/channels_remote.dart';
import 'package:luminous/features/settings/data/repositories/channels.dart';

import '../helpers/task_either.dart';

class _FakeChannelsRemote extends ChannelsRemoteDataSource {
  _FakeChannelsRemote() : super(api: lucent.ChannelsApi(Dio()));

  lucent.ChannelDirectoryResponse? directoryResponse;
  lucent.ChannelBindingListResponse? bindingsResponse;
  lucent.ChannelPairingResponse? pairingResponse;
  String? lastDeletedId;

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
}
