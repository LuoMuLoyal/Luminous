import 'package:luminous/core/plugins/runtime.dart';
import 'package:luminous/features/assistant/domain/repositories/assistant.dart';

/// Typed capability token for the assistant conversation repository.
const PluginServiceToken<AssistantRepository> assistantRepositoryToken =
    PluginServiceToken<AssistantRepository>('assistant.repository');

/// Typed capability token for the assistant attachment repository.
const PluginServiceToken<AssistantAttachmentsRepository>
assistantAttachmentsRepositoryToken =
    PluginServiceToken<AssistantAttachmentsRepository>('assistant.attachments');
