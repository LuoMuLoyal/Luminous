import 'package:luminous/core/plugins/runtime.dart';
import 'package:luminous/features/settings/presentation/providers/data_access.dart';

/// Typed capability token for the on-device assistant runtime service.
const PluginServiceToken<LocalAssistant> localAssistantToken =
    PluginServiceToken<LocalAssistant>('local.assistant');
