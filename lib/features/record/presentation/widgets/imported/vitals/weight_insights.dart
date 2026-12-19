// Vendored from Parthmagdum/FITNS (MIT License).
// Source: lib/core/insights.dart (weight-trend helpers only)
// Commit: fed7119 (https://github.com/Parthmagdum/FITNS/commit/fed7119)
// Copyright (c) 2026 Parth Magdum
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
// Adapted for Luminous: extracted the pure weight-trend functions from the
// larger insights library; math unchanged, no Flutter/database dependencies.
library;

/// A weigh-in reduced to what a trend needs.
typedef WeighIn = ({DateTime at, int grams});

/// The least-squares slope of weight over time, in grams per week, from
/// weigh-ins within [window] of the newest. Null with fewer than two
/// weigh-ins on different days, or under a week of data — too little to call
/// a trend.
double? weeklyWeightChange(
  List<WeighIn> weighIns, {
  Duration window = const Duration(days: 28),
}) {
  if (weighIns.length < 2) return null;
  final sorted = [...weighIns]..sort((a, b) => a.at.compareTo(b.at));
  final newest = sorted.last.at;
  final recent = [
    for (final w in sorted)
      if (!w.at.isBefore(newest.subtract(window))) w,
  ];
  if (recent.length < 2) return null;
  final span = newest.difference(recent.first.at);
  if (span < const Duration(days: 7)) return null;

  double days(DateTime t) => t.difference(recent.first.at).inMinutes / 1440;
  final n = recent.length;
  final meanX = recent.fold(0.0, (s, w) => s + days(w.at)) / n;
  final meanY = recent.fold(0.0, (s, w) => s + w.grams) / n;
  var num = 0.0;
  var den = 0.0;
  for (final w in recent) {
    final dx = days(w.at) - meanX;
    num += dx * (w.grams - meanY);
    den += dx * dx;
  }
  if (den == 0) return null;
  return num / den * 7;
}

/// Each weigh-in smoothed with the ones in the [days] before it — the line
/// that daily water-weight swings sit around.
List<WeighIn> movingAverage(List<WeighIn> weighIns, {int days = 7}) {
  final sorted = [...weighIns]..sort((a, b) => a.at.compareTo(b.at));
  return [
    for (final w in sorted)
      (
        at: w.at,
        grams: _mean([
          for (final o in sorted)
            if (!o.at.isAfter(w.at) &&
                w.at.difference(o.at) < Duration(days: days))
              o.grams,
        ]),
      ),
  ];
}

int _mean(List<int> values) =>
    (values.fold(0, (a, b) => a + b) / values.length).round();
