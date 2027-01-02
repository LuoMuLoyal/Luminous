/// plugins feature 展示层的数据接缝。
///
/// 展示层不直接 import `plugins/data/`，这里转出标准接缝。
library;

export 'package:luminous/app/composition/plugins/composition.dart';
export 'package:luminous/app/composition/plugins/externals.dart';
export 'package:luminous/app/composition/plugins/runtime.dart';
export 'package:luminous/features/plugins/data/bundled_catalog.dart';
export 'package:luminous/features/plugins/data/datasources/plugins_local_catalog.dart';
export 'package:luminous/features/plugins/data/externals.dart';
export 'package:luminous/features/plugins/data/package_signature.dart';
export 'package:luminous/features/plugins/data/plugin_assets.dart';
export 'package:luminous/features/plugins/data/plugin_settings_store.dart';
export 'package:luminous/features/plugins/data/repositories/plugins.dart';
