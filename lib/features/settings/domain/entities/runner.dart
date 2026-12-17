import 'package:flutter/foundation.dart';

/// Permission tier chosen by the user for a paired lucent-runner.
enum RunnerPermissionTier { full, ask, restricted, unknown }

/// Memory assembly preference for a paired lucent-runner.
enum RunnerMemoryMode { none, local, mem0, both, unknown }

/// Workspace bootstrap pack preference.
enum RunnerWorkspacePack { openclaw, minimal, none, unknown }

/// First-release capability IDs (OpenClaw-aligned).
abstract final class RunnerCapabilityIds {
  static const systemRun = 'system.run';
  static const systemWhich = 'system.which';
  static const fileFetch = 'file.fetch';
  static const fileWrite = 'file.write';
  static const fileStat = 'file.stat';
  static const dirList = 'dir.list';
  static const mcpToolsCall = 'mcp.tools.call';

  static const all = <String>[
    systemRun,
    systemWhich,
    fileFetch,
    fileWrite,
    fileStat,
    dirList,
    mcpToolsCall,
  ];
}

@immutable
class RunnerDevice {
  const RunnerDevice({
    required this.id,
    required this.displayName,
    required this.platform,
    required this.protocolVersion,
    required this.capabilities,
    required this.approvedCapabilities,
    required this.permissionTier,
    required this.memoryMode,
    required this.workspacePack,
    required this.lastSeenAt,
    required this.createdAt,
    required this.online,
  });

  final String id;
  final String displayName;
  final String platform;
  final int protocolVersion;
  final List<String> capabilities;
  final List<String> approvedCapabilities;
  final RunnerPermissionTier permissionTier;
  final RunnerMemoryMode memoryMode;
  final RunnerWorkspacePack workspacePack;
  final DateTime? lastSeenAt;
  final DateTime createdAt;
  final bool online;
}

@immutable
class RunnerPairingCode {
  const RunnerPairingCode({required this.code, required this.expiresAt});

  final String code;
  final DateTime expiresAt;
}

@immutable
class RunnerInvokeResult {
  const RunnerInvokeResult({
    required this.id,
    required this.ok,
    this.result,
    this.errorCode,
    this.errorMessage,
  });

  final String id;
  final bool ok;
  final Object? result;
  final String? errorCode;
  final String? errorMessage;
}

@immutable
class RunnerDirEntry {
  const RunnerDirEntry({
    required this.name,
    required this.path,
    required this.size,
    required this.isDir,
    required this.isFile,
    required this.mtime,
  });

  final String name;
  final String path;
  final int size;
  final bool isDir;
  final bool isFile;
  final int mtime;
}

@immutable
class RunnerDirListing {
  const RunnerDirListing({
    required this.path,
    required this.entries,
    required this.truncated,
    this.nextPageToken,
  });

  final String path;
  final List<RunnerDirEntry> entries;
  final bool truncated;
  final String? nextPageToken;
}

@immutable
class RunnerFetchedFile {
  const RunnerFetchedFile({
    required this.path,
    required this.bytes,
    required this.encoding,
    required this.isText,
  });

  final String path;
  final List<int> bytes;
  final String encoding;
  final bool isText;
}
