import 'dart:convert';

import 'package:luminous/core/storage/kv_store.dart';
import 'package:luminous/features/plugins/domain/entities/plugin.dart';

/// Persists externally installed declarative plugin packages as JSON in KV.
class ExternalPluginStore {
  const ExternalPluginStore(this._store);

  final KvStore _store;

  static const String storageKey = 'plugins.external.installed';

  List<ExternalPluginRecord> load() {
    final raw = _store.getOrNull<String>(storageKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      final records = <ExternalPluginRecord>[];
      for (final entry in decoded) {
        if (entry is! Map) continue;
        try {
          records.add(
            ExternalPluginRecord.fromJson(Map<String, Object?>.from(entry)),
          );
        } on Object {
          // Skip a single corrupt record instead of losing every installed plugin.
        }
      }
      return records;
    } on Object {
      return const [];
    }
  }

  Future<void> save(List<ExternalPluginRecord> records) {
    return _store.set(
      storageKey,
      jsonEncode([for (final record in records) record.toJson()]),
    );
  }
}
