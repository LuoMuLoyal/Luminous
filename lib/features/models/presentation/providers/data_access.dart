/// models feature 展示层的数据接缝。
///
/// 展示层不直接 import `models/data/`，这里转出标准接缝。
library;

import 'package:luminous/core/plugins/runtime.dart';
import 'package:luminous/features/models/domain/repositories/models.dart';

export 'package:luminous/features/models/data/repositories/lucent.dart';

/// Typed capability token for the assistant model configuration repository.
const PluginServiceToken<AssistantModelsRepository>
assistantModelsRepositoryToken = PluginServiceToken<AssistantModelsRepository>(
  'models.repository',
);
