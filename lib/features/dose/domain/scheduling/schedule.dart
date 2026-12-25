// Ported from DoseWise (https://github.com/MalicKAbdullah/dosewise),
// commit cc9ac1e. Copyright (c) 2026 Abdullah Malik. MIT License.
//
// Adapted for Luminous: weekdays use Luminous's 0=Sun..6=Sat convention
// (the same as MedicineReminderItem.daysOfWeek), not Dart's 1=Mon..7=Sun.

/// A time of day at minute precision, stored as local wall-clock time.
final class DoseTime implements Comparable<DoseTime> {
  const DoseTime({required this.hour, required this.minute})
    : assert(hour >= 0 && hour < 24, 'hour must be 0-23'),
      assert(minute >= 0 && minute < 60, 'minute must be 0-59');

  final int hour;
  final int minute;

  int get minutesOfDay => hour * 60 + minute;

  /// The local wall-clock instant for this time on [day].
  ///
  /// Uses calendar-field construction rather than adding a [Duration], so the
  /// dose stays at the same wall-clock time across DST transitions.
  DateTime onDay(DateTime day) =>
      DateTime(day.year, day.month, day.day, hour, minute);

  String toJson() =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

  @override
  int compareTo(DoseTime other) => minutesOfDay - other.minutesOfDay;

  @override
  bool operator ==(Object other) =>
      other is DoseTime && other.hour == hour && other.minute == minute;

  @override
  int get hashCode => Object.hash(hour, minute);

  @override
  String toString() => toJson();
}

/// Luminous weekday numbering: Sunday = 0, Monday = 1, ..., Saturday = 6.
///
/// Matches `MedicineReminderItem.daysOfWeek` (`DateTime.weekday % 7`).
abstract final class LuminousWeekday {
  static const int sunday = 0;
  static const int monday = 1;
  static const int tuesday = 2;
  static const int wednesday = 3;
  static const int thursday = 4;
  static const int friday = 5;
  static const int saturday = 6;

  static const Set<int> all = {
    sunday,
    monday,
    tuesday,
    wednesday,
    thursday,
    friday,
    saturday,
  };

  /// Converts [day] to Luminous weekday numbering (0=Sun..6=Sat).
  static int of(DateTime day) => day.weekday % 7;
}

/// How a medication schedule repeats.
enum ScheduleType {
  /// Fixed times of day on selected weekdays.
  weekly,

  /// Fixed times of day every N days, anchored to the medication start date.
  interval,

  /// No schedule; doses are logged manually.
  asNeeded,
}

/// Describes when a medication should be taken. Immutable and pure Dart.
final class Schedule {
  const Schedule.weekly({required this.times, required this.weekdays})
    : type = ScheduleType.weekly,
      intervalDays = 1;

  const Schedule.interval({required this.times, required int everyDays})
    : assert(everyDays >= 1, 'interval must be at least 1 day'),
      type = ScheduleType.interval,
      intervalDays = everyDays,
      weekdays = const {};

  const Schedule.asNeeded()
    : type = ScheduleType.asNeeded,
      times = const [],
      weekdays = const {},
      intervalDays = 1;

  final ScheduleType type;

  /// Times of day, used by [ScheduleType.weekly] and [ScheduleType.interval].
  final List<DoseTime> times;

  /// Selected weekdays in Luminous numbering (0=Sun..6=Sat), weekly only.
  final Set<int> weekdays;

  /// Interval length in days, interval only.
  final int intervalDays;

  /// Whether any dose falls on the calendar day [day], given the schedule
  /// [anchor] date (the medication start date). Ignores the active date range;
  /// callers clamp to it (see [ScheduledMedication.isActiveOn]).
  bool occursOn(DateTime day, DateTime anchor) {
    switch (type) {
      case ScheduleType.weekly:
        return weekdays.contains(LuminousWeekday.of(day));
      case ScheduleType.interval:
        if (intervalDays < 1) return false;
        // Compare via UTC calendar dates so day counts stay exact across DST.
        final daysSinceAnchor = DateTime.utc(day.year, day.month, day.day)
            .difference(DateTime.utc(anchor.year, anchor.month, anchor.day))
            .inDays;
        return daysSinceAnchor >= 0 && daysSinceAnchor % intervalDays == 0;
      case ScheduleType.asNeeded:
        return false;
    }
  }

  /// Times of day in chronological order.
  List<DoseTime> get sortedTimes => [...times]..sort();
}
