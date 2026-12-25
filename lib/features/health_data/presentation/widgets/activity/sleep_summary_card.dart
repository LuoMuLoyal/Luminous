// Vendored from Parthmagdum/FITNS (MIT License).
// Source: lib/features/sleep/sleep_card.dart (SleepCard + sleep formatting)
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
// Adapted for Luminous: ConsumerWidget/provider/database coupling removed;
// nights, today, auto-tracking state, callbacks and localized label/duration
// formatters are explicit props. The bottom sheet and platform usage-access
// code were dropped, leaving pure presentation. Stars/gradient design is
// unchanged.
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// One night's sleep as the summary card needs it.
class SleepNight {
  const SleepNight({
    required this.sleptAt,
    required this.wokeAt,
    this.quality,
    this.auto = false,
  });

  final DateTime sleptAt;
  final DateTime wokeAt;

  /// Optional quality score (1–5 in the source app).
  final int? quality;

  /// True when the night was tracked automatically.
  final bool auto;

  Duration get duration => wokeAt.difference(sleptAt);
}

/// `7 h 30 m` (or `8 h` on the hour).
String formatSleepDuration(Duration d) {
  final h = d.inHours;
  final m = d.inMinutes % 60;
  return m == 0 ? '$h h' : '$h h ${m.toString().padLeft(2, '0')} m';
}

/// Last night's sleep and the week's average on a night-sky card, with
/// whether automatic tracking is on — and a button to turn it on if not.
///
/// Pure presentation: supply [nights] (any window containing last night and
/// the past week), the current [today], and callbacks for logging / enabling
/// automatic tracking.
class SleepSummaryCard extends StatelessWidget {
  const SleepSummaryCard({
    super.key,
    required this.nights,
    this.today,
    this.onLogTap,
    this.autoTrackEnabled = false,
    this.autoTrackWorks,
    this.onEnableAutoTrack,
    this.title = 'Sleep',
    this.emptyTitle = 'How did you sleep?',
    this.logLabel = 'Log',
    this.autoBadge = 'Auto',
    this.lastNightLabel = 'Last night',
    this.emptyHint = 'Log last night to see your sleep over time',
    this.averageSuffix = 'average this week',
    this.durationFormatter,
    this.averageFormatter,
    this.autoTrackingLabel =
        'Tracks itself: lock your phone at bedtime, unlock it when you wake.',
    this.enableAutoTrackingLabel = 'Track sleep automatically',
  });

  /// Recent nights (last night + previous week at minimum).
  final List<SleepNight> nights;

  /// Reference "today" (injectable for tests); defaults to `DateTime.now()`.
  final DateTime? today;

  /// Invoked when the card or its "Log" button is tapped.
  final VoidCallback? onLogTap;

  /// Whether automatic sleep tracking is enabled in settings.
  final bool autoTrackEnabled;

  /// Whether the platform supports automatic tracking.
  ///
  /// `null` hides the auto-tracking footer; `true` shows the "tracks itself"
  /// note; `false` shows the enable button.
  final bool? autoTrackWorks;

  /// Invoked when the "Track sleep automatically" button is tapped.
  final VoidCallback? onEnableAutoTrack;

  final String title;
  final String emptyTitle;
  final String logLabel;
  final String autoBadge;
  final String lastNightLabel;
  final String emptyHint;
  final String averageSuffix;

  /// Optional localized duration formatter; defaults to [formatSleepDuration].
  final String Function(Duration duration)? durationFormatter;

  /// Optional localized week-average line builder; when null the card joins
  /// the formatted average with [averageSuffix].
  final String Function(Duration average)? averageFormatter;

  final String autoTrackingLabel;
  final String enableAutoTrackingLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final todayDate = today ?? DateTime.now();
    final day = DateTime(todayDate.year, todayDate.month, todayDate.day);
    SleepNight? lastNight;
    for (final night in nights) {
      if (_isSameDay(night.wokeAt, day)) {
        lastNight = night;
        break;
      }
    }
    final week = [
      for (final night in nights)
        if (!night.wokeAt.isBefore(day.subtract(const Duration(days: 6))))
          night,
    ];
    final average = week.isEmpty
        ? null
        : Duration(
            minutes:
                week.fold<int>(
                  0,
                  (sum, night) => sum + night.duration.inMinutes,
                ) ~/
                week.length,
          );
    final formatDuration = durationFormatter ?? formatSleepDuration;
    const white = Color(0xFFFFFFFF);
    final soft = white.withValues(alpha: 0.72);
    final radius = BorderRadius.circular(20);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1E1B4B), Color(0xFF312E81), Color(0xFF4C1D95)],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF312E81).withValues(alpha: 0.35),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onLogTap,
          child: Stack(
            children: [
              // A few stars.
              for (final (x, y, r) in const [
                (0.62, 0.18, 1.6),
                (0.74, 0.42, 1.1),
                (0.86, 0.14, 2.0),
                (0.92, 0.55, 1.2),
                (0.55, 0.62, 0.9),
              ])
                Positioned.fill(
                  child: Align(
                    alignment: Alignment(x * 2 - 1, y * 2 - 1),
                    child: SizedBox(
                      width: r * 2,
                      height: r * 2,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: white.withValues(alpha: 0.7),
                        ),
                      ),
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.nightlight_round, color: white),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            title,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: white,
                            ),
                          ),
                        ),
                        if (lastNight?.auto ?? false)
                          _Pill(text: autoBadge, color: white),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                lastNight == null
                                    ? emptyTitle
                                    : formatDuration(lastNight.duration),
                                style:
                                    (lastNight == null
                                            ? theme.textTheme.titleLarge
                                            : theme.textTheme.headlineMedium)
                                        ?.copyWith(
                                          color: white,
                                          fontWeight: FontWeight.w800,
                                        ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                [
                                  if (lastNight != null)
                                    '$lastNightLabel · '
                                        '${DateFormat('h:mm a').format(lastNight.sleptAt)}'
                                        ' – '
                                        '${DateFormat('h:mm a').format(lastNight.wokeAt)}',
                                  if (average != null)
                                    averageFormatter?.call(average) ??
                                        '${formatDuration(average)} $averageSuffix',
                                  if (lastNight == null && average == null)
                                    emptyHint,
                                ].join('\n'),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: soft,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (lastNight == null)
                          FilledButton.tonal(
                            style: FilledButton.styleFrom(
                              backgroundColor: white.withValues(alpha: 0.18),
                              foregroundColor: white,
                              minimumSize: const Size(64, 40),
                            ),
                            onPressed: onLogTap,
                            child: Text(logLabel),
                          ),
                      ],
                    ),
                    if (autoTrackEnabled && autoTrackWorks != null) ...[
                      const SizedBox(height: 12),
                      if (autoTrackWorks!)
                        Row(
                          key: const Key('sleep-tracking-on'),
                          children: [
                            Icon(Icons.auto_awesome, size: 16, color: soft),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                autoTrackingLabel,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: soft,
                                ),
                              ),
                            ),
                          ],
                        )
                      else
                        OutlinedButton.icon(
                          key: const Key('sleep-tracking-turn-on'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: white,
                            side: BorderSide(
                              color: white.withValues(alpha: 0.5),
                            ),
                            minimumSize: const Size(64, 40),
                          ),
                          onPressed: onEnableAutoTrack,
                          icon: const Icon(Icons.auto_awesome, size: 18),
                          label: Text(enableAutoTrackingLabel),
                        ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

bool _isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

class _Pill extends StatelessWidget {
  const _Pill({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.16),
      borderRadius: BorderRadius.circular(999),
    ),
    child: Text(
      text,
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
        color: color,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}
