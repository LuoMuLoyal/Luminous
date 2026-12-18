/// settings feature 展示层的数据接缝。
///
/// 展示层不应直接 import `settings/data/`。这里把它再导出一次，作为展示层唯一入口。
library;

export 'package:luminous/app/composition/settings/data_storage.dart';
export 'package:luminous/app/composition/settings/notification_permission.dart';
export 'package:luminous/app/composition/settings/notification_preferences.dart';
export 'package:luminous/app/composition/settings/profile.dart';
export 'package:luminous/features/settings/data/datasources/plugins_local_catalog.dart';
export 'package:luminous/features/settings/data/repositories/assistant_memory.dart';
export 'package:luminous/features/settings/data/repositories/channels.dart';
export 'package:luminous/features/settings/data/repositories/connectors.dart';
export 'package:luminous/features/settings/data/repositories/lucent.dart';
export 'package:luminous/features/settings/data/repositories/plugins.dart';
export 'package:luminous/features/settings/data/repositories/runners.dart';
export 'package:luminous/features/settings/data/repositories/skills.dart';
export 'package:luminous/features/settings/data/services/plugin_layout_sync.dart';
export 'package:luminous/features/settings/data/services/skill_package_loader.dart';
export 'package:luminous/features/settings/data/services/skill_roots.dart';
