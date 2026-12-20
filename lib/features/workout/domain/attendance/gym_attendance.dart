// Ported from chathushkaimasara/My-Workouts (MIT License).
// Source: lib/state/workout_state.dart (gym attendance days tracking)
// Commit: 32ea39b (https://github.com/chathushkaimasara/My-Workouts/commit/32ea39b)
// Copyright (c) 2026 Chathushka Imasara
//
// MIT License
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in all
// copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
// SOFTWARE.

const int _minGymYear = 2000;
const int _maxGymYear = 2100;

/// Local `YYYY-MM-DD` key used by gym check-ins.
String formatGymDateKey(DateTime date) {
  final year = date.year.toString().padLeft(4, '0');
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

/// Parses a `YYYY-MM-DD` key; rejects malformed, out-of-range or impossible
/// calendar dates (e.g. Feb 30) and returns a local date.
DateTime? parseGymDateKey(String key) {
  final parts = key.trim().split('-');
  if (parts.length != 3) return null;
  final year = int.tryParse(parts[0]);
  final month = int.tryParse(parts[1]);
  final day = int.tryParse(parts[2]);
  if (year == null || month == null || day == null) return null;
  if (year < _minGymYear ||
      year > _maxGymYear ||
      month < 1 ||
      month > 12 ||
      day < 1 ||
      day > 31) {
    return null;
  }
  final date = DateTime(year, month, day);
  if (date.year != year || date.month != month || date.day != day) {
    return null;
  }
  return date;
}

bool isGymDay(Set<String> gymDays, DateTime date) =>
    gymDays.contains(formatGymDateKey(date));

/// Toggles [date] and returns the new marked state.
bool toggleGymDay(Set<String> gymDays, DateTime date) {
  final key = formatGymDateKey(date);
  if (gymDays.contains(key)) {
    gymDays.remove(key);
    return false;
  }
  gymDays.add(key);
  return true;
}

void setGymDay(Set<String> gymDays, DateTime date, bool marked) {
  final key = formatGymDateKey(date);
  if (marked) {
    gymDays.add(key);
  } else {
    gymDays.remove(key);
  }
}

int gymDayCountForYear(Set<String> gymDays, int year) {
  final prefix = '${year.toString().padLeft(4, '0')}-';
  return gymDays.where((key) => key.startsWith(prefix)).length;
}

int gymDayCountForMonth(Set<String> gymDays, int year, int month) {
  final prefix =
      '${year.toString().padLeft(4, '0')}-'
      '${month.toString().padLeft(2, '0')}-';
  return gymDays.where((key) => key.startsWith(prefix)).length;
}

/// Sorted years present in the check-in set plus [now]'s year.
List<int> availableGymYears(Set<String> gymDays, {DateTime? now}) {
  final years = <int>{(now ?? DateTime.now()).year};
  for (final key in gymDays) {
    final year = int.tryParse(key.split('-').first);
    if (year != null && year >= _minGymYear && year <= _maxGymYear) {
      years.add(year);
    }
  }
  return years.toList()..sort();
}
