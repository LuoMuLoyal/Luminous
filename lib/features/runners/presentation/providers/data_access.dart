/// runners feature 展示层的数据接缝。
///
/// 展示层不直接 import `runners/data/`，这里转出标准接缝。
library;

import 'package:luminous/core/plugins/runtime.dart';
import 'package:luminous/features/runners/domain/repositories/runners.dart';

export 'package:luminous/features/runners/data/repositories/runners.dart';

/// Typed capability token for the runners repository.
const PluginServiceToken<RunnersRepository> runnersRepositoryToken =
    PluginServiceToken<RunnersRepository>('runners.repository');
