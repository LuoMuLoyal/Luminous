import 'package:luminous/core/plugins/runtime.dart';
import 'package:luminous/features/customizer/domain/repositories/layout.dart';

/// Typed capability token for the surface layout repository.
const PluginServiceToken<LayoutRepository> layoutRepositoryToken =
    PluginServiceToken<LayoutRepository>('customizer.layout_repository');
