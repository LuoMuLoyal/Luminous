import 'package:luminous/core/database/database.dart';
import 'package:luminous/core/plugins/runtime.dart';

/// Typed capability token for the local SQLite database service.
const PluginServiceToken<AppDatabase> databaseToken =
    PluginServiceToken<AppDatabase>('storage.database');
