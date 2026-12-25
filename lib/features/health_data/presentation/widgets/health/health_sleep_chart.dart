// Vendored and adapted from rebelappstudio/genui_personal_health_companion
// (MIT License).
// Sources:
//   lib/genui/catalog/sleep_chart/sleep_chart_day.dart
//   lib/genui/catalog/sleep_chart/sleep_chart_week_month.dart
//   lib/genui/catalog/sleep_chart/sleep_chart_shared.dart
//   lib/genui/catalog/sleep_chart/sleep_chart.dart
//   lib/model/sleep/sleep_stage.dart, lib/model/sleep/sleep_record.dart
// Commit: 47786ae07bad80d96d74890b08626ababd6c7a66
// (https://github.com/rebelappstudio/genui_personal_health_companion/commit/47786ae07bad80d96d74890b08626ababd6c7a66)
// Copyright (c) 2026 Rebel App Studio
// License: MIT — full notice at
// https://github.com/rebelappstudio/genui_personal_health_companion/blob/47786ae07bad80d96d74890b08626ababd6c7a66/LICENSE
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
// Adapted for Luminous: GenUI catalog item, Riverpod/datasource plumbing and
// theme extensions replaced by explicit model props (HealthSleepStageSpan /
// HealthSleepNight); Material import switched to material_ui; fl_chart stacked
// bars and GenUI card chrome replaced by CustomPainters and Material theme
// colors. Day hypnogram, stage colors, view selector, tooltip behavior and
// week/month period bars are preserved.
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// One polysomnography-style sleep stage interval.
enum HealthSleepStage {
  awake('Awake', Color(0xFFEF5350), 3),
  rem('REM', Color(0xFF00BCD4), 2),
  light('Core', Color(0xFF2196F3), 1),
  deep('Deep', Color(0xFF9C27B0), 0);

  const HealthSleepStage(this.label, this.color, this.lane);

  /// Display name for the stage.
  final String label;

  /// Stage identity color (carried over from the source app).
  final Color color;

  /// Hypnogram lane, 0 = bottom (deep) … 3 = top (awake).
  final int lane;
}

/// One sleep stage period with explicit local start/end timestamps.
class HealthSleepStageSpan {
  const HealthSleepStageSpan({
    required this.stage,
    required this.start,
    required this.end,
  });

  final HealthSleepStage stage;
  final DateTime start;
  final DateTime end;
}

/// One night of sleep: its calendar date, stage spans and optional quality
/// score (0–100).
class HealthSleepNight {
  const HealthSleepNight({
    required this.date,
    required this.stages,
    this.qualityScore,
  });

  /// Calendar date used for day/week/month grouping and day labels.
  final DateTime date;

  /// Stage spans; sorted by start internally so unsorted input is tolerated.
  final List<HealthSleepStageSpan> stages;

  /// Optional sleep quality score, 0–100; drives the quality badge.
  final int? qualityScore;
}

/// Time-scale of the sleep chart.
enum HealthSleepView { day, week, month }

DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

DateTime _addDays(DateTime d, int days) =>
    DateTime(d.year, d.month, d.day + days);

DateTime _weekStart(DateTime d) {
  final day = _dateOnly(d);
  return DateTime(day.year, day.month, day.day - (day.weekday - 1));
}

DateTime _monthStart(DateTime d) => DateTime(d.year, d.month);

int _dayOffset(DateTime date, DateTime periodStart) =>
    DateTime.utc(date.year, date.month, date.day)
        .difference(
          DateTime.utc(periodStart.year, periodStart.month, periodStart.day),
        )
        .inDays;

List<HealthSleepStageSpan> _sortedSpans(HealthSleepNight night) =>
    night.stages.where((s) => s.end.isAfter(s.start)).toList()
      ..sort((a, b) => a.start.compareTo(b.start));

({DateTime start, DateTime end})? _sleepWindow(HealthSleepNight night) {
  final spans = _sortedSpans(night);
  if (spans.isEmpty) return null;
  var start = spans.first.start;
  var end = spans.first.end;
  for (final span in spans.skip(1)) {
    if (span.start.isBefore(start)) start = span.start;
    if (span.end.isAfter(end)) end = span.end;
  }
  return (start: start, end: end);
}

