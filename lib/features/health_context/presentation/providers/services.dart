import 'package:luminous/core/plugins/runtime.dart';
import 'package:luminous/features/health_context/domain/repositories/snapshot.dart';

/// Typed capability token for the health-context repository.
const PluginServiceToken<HealthContextRepository> healthContextRepositoryToken =
    PluginServiceToken<HealthContextRepository>('health.context_repository');
