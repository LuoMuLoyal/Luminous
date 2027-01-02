/// settings feature 展示层的数据接缝。
///
/// 展示层不应直接 import `settings/data/`。这里把它再导出一次，作为展示层唯一入口。
library;

import 'package:luminous/core/plugins/runtime.dart';
import 'package:luminous/features/settings/domain/repositories/user_settings.dart';

export 'package:luminous/app/composition/settings/data_storage.dart';
export 'package:luminous/app/composition/settings/notification_permission.dart';
export 'package:luminous/app/composition/settings/notification_preferences.dart';
export 'package:luminous/app/composition/settings/profile.dart';
export 'package:luminous/features/settings/data/local_model/assistant.dart'
    show LocalAssistant;
export 'package:luminous/features/settings/data/repositories/assistant_memory.dart';
export 'package:luminous/features/settings/data/repositories/lucent.dart';

/// Typed capability token for the user-settings repository.
const PluginServiceToken<UserSettingsRepository> userSettingsRepositoryToken =
    PluginServiceToken<UserSettingsRepository>(
      'settings.user_settings_repository',
    );
