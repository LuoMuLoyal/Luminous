import 'package:fpdart/fpdart.dart';
import 'package:luminous/features/settings/domain/entities/plugin.dart';
import 'package:luminous/shared/domain/failure.dart';

/// Plugin directory + per-user install state against Lucent `PluginsApi`.
abstract class PluginsRepository {
  TaskEither<LucentFailure, List<PluginDirectoryItem>> listDirectory({
    required String appVersion,
  });

  TaskEither<LucentFailure, List<PluginInstallState>> listInstalls();

  TaskEither<LucentFailure, PluginInstallState> saveInstall({
    required String pluginId,
    required String version,
    required bool enabled,
    int? ifVersion,
  });
}
