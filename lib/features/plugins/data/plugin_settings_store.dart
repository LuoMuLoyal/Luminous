import 'package:luminous/core/storage/kv_store.dart';
import 'package:luminous/features/plugins/domain/entities/plugin.dart';

/// Per-user local persistence for values of plugin-contributed settings.
class PluginSettingsStore {
  const PluginSettingsStore(this._store);

  final KvStore _store;

  static String keyFor(String pluginId, String settingKey) =>
      'plugin.$pluginId.settings.$settingKey';

  Object? read(String pluginId, PluginSettingContribution setting) {
    final stored = _store.getOrNull<Object?>(keyFor(pluginId, setting.key));
    return stored ?? setting.defaultValue;
  }

  Future<void> write(
    String pluginId,
    PluginSettingContribution setting,
    Object? value,
  ) {
    return _store.set(keyFor(pluginId, setting.key), value);
  }
}