double _minutesBetween(DateTime start, DateTime end) =>
    end.difference(start).inSeconds / 60;

String _formatDuration(Duration duration) {
  final totalMinutes = duration.inMinutes;
  final hours = totalMinutes ~/ 60;
  final minutes = totalMinutes % 60;
  if (hours == 0) return '${minutes}m';
  if (minutes == 0) return '${hours}h';
  return '${hours}h ${minutes}m';
}

/// Minutes on a sleep-window clock: afternoon/evening times come before the
/// next morning, so 11 PM is 1380 and 7 AM is 1860. This keeps a night that
/// crosses midnight on one continuous vertical scale.
double _sleepMinutes(DateTime t) {
  final minutes = t.hour * 60 + t.minute + t.second / 60;
  return minutes < 12 * 60 ? minutes + 24 * 60 : minutes;
}

String _formatClock(double totalMinutes) {
  final hour24 = ((totalMinutes / 60).round() % 24 + 24) % 24;
  final period = hour24 < 12 ? 'AM' : 'PM';
  final hour = hour24 % 12 == 0 ? 12 : hour24 % 12;
  return '$hour $period';
}

/// Whole-hour y-axis ticks for the period chart. Picks a tick count that
/// divides the span so labels land on clean clock times.
List<double> _periodAxisValues(double minY, double maxY) {
  final hours = ((maxY - minY) / 60).round();
  var divisions = 1;
  for (final candidate in const [4, 3, 2]) {
    if (hours > 0 && hours % candidate == 0) {
      divisions = candidate;
      break;
    }
  }
  return [
    for (var i = 0; i <= divisions; i++) minY + (maxY - minY) * i / divisions,
  ];
}

(double minY, double maxY) _globalSleepBounds(List<HealthSleepNight> nights) {
  double? minV;
  double? maxV;
  for (final night in nights) {
    for (final span in _sortedSpans(night)) {
      final start = _sleepMinutes(span.start);
      var end = _sleepMinutes(span.end);
      if (end < start) end += 24 * 60;
      if (minV == null || start < minV) minV = start;
      if (maxV == null || end > maxV) maxV = end;
    }
  }
  if (minV == null || maxV == null) return (22 * 60, 30 * 60);
  final minY = (minV / 60).floor() * 60.0;
  var maxY = (maxV / 60).ceil() * 60.0;
  if (maxY <= minY) maxY = minY + 60;
  return (minY, maxY);
}

const double _periodXAxisHeight = 24;

/// Height reserved for the period bar chart: a horizontal gridline per y tick,
/// stacked stage bars per night, and a five-slot month / seven-slot week x-axis.
double _plotHeight(double height) => math.max(0.0, height - _periodXAxisHeight);

/// Geometry of one night's bar in the week/month chart. Shared by the painter
/// and tap hit-testing so tooltips line up with the drawn stack.
Rect _periodBarRect(
  Size size,
  int dayIndex,
  int periodDays,
  HealthSleepNight night,
  double minY,
  double maxY,
) {
  final plotH = _plotHeight(size.height);
  if (plotH <= 0 || size.width <= 0 || periodDays <= 0) return Rect.zero;
  final window = _sleepWindow(night);
  if (window == null) return Rect.zero;
  final slotWidth = size.width / periodDays;
  final barWidth = (slotWidth * 0.5).clamp(4.0, 24.0).toDouble();
  final centerX = slotWidth * (dayIndex + 0.5);
  final bed = _sleepMinutes(window.start);
  final wake = _sleepMinutes(window.end);
  double y(double v) => plotH * (1 - (v - minY) / (maxY - minY));
  final top = y(wake);
  final bottom = y(bed);
  return Rect.fromLTRB(
    centerX - barWidth / 2,
    math.min(top, bottom),
    centerX + barWidth / 2,
    math.max(top, bottom),
  );
}

/// Sleep stage chart with day / week / month views.
///
/// Day view draws a tap-to-inspect hypnogram (Awake / REM / Core / Deep lanes,
/// swipe between nights). Week and month views draw one stacked stage bar per
/// night on a shared clock axis, with tap-to-pin date + duration tooltips.
/// Purely presentational: the caller supplies [nights] already mapped from
/// record data. Swiping between pages and tapping stages are self-contained
/// state.
class HealthSleepChart extends StatefulWidget {
  const HealthSleepChart({
    super.key,
    required this.nights,
    this.initialNightIndex,
    this.initialView = HealthSleepView.week,
    this.height = 220,
    this.showViewSelector = true,
    this.emptyText = 'No sleep data',
  });

