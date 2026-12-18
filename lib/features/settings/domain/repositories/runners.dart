import 'package:fpdart/fpdart.dart';
import 'package:luminous/features/settings/domain/entities/runner.dart';
import 'package:luminous/shared/domain/failure.dart';

/// Paired lucent-runner devices against Lucent `RunnersApi`.
abstract class RunnersRepository {
  TaskEither<LucentFailure, List<RunnerDevice>> listDevices();

  TaskEither<LucentFailure, RunnerDevice> getById(String runnerId);

  TaskEither<LucentFailure, RunnerPairingCode> createPairingCode();

  TaskEither<LucentFailure, RunnerDevice> update({
    required String runnerId,
    String? displayName,
    RunnerPermissionTier? permissionTier,
    List<String>? approvedCapabilities,
    RunnerMemoryMode? memoryMode,
    RunnerWorkspacePack? workspacePack,
  });

  TaskEither<LucentFailure, Unit> delete(String runnerId);

  TaskEither<LucentFailure, RunnerInvokeResult> invoke({
    required String runnerId,
    required String command,
    Map<String, Object>? params,
    int? timeoutMs,
  });

  TaskEither<LucentFailure, RunnerDirListing> listDirectory({
    required String runnerId,
    String path = '.',
    String? pageToken,
    int? maxEntries,
  });

  TaskEither<LucentFailure, RunnerFetchedFile> fetchFile({
    required String runnerId,
    required String path,
    int? maxBytes,
  });

  /// Persist allow-once / always / deny for a pending tool approval.
  TaskEither<LucentFailure, Unit> decideApproval({
    required String approvalId,
    required String decision,
  });
}
