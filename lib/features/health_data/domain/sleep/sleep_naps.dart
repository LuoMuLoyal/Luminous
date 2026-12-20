// Ported from the-momentum/open-wearables (MIT License).
// Source: backend/app/services/sleep_naps.py
// Commit: 8211379 (https://github.com/the-momentum/open-wearables/commit/8211379)
// Copyright (c) 2025 Momentum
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
//
// Adapted for Luminous: SQLAlchemy repositories, provider allow-list and DB
// re-flagging removed; local-calendar helpers rewritten with `Duration`
// offsets. The pure nap classification rules and default merge gap are kept.

/// Less sleep than this hardly makes a nap.
const Duration napMinSleep = Duration(minutes: 15);

/// 3 h of sleep or more is never a nap.
const Duration napMaxSleep = Duration(hours: 3);

/// Without a zone offset the start hour isn't known, so a nap has to be
/// further from the night than a night-time awakening lasts.
const Duration napGapWithoutZone = Duration(hours: 4);

/// Default merge gap between a sleep session and its main night sleep.
const Duration defaultSleepEndGap = Duration(minutes: 120);

/// One sleep session window. [start] and [end] are instants (the same instant
/// regardless of whether they are UTC or local); [zoneOffset] is the provider's
/// local offset when known.
class SleepWindow {
  const SleepWindow({
    required this.id,
    required this.start,
    required this.end,
    required this.asleep,
    this.zoneOffset,
  });

  final String id;
  final DateTime start;
  final DateTime end;
  final Duration? zoneOffset;
  final Duration asleep;

  DateTime get _localEnd {
    final utc = end.toUtc();
    return zoneOffset == null ? utc : utc.add(zoneOffset!);
  }

  DateTime get wakeDate {
    final local = _localEnd;
    return DateTime.utc(local.year, local.month, local.day);
  }

  DateTime get _localStart {
    final utc = start.toUtc();
    return zoneOffset == null ? utc : utc.add(zoneOffset!);
  }

  /// Its sleep fits a nap and, when its zone offset gives the start hour, it
  /// starts in the daytime (06:00–19:59 local).
  bool get couldBeNap {
    if (asleep < napMinSleep || asleep >= napMaxSleep) return false;
    if (zoneOffset == null) return true;
    final hour = _localStart.hour;
    return hour >= 6 && hour < 20;
  }
}

Duration _gapBetween(SleepWindow a, SleepWindow b) {
  final aStartMinusBEnd = a.start.difference(b.end);
  final bStartMinusAEnd = b.start.difference(a.end);
  const zero = Duration.zero;
  if (aStartMinusBEnd >= bStartMinusAEnd) {
    return aStartMinusBEnd > zero ? aStartMinusBEnd : zero;
  }
  return bStartMinusAEnd > zero ? bStartMinusAEnd : zero;
}

bool _isEarlierMain(SleepWindow candidate, SleepWindow current) {
  if (candidate.asleep > current.asleep) return true;
  if (candidate.asleep < current.asleep) return false;
  return candidate.start.isBefore(current.start);
}

/// The naps among one data source's sessions.
Set<String> findSleepNaps(
  List<SleepWindow> sessions, {
  Duration mergeGap = defaultSleepEndGap,
}) {
  final byDay = <DateTime, List<SleepWindow>>{};
  for (final session in sessions) {
    byDay.putIfAbsent(session.wakeDate, () => <SleepWindow>[]).add(session);
  }
  final mains = <DateTime, SleepWindow>{};
  for (final entry in byDay.entries) {
    var main = entry.value.first;
    for (final candidate in entry.value.skip(1)) {
      if (_isEarlierMain(candidate, main)) {
        main = candidate;
      }
    }
    mains[entry.key] = main;
  }

  final naps = <String>{};
  for (final entry in byDay.entries) {
    final day = entry.key;
    final nextDay = DateTime.utc(day.year, day.month, day.day + 1);
    final nights = <SleepWindow>[
      mains[day]!,
      if (mains[nextDay] != null) mains[nextDay]!,
    ];
    for (final session in entry.value) {
      final limit = session.zoneOffset != null
          ? mergeGap
          : (mergeGap > napGapWithoutZone ? mergeGap : napGapWithoutZone);
      if (identical(session, mains[day])) continue;
      if (!session.couldBeNap) continue;
      final farFromNights = nights.every(
        (night) => _gapBetween(session, night) > limit,
      );
      if (farFromNights) {
        naps.add(session.id);
      }
    }
  }
  return naps;
}
