import 'package:flutter_test/flutter_test.dart';
import 'package:luminous/features/health_data/domain/sleep/sleep_naps.dart';

var _nextId = 0;

SleepWindow _session(
  String start,
  String end,
  int asleepMinutes, {
  String? zone = '+02:00',
  String? id,
}) {
  final suffix = zone ?? '+00:00';
  return SleepWindow(
    id: id ?? 'session-${_nextId++}',
    start: DateTime.parse('$start$suffix'),
    end: DateTime.parse('$end$suffix'),
    zoneOffset: zone == null ? null : _parseOffset(zone),
    asleep: Duration(minutes: asleepMinutes),
  );
}

Duration _parseOffset(String zone) {
  final match = RegExp(r'^([+-])(\d{2}):(\d{2})$').firstMatch(zone);
  if (match == null) return Duration.zero;
  final sign = match.group(1) == '-' ? -1 : 1;
  final hours = int.parse(match.group(2)!);
  final minutes = int.parse(match.group(3)!);
  return Duration(hours: hours * sign, minutes: minutes * sign);
}

List<String> _ids(Set<String> naps) => naps.toList()..sort();

void main() {
  test('an afternoon nap far from the night is a nap', () {
    final night = _session('2026-03-22T23:00', '2026-03-23T07:00', 450);
    final nap = _session('2026-03-23T13:00', '2026-03-23T14:30', 80);
    expect(_ids(findSleepNaps([night, nap])), [nap.id]);
  });

  test('sleep touching the main sleep is not a nap', () {
    final daySleep = _session('2026-03-23T08:00', '2026-03-23T15:00', 400);
    final after = _session('2026-03-23T15:00', '2026-03-23T16:00', 60);
    expect(findSleepNaps([daySleep, after]), isEmpty);
  });

  test('an evening sleep close to the next night is not a nap', () {
    final night = _session('2026-03-22T23:00', '2026-03-23T07:00', 450);
    final evening = _session('2026-03-23T18:00', '2026-03-23T19:30', 80);
    final nextNight = _session('2026-03-23T21:00', '2026-03-24T07:00', 540);
    expect(findSleepNaps([night, evening, nextNight]), isEmpty);
  });

  test('a day with only a nap keeps it as main sleep', () {
    expect(
      findSleepNaps([_session('2026-03-23T13:00', '2026-03-23T14:30', 80)]),
      isEmpty,
    );
  });

  test('a nap is more than two hours from the night', () {
    final night = _session('2026-03-22T23:00', '2026-03-23T07:00', 450);
    final atTheLimit = _session('2026-03-23T09:00', '2026-03-23T10:30', 80);
    final pastIt = _session('2026-03-23T09:01', '2026-03-23T10:30', 80);
    expect(findSleepNaps([night, atTheLimit]), isEmpty);
    expect(_ids(findSleepNaps([night, pastIt])), [pastIt.id]);
  });

  test('on a tie the earlier session is the main sleep', () {
    final morning = _session('2026-03-23T08:00', '2026-03-23T10:00', 120);
    final afternoon = _session('2026-03-23T14:00', '2026-03-23T16:00', 120);
    expect(_ids(findSleepNaps([afternoon, morning])), [afternoon.id]);
  });

  test('three hours of sleep is not a nap', () {
    final night = _session('2026-03-22T23:00', '2026-03-23T07:00', 450);
    final threeHours = _session('2026-03-23T12:00', '2026-03-23T15:30', 180);
    final justUnder = _session('2026-03-24T12:00', '2026-03-24T15:30', 179);
    final nextNight = _session('2026-03-23T23:00', '2026-03-24T07:00', 450);
    expect(_ids(findSleepNaps([night, threeHours, nextNight, justUnder])), [
      justUnder.id,
    ]);
  });

  test('less than fifteen minutes of sleep is not a nap', () {
    final night = _session('2026-03-22T23:00', '2026-03-23T07:00', 450);
    final short = _session('2026-03-23T13:00', '2026-03-23T13:20', 14);
    final longEnough = _session('2026-03-23T16:00', '2026-03-23T16:20', 15);
    expect(_ids(findSleepNaps([night, short, longEnough])), [longEnough.id]);
  });

  test('a nap starts from 06:00 to before 20:00 local time', () {
    final night = _session('2026-03-22T21:00', '2026-03-23T03:00', 330);
    final beforeSix = _session('2026-03-23T05:59', '2026-03-23T06:59', 60);
    final atSix = _session('2026-03-23T06:00', '2026-03-23T07:00', 60);
    final beforeEightPm = _session('2026-03-23T19:59', '2026-03-23T20:59', 60);
    final atEightPm = _session('2026-03-23T20:00', '2026-03-23T21:00', 60);
    expect(findSleepNaps([night, beforeSix]), isEmpty);
    expect(_ids(findSleepNaps([night, atSix])), [atSix.id]);
    expect(_ids(findSleepNaps([night, beforeEightPm])), [beforeEightPm.id]);
    expect(findSleepNaps([night, atEightPm]), isEmpty);
  });

  test('the first part of a night split after 20:00 is not a nap', () {
    final night = _session('2026-03-22T23:00', '2026-03-23T07:00', 450);
    final firstPart = _session('2026-03-23T20:13', '2026-03-23T23:54', 161);
    final rest = _session('2026-03-24T02:08', '2026-03-24T07:00', 290);
    expect(findSleepNaps([night, firstPart, rest]), isEmpty);
  });

  test('a session is read in its own zone offset', () {
    final night = _session(
      '2026-03-22T23:00',
      '2026-03-23T07:00',
      450,
      zone: '-05:00',
    );
    final nap = _session(
      '2026-03-23T19:00',
      '2026-03-23T20:00',
      60,
      zone: '-05:00',
    );
    expect(_ids(findSleepNaps([night, nap])), [nap.id]);
  });

  test('without a zone offset, sleep close to the night is not a nap', () {
    final night = _session(
      '2026-03-23T09:00',
      '2026-03-23T13:30',
      250,
      zone: null,
    );
    final secondHalf = _session(
      '2026-03-23T16:30',
      '2026-03-23T18:30',
      110,
      zone: null,
    );
    expect(findSleepNaps([night, secondHalf]), isEmpty);
  });

  test('without a zone offset a nap is more than four hours away', () {
    final night = _session(
      '2026-03-22T23:00',
      '2026-03-23T07:00',
      450,
      zone: null,
    );
    final atFourHours = _session(
      '2026-03-23T11:00',
      '2026-03-23T12:00',
      60,
      zone: null,
    );
    final afterFourHours = _session(
      '2026-03-23T11:01',
      '2026-03-23T12:00',
      59,
      zone: null,
    );
    expect(findSleepNaps([night, atFourHours]), isEmpty);
    expect(_ids(findSleepNaps([night, afterFourHours])), [afterFourHours.id]);
  });

  test('without a zone offset the start hour is not checked', () {
    final night = _session(
      '2026-03-22T12:00',
      '2026-03-22T20:00',
      450,
      zone: null,
    );
    final nap = _session(
      '2026-03-23T02:00',
      '2026-03-23T03:00',
      60,
      zone: null,
    );
    final nextNight = _session(
      '2026-03-23T12:00',
      '2026-03-23T20:00',
      450,
      zone: null,
    );
    expect(_ids(findSleepNaps([night, nap, nextNight])), [nap.id]);
  });

  test('without a zone offset the issue nap is a nap', () {
    final night = _session(
      '2026-04-17T22:22',
      '2026-04-18T04:35',
      372,
      zone: null,
    );
    final nap = _session(
      '2026-04-18T13:48',
      '2026-04-18T14:04',
      16,
      zone: null,
    );
    expect(_ids(findSleepNaps([night, nap])), [nap.id]);
  });

  test('a nap before the next night is a nap', () {
    final night = _session('2026-03-22T23:00', '2026-03-23T07:00', 450);
    final nap = _session('2026-03-23T18:40', '2026-03-23T20:02', 80);
    final nextNight = _session('2026-03-23T23:32', '2026-03-24T07:00', 420);
    expect(_ids(findSleepNaps([night, nap, nextNight])), [nap.id]);
  });

  test('main sleep has the most asleep time, not the longest window', () {
    final mostSleep = _session('2026-03-23T08:00', '2026-03-23T10:00', 115);
    final longerWindow = _session('2026-03-23T13:00', '2026-03-23T16:30', 90);
    expect(_ids(findSleepNaps([longerWindow, mostSleep])), [longerWindow.id]);
  });
}
