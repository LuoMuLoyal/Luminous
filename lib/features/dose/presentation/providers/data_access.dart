/// dose feature 展示层的数据接缝。
///
/// 展示层不直接 import `dose/data/`，这里转出标准接缝。
library;

import 'package:luminous/core/plugins/runtime.dart';
import 'package:luminous/features/dose/domain/repositories/log.dart';

export 'package:luminous/features/dose/data/datasources/cached.dart';
export 'package:luminous/features/dose/data/datasources/remote.dart';

/// Typed capability token for the dose-log repository.
const PluginServiceToken<DoseLogRepository> doseLogRepositoryToken =
    PluginServiceToken<DoseLogRepository>('medicine.dose_log_repository');
