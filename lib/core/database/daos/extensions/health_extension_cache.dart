part of '../../database.dart';

/// Data access object for the shared health-extension cache table.
///
/// The value is the serialized generated DTO so cache hits keep the exact
/// wire shape and can be decoded by the same mapper as a network response.
@DriftAccessor(tables: [HealthExtensionCacheEntries])
class HealthExtensionCacheDao extends DatabaseAccessor<AppDatabase>
    with _$HealthExtensionCacheDaoMixin {
  HealthExtensionCacheDao(super.db);

  Future<String?> fetch(String key) async {
    final row = await (select(
      healthExtensionCacheEntries,
    )..where((t) => t.id.equals(key))).getSingleOrNull();
    return row?.data;
  }

  Future<void> replace(String key, String jsonData) async {
    await into(healthExtensionCacheEntries).insertOnConflictUpdate(
      HealthExtensionCacheEntriesCompanion.insert(
        id: key,
        data: jsonData,
        cachedAt: DateTime.now(),
      ),
    );
  }

  Future<void> removeByPrefix(String prefix) async {
    await (delete(
      healthExtensionCacheEntries,
    )..where((t) => t.id.like('$prefix%'))).go();
  }

  Future<void> clear() async {
    await delete(healthExtensionCacheEntries).go();
  }
}