  /// Nights to plot, in any order; day view keeps the given order.
  final List<HealthSleepNight> nights;

  /// Night shown first in day view; defaults to the most recent night.
  final int? initialNightIndex;

  /// View shown on first build.
  final HealthSleepView initialView;

  /// Height of the plot area (the header and selector sit above it).
  final double height;

  /// Whether to show the D / W / M segmented selector.
  final bool showViewSelector;

  /// Text shown when [nights] is empty.
  final String emptyText;

  @override
  State<HealthSleepChart> createState() => _HealthSleepChartState();
}

class _HealthSleepChartState extends State<HealthSleepChart> {
  late HealthSleepView _view;
  late int _nightIndex;
  late int _weekIndex;
  late int _monthIndex;
  late final PageController _dayController;
  late final PageController _weekController;
  late final PageController _monthController;

  List<DateTime> get _weeks {
    final weeks = <DateTime>{};
    for (final night in widget.nights) {
      weeks.add(_weekStart(night.date));
    }
    return weeks.toList()..sort();
  }

  List<DateTime> get _months {
    final months = <DateTime>{};
    for (final night in widget.nights) {
      months.add(_monthStart(night.date));
    }
    return months.toList()..sort();
  }

  @override
  void initState() {
    super.initState();
    _view = widget.initialView;
    final nights = widget.nights;
    final requestedNight = widget.initialNightIndex ?? nights.length - 1;
    _nightIndex = nights.isEmpty
        ? 0
        : requestedNight.clamp(0, nights.length - 1).toInt();
    final weeks = _weeks;
    final months = _months;
    _weekIndex = weeks.isEmpty ? 0 : weeks.length - 1;
    _monthIndex = months.isEmpty ? 0 : months.length - 1;
    _dayController = PageController(initialPage: _nightIndex);
    _weekController = PageController(initialPage: _weekIndex);
    _monthController = PageController(initialPage: _monthIndex);
  }

  @override
  void dispose() {
    _dayController.dispose();
    _weekController.dispose();
    _monthController.dispose();
    super.dispose();
  }

  List<HealthSleepNight> _nightsInWeek(DateTime weekStart) {
    final end = _addDays(weekStart, 7);
    return widget.nights.where((night) {
      final date = _dateOnly(night.date);
      return !date.isBefore(weekStart) && date.isBefore(end);
    }).toList()..sort((a, b) => a.date.compareTo(b.date));
  }

  List<HealthSleepNight> _nightsInMonth(DateTime monthStart) {
    final end = DateTime(monthStart.year, monthStart.month + 1);
    return widget.nights.where((night) {
      final date = _dateOnly(night.date);
      return !date.isBefore(monthStart) && date.isBefore(end);
    }).toList()..sort((a, b) => a.date.compareTo(b.date));
  }

