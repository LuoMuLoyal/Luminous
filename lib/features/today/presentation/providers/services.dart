import 'package:luminous/core/plugins/runtime.dart';
import 'package:luminous/features/today/domain/repositories/dashboard.dart';

/// Typed capability token for the Today dashboard aggregate repository.
const PluginServiceToken<TodayRepository> todayRepositoryToken =
    PluginServiceToken<TodayRepository>('today.repository');
