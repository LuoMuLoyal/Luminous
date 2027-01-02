import 'dart:convert';

import 'package:fpdart/fpdart.dart';
import 'package:lucent_api/lucent_api.dart' as lucent;
import 'package:luminous/core/network/client/client_providers.dart';
import 'package:luminous/core/network/contract/error_mapper.dart';
import 'package:luminous/features/runners/data/datasources/runners_remote.dart';
import 'package:luminous/features/runners/domain/entities/runner.dart';
import 'package:luminous/features/runners/domain/repositories/runners.dart';
import 'package:luminous/shared/domain/failure.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'runners.g.dart';

RunnersRepository createHostRunnersRepository(Ref ref, {bool watch = true}) {
  final client = watch
      ? ref.watch(lucentClientProvider)
      : ref.read(lucentClientProvider);
  return LucentRunnersRepository(
    dataSource: RunnersRemoteDataSource(api: client.runners),
  );
}

@riverpod
RunnersRepository runnersRepository(Ref ref) =>
    createHostRunnersRepository(ref);

/// Lucent-backed [RunnersRepository].
class LucentRunnersRepository implements RunnersRepository {
  LucentRunnersRepository({required this.dataSource});

  final RunnersRemoteDataSource dataSource;

  @override
  TaskEither<LucentFailure, List<RunnerDevice>> listDevices() {
    return TaskEither.tryCatch(() async {
      final dto = await dataSource.listDevices();
      return dto.items.map(_mapListItem).toList(growable: false);
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, RunnerDevice> getById(String runnerId) {
    return TaskEither.tryCatch(() async {
      final dto = await dataSource.listDevices();
      for (final item in dto.items) {
        if (item.id == runnerId) return _mapListItem(item);
      }
      throw LucentFailure.business(
        message: 'Runner not found',
        code: 'RESOURCE_NOT_FOUND',
      );
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, RunnerPairingCode> createPairingCode() {
    return TaskEither.tryCatch(() async {
      final dto = await dataSource.createPairingCode();
      return RunnerPairingCode(
        code: dto.code,
        expiresAt: DateTime.parse(dto.expiresAt),
      );
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, RunnerDevice> update({
    required String runnerId,
    String? displayName,
    RunnerPermissionTier? permissionTier,
    List<String>? approvedCapabilities,
    RunnerMemoryMode? memoryMode,
    RunnerWorkspacePack? workspacePack,
  }) {
    return TaskEither.tryCatch(() async {
      final dto = await dataSource.update(
        runnerId: runnerId,
        request: lucent.PatchRunnerRequest(
          displayName: displayName,
          permissionTier: permissionTier == null
              ? null
              : _patchTier(permissionTier),
          approvedCapabilities: approvedCapabilities,
          memoryMode: memoryMode == null ? null : _patchMemoryMode(memoryMode),
          workspacePack: workspacePack == null
              ? null
              : _patchWorkspacePack(workspacePack),
        ),
      );
      return _mapDevice(dto);
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, Unit> delete(String runnerId) {
    return TaskEither.tryCatch(() async {
      await dataSource.revoke(runnerId);
      return unit;
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, RunnerInvokeResult> invoke({
    required String runnerId,
    required String command,
    Map<String, Object>? params,
    int? timeoutMs,
  }) {
    return TaskEither.tryCatch(() async {
      final dto = await dataSource.invoke(
        runnerId: runnerId,
        request: lucent.InvokeRunnerRequest(
          command: command,
          params: params,
          timeoutMs: timeoutMs,
        ),
      );
      return RunnerInvokeResult(
        id: dto.id,
        ok: dto.ok,
        result: dto.result,
        errorCode: dto.error?.code,
        errorMessage: dto.error?.message,
      );
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, RunnerDirListing> listDirectory({
    required String runnerId,
    String path = '.',
    String? pageToken,
    int? maxEntries,
  }) {
    return TaskEither.tryCatch(() async {
      final dto = await dataSource.invoke(
        runnerId: runnerId,
        request: lucent.InvokeRunnerRequest(
          command: RunnerCapabilityIds.dirList,
          params: <String, Object>{
            'path': path,
            if (pageToken != null && pageToken.isNotEmpty)
              'pageToken': pageToken,
            'maxEntries': ?maxEntries,
          },
        ),
      );
      if (!dto.ok) {
        throw LucentFailure.unknown(
          message: dto.error?.message ?? dto.error?.code ?? 'dir.list failed',
        );
      }
      return _mapDirListing(dto.result);
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, RunnerFetchedFile> fetchFile({
    required String runnerId,
    required String path,
    int? maxBytes,
  }) {
    return TaskEither.tryCatch(() async {
      final dto = await dataSource.invoke(
        runnerId: runnerId,
        request: lucent.InvokeRunnerRequest(
          command: RunnerCapabilityIds.fileFetch,
          params: <String, Object>{'path': path, 'maxBytes': ?maxBytes},
        ),
      );
      if (!dto.ok) {
        throw LucentFailure.unknown(
          message: dto.error?.message ?? dto.error?.code ?? 'file.fetch failed',
        );
      }
      return _mapFetchedFile(dto.result, fallbackPath: path);
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, Unit> decideApproval({
    required String approvalId,
    required String decision,
  }) {
    return TaskEither.tryCatch(() async {
      await dataSource.decideApproval(
        approvalId: approvalId,
        decision: decision,
      );
      return unit;
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  static RunnerDevice _mapListItem(lucent.RunnerDeviceListResponseItems dto) {
    return RunnerDevice(
      id: dto.id,
      displayName: dto.displayName,
      platform: dto.platform,
      protocolVersion: dto.protocolVersion,
      capabilities: List<String>.unmodifiable(dto.capabilities),
      approvedCapabilities: List<String>.unmodifiable(dto.approvedCapabilities),
      permissionTier: _tierFromList(dto.permissionTier),
      memoryMode: _memoryFromList(dto.memoryMode),
      workspacePack: _packFromList(dto.workspacePack),
      lastSeenAt: _parseOptionalDate(dto.lastSeenAt),
      createdAt: DateTime.parse(dto.createdAt),
      online: dto.online,
    );
  }

  static RunnerDevice _mapDevice(lucent.RunnerDeviceResponse dto) {
    return RunnerDevice(
      id: dto.id,
      displayName: dto.displayName,
      platform: dto.platform,
      protocolVersion: dto.protocolVersion,
      capabilities: List<String>.unmodifiable(dto.capabilities),
      approvedCapabilities: List<String>.unmodifiable(dto.approvedCapabilities),
      permissionTier: _tierFromDevice(dto.permissionTier),
      memoryMode: _memoryFromDevice(dto.memoryMode),
      workspacePack: _packFromDevice(dto.workspacePack),
      lastSeenAt: _parseOptionalDate(dto.lastSeenAt),
      createdAt: DateTime.parse(dto.createdAt),
      online: dto.online,
    );
  }

  static RunnerFetchedFile _mapFetchedFile(
    Object? raw, {
    required String fallbackPath,
  }) {
    if (raw is! Map) {
      throw const FormatException('file.fetch result must be an object');
    }
    final map = Map<String, dynamic>.from(raw);
    if (map['ok'] == false) {
      throw LucentFailure.unknown(
        message:
            map['message'] as String? ??
            map['code'] as String? ??
            'fetch failed',
      );
    }
    final encoding = map['encoding'] as String? ?? 'base64';
    final content = map['content'] as String? ?? '';
    final bytes = encoding == 'utf8'
        ? utf8.encode(content)
        : base64Decode(content);
    return RunnerFetchedFile(
      path: map['path'] as String? ?? fallbackPath,
      bytes: List<int>.unmodifiable(bytes),
      encoding: encoding,
      isText: map['isText'] == true,
    );
  }

  static RunnerDirListing _mapDirListing(Object? raw) {
    if (raw is! Map) {
      throw const FormatException('dir.list result must be an object');
    }
    final map = Map<String, dynamic>.from(raw);
    final entriesRaw = map['entries'];
    final entries = <RunnerDirEntry>[];
    if (entriesRaw is List) {
      for (final row in entriesRaw) {
        if (row is! Map) continue;
        final entry = Map<String, dynamic>.from(row);
        entries.add(
          RunnerDirEntry(
            name: entry['name'] as String? ?? '',
            path: entry['path'] as String? ?? '',
            size: (entry['size'] as num?)?.toInt() ?? 0,
            isDir: entry['isDir'] == true,
            isFile: entry['isFile'] == true,
            mtime: (entry['mtime'] as num?)?.toInt() ?? 0,
          ),
        );
      }
    }
    return RunnerDirListing(
      path: map['path'] as String? ?? '',
      entries: List<RunnerDirEntry>.unmodifiable(entries),
      truncated: map['truncated'] == true,
      nextPageToken: map['nextPageToken'] as String?,
    );
  }

  static DateTime? _parseOptionalDate(String? value) {
    if (value == null || value.isEmpty) return null;
    return DateTime.tryParse(value);
  }

  static RunnerPermissionTier _tierFromList(
    lucent.RunnerDeviceListResponseItemsPermissionTierEnum value,
  ) {
    return switch (value) {
      lucent.RunnerDeviceListResponseItemsPermissionTierEnum.full =>
        RunnerPermissionTier.full,
      lucent.RunnerDeviceListResponseItemsPermissionTierEnum.ask =>
        RunnerPermissionTier.ask,
      lucent.RunnerDeviceListResponseItemsPermissionTierEnum.restricted =>
        RunnerPermissionTier.restricted,
      lucent
          .RunnerDeviceListResponseItemsPermissionTierEnum
          .unknownDefaultOpenApi =>
        RunnerPermissionTier.unknown,
    };
  }

  static RunnerPermissionTier _tierFromDevice(
    lucent.RunnerDeviceResponsePermissionTierEnum value,
  ) {
    return switch (value) {
      lucent.RunnerDeviceResponsePermissionTierEnum.full =>
        RunnerPermissionTier.full,
      lucent.RunnerDeviceResponsePermissionTierEnum.ask =>
        RunnerPermissionTier.ask,
      lucent.RunnerDeviceResponsePermissionTierEnum.restricted =>
        RunnerPermissionTier.restricted,
      lucent.RunnerDeviceResponsePermissionTierEnum.unknownDefaultOpenApi =>
        RunnerPermissionTier.unknown,
    };
  }

  static lucent.PatchRunnerRequestPermissionTierEnum _patchTier(
    RunnerPermissionTier tier,
  ) {
    return switch (tier) {
      RunnerPermissionTier.full =>
        lucent.PatchRunnerRequestPermissionTierEnum.full,
      RunnerPermissionTier.ask =>
        lucent.PatchRunnerRequestPermissionTierEnum.ask,
      RunnerPermissionTier.restricted =>
        lucent.PatchRunnerRequestPermissionTierEnum.restricted,
      RunnerPermissionTier.unknown =>
        lucent.PatchRunnerRequestPermissionTierEnum.ask,
    };
  }

  static RunnerMemoryMode _memoryFromList(
    lucent.RunnerDeviceListResponseItemsMemoryModeEnum value,
  ) {
    return switch (value) {
      lucent.RunnerDeviceListResponseItemsMemoryModeEnum.none =>
        RunnerMemoryMode.none,
      lucent.RunnerDeviceListResponseItemsMemoryModeEnum.local =>
        RunnerMemoryMode.local,
      lucent.RunnerDeviceListResponseItemsMemoryModeEnum.mem0 =>
        RunnerMemoryMode.mem0,
      lucent.RunnerDeviceListResponseItemsMemoryModeEnum.both =>
        RunnerMemoryMode.both,
      lucent
          .RunnerDeviceListResponseItemsMemoryModeEnum
          .unknownDefaultOpenApi =>
        RunnerMemoryMode.unknown,
    };
  }

  static RunnerMemoryMode _memoryFromDevice(
    lucent.RunnerDeviceResponseMemoryModeEnum value,
  ) {
    return switch (value) {
      lucent.RunnerDeviceResponseMemoryModeEnum.none => RunnerMemoryMode.none,
      lucent.RunnerDeviceResponseMemoryModeEnum.local => RunnerMemoryMode.local,
      lucent.RunnerDeviceResponseMemoryModeEnum.mem0 => RunnerMemoryMode.mem0,
      lucent.RunnerDeviceResponseMemoryModeEnum.both => RunnerMemoryMode.both,
      lucent.RunnerDeviceResponseMemoryModeEnum.unknownDefaultOpenApi =>
        RunnerMemoryMode.unknown,
    };
  }

  static RunnerWorkspacePack _packFromList(
    lucent.RunnerDeviceListResponseItemsWorkspacePackEnum value,
  ) {
    return switch (value) {
      lucent.RunnerDeviceListResponseItemsWorkspacePackEnum.openclaw =>
        RunnerWorkspacePack.openclaw,
      lucent.RunnerDeviceListResponseItemsWorkspacePackEnum.minimal =>
        RunnerWorkspacePack.minimal,
      lucent.RunnerDeviceListResponseItemsWorkspacePackEnum.none =>
        RunnerWorkspacePack.none,
      lucent
          .RunnerDeviceListResponseItemsWorkspacePackEnum
          .unknownDefaultOpenApi =>
        RunnerWorkspacePack.unknown,
    };
  }

  static RunnerWorkspacePack _packFromDevice(
    lucent.RunnerDeviceResponseWorkspacePackEnum value,
  ) {
    return switch (value) {
      lucent.RunnerDeviceResponseWorkspacePackEnum.openclaw =>
        RunnerWorkspacePack.openclaw,
      lucent.RunnerDeviceResponseWorkspacePackEnum.minimal =>
        RunnerWorkspacePack.minimal,
      lucent.RunnerDeviceResponseWorkspacePackEnum.none =>
        RunnerWorkspacePack.none,
      lucent.RunnerDeviceResponseWorkspacePackEnum.unknownDefaultOpenApi =>
        RunnerWorkspacePack.unknown,
    };
  }

  static lucent.PatchRunnerRequestMemoryModeEnum _patchMemoryMode(
    RunnerMemoryMode mode,
  ) {
    return switch (mode) {
      RunnerMemoryMode.none => lucent.PatchRunnerRequestMemoryModeEnum.none,
      RunnerMemoryMode.local => lucent.PatchRunnerRequestMemoryModeEnum.local,
      RunnerMemoryMode.mem0 => lucent.PatchRunnerRequestMemoryModeEnum.mem0,
      RunnerMemoryMode.both => lucent.PatchRunnerRequestMemoryModeEnum.both,
      RunnerMemoryMode.unknown => lucent.PatchRunnerRequestMemoryModeEnum.both,
    };
  }

  static lucent.PatchRunnerRequestWorkspacePackEnum _patchWorkspacePack(
    RunnerWorkspacePack pack,
  ) {
    return switch (pack) {
      RunnerWorkspacePack.openclaw =>
        lucent.PatchRunnerRequestWorkspacePackEnum.openclaw,
      RunnerWorkspacePack.minimal =>
        lucent.PatchRunnerRequestWorkspacePackEnum.minimal,
      RunnerWorkspacePack.none =>
        lucent.PatchRunnerRequestWorkspacePackEnum.none,
      RunnerWorkspacePack.unknown =>
        lucent.PatchRunnerRequestWorkspacePackEnum.openclaw,
    };
  }
}
