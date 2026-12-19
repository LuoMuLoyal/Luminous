import 'package:drift/drift.dart';

/// Cache table for imported health-extension resources (meal plans, lab
/// reports, medicine stock/taper/history, cycle events).
///
/// Keys are repository-scoped so one table can serve all four resources while
/// still supporting prefix invalidation after a write:
/// - `plans:*`
/// - `labs:*`
/// - `meds:*`
/// - `cycle:*`
class HealthExtensionCacheEntries extends Table {
  TextColumn get id => text()();
  TextColumn get data => text()();
  DateTimeColumn get cachedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
