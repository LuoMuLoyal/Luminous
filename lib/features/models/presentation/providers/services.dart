import 'package:luminous/core/plugins/runtime.dart';
import 'package:luminous/features/models/domain/repositories/models.dart';

/// Typed capability token for the assistant model configuration repository.
const PluginServiceToken<AssistantModelsRepository>
assistantModelsRepositoryToken = PluginServiceToken<AssistantModelsRepository>(
  'models.repository',
);