  Duration _averageDuration(List<HealthSleepNight> nights) {
    var total = Duration.zero;
    var count = 0;
    for (final night in nights) {
      final window = _sleepWindow(night);
      if (window == null) continue;
      total += window.end.difference(window.start);
      count++;
    }
    if (count == 0) return Duration.zero;
    return Duration(minutes: total.inMinutes ~/ count);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final nights = widget.nights;
    if (nights.isEmpty) {
      return SizedBox(
        height: widget.height,
        child: Center(
          child: Text(
            widget.emptyText,
            style: TextStyle(color: scheme.onSurfaceVariant),
          ),
        ),
      );
    }
    final weeks = _weeks;
    final months = _months;
    final bounds = _globalSleepBounds(nights);
    final nightIndex = _nightIndex.clamp(0, nights.length - 1).toInt();
    final weekIndex = weeks.isEmpty
        ? 0
        : _weekIndex.clamp(0, weeks.length - 1).toInt();
    final monthIndex = months.isEmpty
        ? 0
        : _monthIndex.clamp(0, months.length - 1).toInt();

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _buildHeader(
                scheme,
                nights,
                weeks,
                months,
                nightIndex,
                weekIndex,
                monthIndex,
              ),
            ),
            if (_view == HealthSleepView.day)
              Padding(
                padding: const EdgeInsets.only(left: 8),
                child: _buildQualityBadge(scheme, nights[nightIndex]),
              ),
            if (widget.showViewSelector)
              Padding(
                padding: const EdgeInsets.only(left: 8),
                child: _buildViewSelector(),
              ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: widget.height,
          child: switch (_view) {
            HealthSleepView.day => _buildDayView(nights, scheme),
            HealthSleepView.week => _buildPeriodView(
              weeks,
              isWeek: true,
              bounds: bounds,
              scheme: scheme,
            ),
            HealthSleepView.month => _buildPeriodView(
              months,
              isWeek: false,
              bounds: bounds,
              scheme: scheme,
            ),
          },
        ),
      ],
    );
  }

  Widget _buildHeader(
    ColorScheme scheme,
    List<HealthSleepNight> nights,
    List<DateTime> weeks,
    List<DateTime> months,
    int nightIndex,
    int weekIndex,
    int monthIndex,
  ) {
    final titleStyle = TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w600,
      color: scheme.onSurface,
    );
    final subtitleStyle = TextStyle(
      fontSize: 12,
      color: scheme.onSurfaceVariant,
    );
    switch (_view) {
      case HealthSleepView.day:
        final night = nights[nightIndex];
        final window = _sleepWindow(night);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(DateFormat.yMMMd().format(night.date), style: titleStyle),
            if (window != null)
              Text(
                'Time asleep '
                '${_formatDuration(window.end.difference(window.start))}',
                style: subtitleStyle,
              ),
          ],
        );
      case HealthSleepView.week:
        if (weeks.isEmpty) return const SizedBox.shrink();
        final start = weeks[weekIndex];
        final end = _addDays(start, 6);
        final dateFormat = DateFormat.MMMd();
        final label = start.year == end.year
            ? '${dateFormat.format(start)} – ${dateFormat.format(end)}, '
                  '${start.year}'
            : '${dateFormat.format(start)}, ${start.year} – '
                  '${dateFormat.format(end)}, ${end.year}';
        final average = _averageDuration(_nightsInWeek(start));
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label, style: titleStyle),
            Text(
              'Avg. time asleep ${_formatDuration(average)}',
              style: subtitleStyle,
            ),
          ],
        );
      case HealthSleepView.month:
        if (months.isEmpty) return const SizedBox.shrink();
        final start = months[monthIndex];
        final average = _averageDuration(_nightsInMonth(start));
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(DateFormat.yMMMM().format(start), style: titleStyle),
            Text(
              'Avg. time asleep ${_formatDuration(average)}',
              style: subtitleStyle,
            ),
          ],
        );
    }
  }

  Widget _buildQualityBadge(ColorScheme scheme, HealthSleepNight night) {
    final score = night.qualityScore;
    if (score == null) return const SizedBox.shrink();
    final color = score >= 80
        ? const Color(0xFF2E9E5B)
        : score >= 60
        ? const Color(0xFFE08A00)
        : const Color(0xFFE5484D);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        'Quality $score%',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  Widget _buildViewSelector() {
    return SegmentedButton<HealthSleepView>(
      segments: const [
        ButtonSegment<HealthSleepView>(
          value: HealthSleepView.day,
          label: Text('D'),
        ),
        ButtonSegment<HealthSleepView>(
          value: HealthSleepView.week,
          label: Text('W'),
        ),
        ButtonSegment<HealthSleepView>(
          value: HealthSleepView.month,
          label: Text('M'),
        ),
      ],
      selected: {_view},
      onSelectionChanged: (selection) =>
          setState(() => _view = selection.first),
      showSelectedIcon: false,
      style: const ButtonStyle(
        visualDensity: VisualDensity.compact,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        padding: WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        ),
        textStyle: WidgetStatePropertyAll(
          TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Widget _buildDayView(List<HealthSleepNight> nights, ColorScheme scheme) {
    return PageView.builder(
      controller: _dayController,
      itemCount: nights.length,
      onPageChanged: (index) => setState(() => _nightIndex = index),
      itemBuilder: (context, index) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: _HealthSleepDayChart(
          key: ValueKey('health_sleep_day_$index'),
          night: nights[index],
        ),
      ),
    );
  }

  Widget _buildPeriodView(
    List<DateTime> periods, {
    required bool isWeek,
    required (double minY, double maxY) bounds,
    required ColorScheme scheme,
  }) {
    if (periods.isEmpty) {
      return Center(
        child: Text(
          widget.emptyText,
          style: TextStyle(color: scheme.onSurfaceVariant),
        ),
      );
    }
    final controller = isWeek ? _weekController : _monthController;
    return PageView.builder(
      controller: controller,
      itemCount: periods.length,
      onPageChanged: (index) {
        setState(() {
          if (isWeek) {
            _weekIndex = index;
          } else {
            _monthIndex = index;
          }
        });
      },
      itemBuilder: (context, index) {
        final start = periods[index];
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: _HealthSleepPeriodChart(
            key: ValueKey('health_sleep_${isWeek ? 'week' : 'month'}_$index'),
            periodStart: start,
            nights: isWeek ? _nightsInWeek(start) : _nightsInMonth(start),
            isWeek: isWeek,
            minY: bounds.$1,
            maxY: bounds.$2,
          ),
        );
      },
    );
  }
}

class _HealthSleepDayChart extends StatefulWidget {
  const _HealthSleepDayChart({required this.night, super.key});

  final HealthSleepNight night;

  @override
  State<_HealthSleepDayChart> createState() => _HealthSleepDayChartState();
}

class _HealthSleepDayChartState extends State<_HealthSleepDayChart> {
  int? _selectedIndex;

  Rect _stageRect(
    HealthSleepStageSpan span,
    DateTime minStart,
    double totalMinutes,
    Size size,
  ) {
    final laneHeight = size.height / 4;
    final startX =
        (_minutesBetween(minStart, span.start) / totalMinutes) * size.width;
    final endX =
        (_minutesBetween(minStart, span.end) / totalMinutes) * size.width;
    final width = math.max(endX - startX, 4.0);
    final centerY = size.height - (span.stage.lane + 0.5) * laneHeight;
    final barHeight = laneHeight * 0.6;
    return Rect.fromCenter(
      center: Offset((startX + endX) / 2, centerY),
      width: width,
      height: barHeight,
    );
  }

  void _handleTap(
    Offset position,
    List<HealthSleepStageSpan> spans,
    DateTime minStart,
    double totalMinutes,
    Size size,
  ) {
    for (var i = 0; i < spans.length; i++) {
      final rect = _stageRect(
        spans[i],
        minStart,
        totalMinutes,
        size,
      ).inflate(6);
      if (rect.contains(position)) {
        setState(() => _selectedIndex = _selectedIndex == i ? null : i);
        return;
      }
    }
    setState(() => _selectedIndex = null);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final spans = _sortedSpans(widget.night);
    final labelStyle = TextStyle(fontSize: 11, color: scheme.onSurfaceVariant);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: 46,
          child: Padding(
            padding: const EdgeInsets.only(bottom: _periodXAxisHeight),
            child: Column(
              children: [
                for (final stage in const [
                  HealthSleepStage.awake,
                  HealthSleepStage.rem,
                  HealthSleepStage.light,
                  HealthSleepStage.deep,
                ])
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: Text(
                          stage.label,
                          style: labelStyle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textScaler: TextScaler.noScaling,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        Expanded(
          child: spans.isEmpty
              ? Center(
                  child: Text(
                    'No sleep stages',
                    style: TextStyle(
                      fontSize: 12,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                )
              : Column(
                  children: [
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final size = Size(
                            constraints.maxWidth,
                            constraints.maxHeight,
                          );
                          final minStart = spans.first.start;
                          var maxEnd = spans.first.end;
                          for (final span in spans.skip(1)) {
                            if (span.end.isAfter(maxEnd)) maxEnd = span.end;
                          }
                          final totalMinutes = math.max(
                            _minutesBetween(minStart, maxEnd),
                            0.001,
                          );
                          final selected =
                              _selectedIndex != null &&
                                  _selectedIndex! < spans.length
                              ? spans[_selectedIndex!]
                              : null;
                          return GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTapDown: (details) => _handleTap(
                              details.localPosition,
                              spans,
                              minStart,
                              totalMinutes,
                              size,
                            ),
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                CustomPaint(
                                  size: size,
                                  painter: _SleepGridPainter(
                                    gridColor: scheme.outlineVariant.withValues(
                                      alpha: 0.6,
                                    ),
                                  ),
                                ),
                                CustomPaint(
                                  size: size,
                                  painter: _SleepStagePainter(
                                    spans: spans,
                                    minStart: minStart,
                                    totalMinutes: totalMinutes,
                                  ),
                                ),
                                if (selected != null)
                                  Positioned(
                                    top: 0,
                                    left:
                                        _stageRect(
                                          selected,
                                          minStart,
                                          totalMinutes,
                                          size,
                                        ).center.dx.clamp(
                                          40.0,
                                          math.max(40.0, size.width - 40),
                                        ),
                                    child: FractionalTranslation(
                                      translation: const Offset(-0.5, 0),
                                      child: _SleepTooltip(
                                        label: selected.stage.label,
                                        subLabel: _formatDuration(
                                          selected.end.difference(
                                            selected.start,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    SizedBox(
                      height: _periodXAxisHeight,
                      child: _SleepDayAxis(spans: spans, style: labelStyle),
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}

class _SleepDayAxis extends StatelessWidget {
  const _SleepDayAxis({required this.spans, required this.style});

  final List<HealthSleepStageSpan> spans;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final minStart = spans.first.start;
    var maxEnd = spans.first.end;
    for (final span in spans.skip(1)) {
      if (span.end.isAfter(maxEnd)) maxEnd = span.end;
    }
    final span = maxEnd.difference(minStart);
    final format = DateFormat('h a');
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (var i = 0; i < 5; i++)
          Text(
            format.format(
              minStart.add(
                Duration(milliseconds: (span.inMilliseconds * i / 4).round()),
              ),
            ),
            style: style,
            textScaler: TextScaler.noScaling,
          ),
      ],
    );
  }
}

class _SleepGridPainter extends CustomPainter {
  _SleepGridPainter({required this.gridColor});

  final Color gridColor;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    for (var i = 0; i < 4; i++) {
      final y = size.height - (i + 0.5) * (size.height / 4);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(_SleepGridPainter oldDelegate) =>
      gridColor != oldDelegate.gridColor;
}

class _SleepStagePainter extends CustomPainter {
  _SleepStagePainter({
    required this.spans,
    required this.minStart,
    required this.totalMinutes,
  });

  final List<HealthSleepStageSpan> spans;
  final DateTime minStart;
  final double totalMinutes;

  @override
  void paint(Canvas canvas, Size size) {
    if (spans.isEmpty) return;
    final laneHeight = size.height / 4;
    final barHeight = laneHeight * 0.6;
    const lineWidth = 2.0;
    double x(DateTime t) =>
        (_minutesBetween(minStart, t) / totalMinutes) * size.width;
    double y(HealthSleepStage stage) =>
        size.height - (stage.lane + 0.5) * laneHeight;

    for (var i = 0; i < spans.length; i++) {
      final span = spans[i];
      final startX = x(span.start);
      final endX = x(span.end);
      final centerY = y(span.stage);
      final color = span.stage.color;
      final connectingPaint = Paint()
        ..color = color.withValues(alpha: 0.7)
        ..strokeWidth = lineWidth
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;
      canvas.drawLine(
        Offset(startX, centerY),
        Offset(endX, centerY),
        connectingPaint,
      );

      if (i < spans.length - 1) {
        final next = spans[i + 1];
        final nextStartX = x(next.start);
        final nextCenterY = y(next.stage);
        final nextColor = next.stage.color.withValues(alpha: 0.7);
        if (endX < nextStartX) {
          canvas.drawLine(
            Offset(endX, centerY),
            Offset(nextStartX, centerY),
            connectingPaint,
          );
        }
        if ((nextCenterY - centerY).abs() > 1) {
          final gradientPaint = Paint()
            ..strokeWidth = lineWidth
            ..strokeCap = StrokeCap.round
            ..style = PaintingStyle.stroke
            ..shader = ui.Gradient.linear(
              Offset(nextStartX, centerY),
              Offset(nextStartX, nextCenterY),
              [color.withValues(alpha: 0.7), nextColor],
            );
          canvas.drawLine(
            Offset(nextStartX, centerY),
            Offset(nextStartX, nextCenterY),
            gradientPaint,
          );
        }
      }
    }

    for (final span in spans) {
      final startX = x(span.start);
      final endX = x(span.end);
      final width = math.max(endX - startX, 4.0);
      final centerY = y(span.stage);
      final rect = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset((startX + endX) / 2, centerY),
          width: width,
          height: barHeight,
        ),
        const Radius.circular(3),
      );
      canvas.drawRRect(rect, Paint()..color = span.stage.color);
    }
  }

  @override
  bool shouldRepaint(_SleepStagePainter oldDelegate) =>
      oldDelegate.spans != spans ||
      oldDelegate.minStart != minStart ||
      oldDelegate.totalMinutes != totalMinutes;
}

class _HealthSleepPeriodChart extends StatefulWidget {
  const _HealthSleepPeriodChart({
    required this.periodStart,
    required this.nights,
    required this.isWeek,
    required this.minY,
    required this.maxY,
    super.key,
  });

  final DateTime periodStart;
  final List<HealthSleepNight> nights;
  final bool isWeek;
  final double minY;
  final double maxY;

  @override
  State<_HealthSleepPeriodChart> createState() =>
      _HealthSleepPeriodChartState();
}

class _HealthSleepPeriodChartState extends State<_HealthSleepPeriodChart> {
  HealthSleepNight? _pinnedNight;

  int get _periodDays => widget.isWeek
      ? 7
      : DateTime(widget.periodStart.year, widget.periodStart.month + 1, 0).day;

  @override
  void didUpdateWidget(covariant _HealthSleepPeriodChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.nights != widget.nights ||
        oldWidget.periodStart != widget.periodStart) {
      _pinnedNight = null;
    }
  }

  void _handleTap(Offset position, Size size) {
    final days = _periodDays;
    for (final night in widget.nights) {
      final dayIndex = _dayOffset(night.date, widget.periodStart);
      if (dayIndex < 0 || dayIndex >= days) continue;
      final rect = _periodBarRect(
        size,
        dayIndex,
        days,
        night,
        widget.minY,
        widget.maxY,
      ).inflate(4);
      if (rect.contains(position)) {
        setState(() => _pinnedNight = _pinnedNight == night ? null : night);
        return;
      }
    }
    setState(() => _pinnedNight = null);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final labelStyle = TextStyle(fontSize: 11, color: scheme.onSurfaceVariant);
    final axisValues = _periodAxisValues(widget.minY, widget.maxY);
    final pinned = _pinnedNight;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: 46,
          child: Padding(
            padding: const EdgeInsets.only(bottom: _periodXAxisHeight),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final value in axisValues.reversed)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Text(
                      _formatClock(value),
                      style: labelStyle,
                      textScaler: TextScaler.noScaling,
                    ),
                  ),
              ],
            ),
          ),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final size = Size(constraints.maxWidth, constraints.maxHeight);
              final days = _periodDays;
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapDown: (details) => _handleTap(details.localPosition, size),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    CustomPaint(
                      size: size,
                      painter: _PeriodBarsPainter(
                        nights: widget.nights,
                        periodStart: widget.periodStart,
                        isWeek: widget.isWeek,
                        minY: widget.minY,
                        maxY: widget.maxY,
                        trackColor: scheme.surfaceContainerHighest.withValues(
                          alpha: 0.6,
                        ),
                        gridColor: scheme.outlineVariant.withValues(alpha: 0.6),
                        labelColor: scheme.onSurfaceVariant,
                      ),
                    ),
                    if (pinned != null)
                      Builder(
                        builder: (context) {
                          final dayIndex = _dayOffset(
                            pinned.date,
                            widget.periodStart,
                          );
                          if (dayIndex < 0 || dayIndex >= days) {
                            return const SizedBox.shrink();
                          }
                          final rect = _periodBarRect(
                            size,
                            dayIndex,
                            days,
                            pinned,
                            widget.minY,
                            widget.maxY,
                          );
                          final window = _sleepWindow(pinned);
                          if (window == null) return const SizedBox.shrink();
                          return Positioned(
                            top: 0,
                            left: rect.center.dx.clamp(
                              40.0,
                              math.max(40.0, size.width - 40),
                            ),
                            child: FractionalTranslation(
                              translation: const Offset(-0.5, 0),
                              child: _SleepTooltip(
                                label: DateFormat.MMMd().format(pinned.date),
                                subLabel: _formatDuration(
                                  window.end.difference(window.start),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _PeriodBarsPainter extends CustomPainter {
  _PeriodBarsPainter({
    required this.nights,
    required this.periodStart,
    required this.isWeek,
    required this.minY,
    required this.maxY,
    required this.trackColor,
    required this.gridColor,
    required this.labelColor,
  });

  final List<HealthSleepNight> nights;
  final DateTime periodStart;
  final bool isWeek;
  final double minY;
  final double maxY;
  final Color trackColor;
  final Color gridColor;
  final Color labelColor;

  @override
  void paint(Canvas canvas, Size size) {
    final plotH = _plotHeight(size.height);
    if (plotH <= 0 || size.width <= 0 || maxY <= minY) return;
    final days = isWeek
        ? 7
        : DateTime(periodStart.year, periodStart.month + 1, 0).day;
    final slotWidth = size.width / days;

    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    for (final value in _periodAxisValues(minY, maxY)) {
      final y = plotH * (1 - (value - minY) / (maxY - minY));
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final trackPaint = Paint()..color = trackColor;
    for (final night in nights) {
      final dayIndex = _dayOffset(night.date, periodStart);
      if (dayIndex < 0 || dayIndex >= days) continue;
      final rect = _periodBarRect(size, dayIndex, days, night, minY, maxY);
      if (rect.isEmpty) continue;
      final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(4));
      canvas.drawRRect(rrect, trackPaint);
      canvas.save();
      canvas.clipRRect(rrect);
      for (final span in _sortedSpans(night)) {
        final start = _sleepMinutes(span.start);
        var end = _sleepMinutes(span.end);
        if (end < start) end += 24 * 60;
        final top = plotH * (1 - (end - minY) / (maxY - minY));
        final bottom = plotH * (1 - (start - minY) / (maxY - minY));
        final segment = Rect.fromLTRB(
          rect.left,
          math.min(top, bottom),
          rect.right,
          math.max(top, bottom),
        );
        canvas.drawRect(segment, Paint()..color = span.stage.color);
      }
      canvas.restore();
    }

    final textPainter = TextPainter(textDirection: ui.TextDirection.ltr);
    if (isWeek) {
      final format = DateFormat.E();
      for (var i = 0; i < 7; i++) {
        final date = _addDays(periodStart, i);
        textPainter.text = TextSpan(
          text: format.format(date),
          style: TextStyle(color: labelColor, fontSize: 10),
        );
        textPainter.layout();
        textPainter.paint(
          canvas,
          Offset(slotWidth * (i + 0.5) - textPainter.width / 2, plotH + 6),
        );
      }
    } else {
      final ticks = <int>{
        for (var s = 0; s <= 4; s++) ((days - 1) * s / 4).round(),
      };
      for (final i in ticks) {
        final date = _addDays(periodStart, i);
        textPainter.text = TextSpan(
          text: '${date.day}',
          style: TextStyle(color: labelColor, fontSize: 10),
        );
        textPainter.layout();
        final centerX = slotWidth * (i + 0.5);
        final left = (centerX - textPainter.width / 2)
            .clamp(0.0, math.max(0.0, size.width - textPainter.width))
            .toDouble();
        textPainter.paint(canvas, Offset(left, plotH + 6));
      }
    }
  }

  @override
  bool shouldRepaint(_PeriodBarsPainter oldDelegate) =>
      oldDelegate.nights != nights ||
      oldDelegate.periodStart != periodStart ||
      oldDelegate.isWeek != isWeek ||
      oldDelegate.minY != minY ||
      oldDelegate.maxY != maxY ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.gridColor != gridColor ||
      oldDelegate.labelColor != labelColor;
}

class _SleepTooltip extends StatelessWidget {
  const _SleepTooltip({required this.label, required this.subLabel});

  final String label;
  final String subLabel;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return IgnorePointer(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: scheme.shadow.withValues(alpha: 0.2),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: scheme.onSurface,
              ),
            ),
            if (subLabel.isNotEmpty)
              Text(
                subLabel,
                style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant),
              ),
          ],
        ),
      ),
    );
  }
}
