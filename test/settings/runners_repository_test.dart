import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucent_api/lucent_api.dart' as lucent;
import 'package:luminous/features/settings/data/datasources/runners_remote.dart';
import 'package:luminous/features/settings/data/repositories/runners.dart';
import 'package:luminous/features/settings/domain/entities/runner.dart';

import '../helpers/task_either.dart';

class _FakeRunnersRemote extends RunnersRemoteDataSource {
  _FakeRunnersRemote() : super(api: lucent.RunnersApi(Dio()), dio: Dio());

  lucent.RunnerDeviceListResponse? listResponse;
  lucent.RunnerPairingCodeResponse? pairingResponse;
  lucent.RunnerDeviceResponse? patchResponse;
  lucent.InvokeRunnerResponse? invokeResponse;
  lucent.PatchRunnerRequest? lastPatch;
  String? lastRevokedId;

  @override
  Future<lucent.RunnerDeviceListResponse> listDevices() async {
    return listResponse ?? lucent.RunnerDeviceListResponse(items: const []);
  }

  @override
  Future<lucent.RunnerPairingCodeResponse> createPairingCode() async {
    return pairingResponse ??
        lucent.RunnerPairingCodeResponse(
          code: 'ABCD-1234',
          expiresAt: '2099-01-01T00:00:00.000Z',
        );
  }

  @override
  Future<lucent.RunnerDeviceResponse> update({
    required String runnerId,
    required lucent.PatchRunnerRequest request,
  }) async {
    lastPatch = request;
    return patchResponse!;
  }

  @override
  Future<void> revoke(String runnerId) async {
    lastRevokedId = runnerId;
  }

  @override
  Future<lucent.InvokeRunnerResponse> invoke({
    required String runnerId,
    required lucent.InvokeRunnerRequest request,
  }) async {
    return invokeResponse!;
  }
}

lucent.RunnerDeviceListResponseItems _listItem({
  required String id,
  bool online = true,
}) {
  return lucent.RunnerDeviceListResponseItems(
    id: id,
    displayName: 'Desk',
    platform: 'windows',
    protocolVersion: 1,
    capabilities: const ['dir.list'],
    approvedCapabilities: const ['dir.list'],
    permissionTier: lucent.RunnerDeviceListResponseItemsPermissionTierEnum.ask,
    memoryMode: lucent.RunnerDeviceListResponseItemsMemoryModeEnum.both,
    workspacePack:
        lucent.RunnerDeviceListResponseItemsWorkspacePackEnum.openclaw,
    lastSeenAt: '2099-01-01T00:00:00.000Z',
    createdAt: '2099-01-01T00:00:00.000Z',
    online: online,
  );
}

lucent.RunnerDeviceResponse _device({required String id}) {
  return lucent.RunnerDeviceResponse(
    id: id,
    displayName: 'Desk',
    platform: 'windows',
    protocolVersion: 1,
    capabilities: const ['dir.list'],
    approvedCapabilities: const ['dir.list', 'file.fetch'],
    permissionTier: lucent.RunnerDeviceResponsePermissionTierEnum.ask,
    memoryMode: lucent.RunnerDeviceResponseMemoryModeEnum.both,
    workspacePack: lucent.RunnerDeviceResponseWorkspacePackEnum.openclaw,
    lastSeenAt: '2099-01-01T00:00:00.000Z',
    createdAt: '2099-01-01T00:00:00.000Z',
    online: true,
  );
}

void main() {
  late _FakeRunnersRemote remote;
  late LucentRunnersRepository repo;

  setUp(() {
    remote = _FakeRunnersRemote();
    repo = LucentRunnersRepository(dataSource: remote);
  });

  test('listDevices maps online status and tier', () async {
    remote.listResponse = lucent.RunnerDeviceListResponse(
      items: [_listItem(id: 'r1', online: false)],
    );
    final items = await expectTaskRight(repo.listDevices());
    expect(items, hasLength(1));
    expect(items.single.id, 'r1');
    expect(items.single.online, isFalse);
    expect(items.single.permissionTier, RunnerPermissionTier.ask);
  });

  test('getById finds device from list', () async {
    remote.listResponse = lucent.RunnerDeviceListResponse(
      items: [
        _listItem(id: 'r1'),
        _listItem(id: 'r2'),
      ],
    );
    final device = await expectTaskRight(repo.getById('r2'));
    expect(device.id, 'r2');
  });

  test('createPairingCode maps expiry', () async {
    final code = await expectTaskRight(repo.createPairingCode());
    expect(code.code, 'ABCD-1234');
    expect(code.expiresAt.isUtc, isTrue);
  });

  test('update patches tier', () async {
    remote.patchResponse = _device(id: 'r1');
    await expectTaskRight(
      repo.update(runnerId: 'r1', permissionTier: RunnerPermissionTier.full),
    );
    expect(
      remote.lastPatch?.permissionTier,
      lucent.PatchRunnerRequestPermissionTierEnum.full,
    );
  });

  test('delete revokes device', () async {
    await expectTaskRight(repo.delete('r1'));
    expect(remote.lastRevokedId, 'r1');
  });

  test('listDirectory parses dir.list result', () async {
    remote.invokeResponse = lucent.InvokeRunnerResponse(
      id: 'inv-1',
      ok: true,
      result: <String, Object?>{
        'ok': true,
        'path': r'C:\Users\u\Luminous',
        'entries': [
          <String, Object?>{
            'name': 'AGENTS.md',
            'path': r'C:\Users\u\Luminous\AGENTS.md',
            'size': 12,
            'isDir': false,
            'isFile': true,
            'mtime': 0,
          },
        ],
        'truncated': false,
      },
    );
    final listing = await expectTaskRight(
      repo.listDirectory(runnerId: 'r1', path: '.'),
    );
    expect(listing.entries, hasLength(1));
    expect(listing.entries.single.name, 'AGENTS.md');
    expect(listing.entries.single.isFile, isTrue);
  });

  test('fetchFile decodes base64 content', () async {
    remote.invokeResponse = lucent.InvokeRunnerResponse(
      id: 'inv-2',
      ok: true,
      result: <String, Object?>{
        'ok': true,
        'path': r'C:\Users\u\Luminous\note.txt',
        'encoding': 'base64',
        'content': 'aGVsbG8=',
        'isText': true,
      },
    );
    final file = await expectTaskRight(
      repo.fetchFile(runnerId: 'r1', path: 'note.txt'),
    );
    expect(file.bytes, 'hello'.codeUnits);
    expect(file.isText, isTrue);
  });
}
