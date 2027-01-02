/// assistant feature 展示层的数据接缝。
///
/// 展示层不应直接 import `assistant/data/`。这里把它再导出一次，作为展示层唯一入口。
library;

import 'package:luminous/core/plugins/runtime.dart';
import 'package:luminous/features/assistant/domain/repositories/assistant.dart';

export 'package:luminous/features/assistant/data/repositories/lucent.dart';

/// Typed capability token for the assistant conversation repository.
const PluginServiceToken<AssistantRepository> assistantRepositoryToken =
    PluginServiceToken<AssistantRepository>('assistant.repository');

/// Typed capability token for the assistant attachment repository.
const PluginServiceToken<AssistantAttachmentsRepository>
assistantAttachmentsRepositoryToken =
    PluginServiceToken<AssistantAttachmentsRepository>('assistant.attachments');
