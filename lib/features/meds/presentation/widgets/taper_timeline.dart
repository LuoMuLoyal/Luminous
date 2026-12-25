// Vendored from DevMostafaHegazy/medication-tracker (MIT License).
// Source: lib/features/medications/widgets/taper_timeline.dart
// Commit: 9e8c23d
// (https://github.com/DevMostafaHegazy/medication-tracker/commit/9e8c23d)
// Copyright (c) 2026 Mostafa Hegazy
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
// Adapted for Luminous: cupertino_ui/l10n/AppColors coupling removed; accent,
// labels, locale and "now" are explicit props; LightGlass ported with host
// tokens; Material import switched to material_ui; StaggeredEntrance dropped
// so the timeline renders deterministically. Phase math is unchanged.
import 'package:forui/forui.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:luminous/core/design/design.dart';
import 'package:material_ui/material_ui.dart';

import 'common/light_glass.dart';
import 'taper/medication.dart';
import 'taper/taper_phase_resolver.dart';

export 'taper/accent_palette.dart';
export 'taper/medication.dart';
export 'taper/taper_phase_resolver.dart';

/// Vertical visual timeline of a medication's taper phases.
class TaperTimeline extends StatelessWidget {
  const TaperTimeline({
    super.key,
    required this.medication,
    this.accent,
    this.now,
    this.currentLabel = 'Current phase',
    this.pastLabel = 'Completed phase',
    this.upcomingLabel = 'Upcoming phase',
    this.ongoingDescription = 'Ongoing',
    this.locale,
  });

  final Medication medication;

  /// Optional tint accent for the current phase; defaults to the theme primary.
  final Color? accent;

  /// Injectable "today" for deterministic tests; defaults to `DateTime.now()`.
  final DateTime? now;

  final String currentLabel;
  final String pastLabel;
  final String upcomingLabel;
  final String ongoingDescription;

  /// Locale for date formatting; defaults to the ambient locale.
  final String? locale;

  @override
  Widget build(BuildContext context) {
    final resolvedLocale =
        locale ?? Localizations.localeOf(context).languageCode;
    final activeColor = SemanticColor.primary.solid(context);
    final neutral = SemanticColor.neutral.solid(context);
    final phases = TaperPhaseResolver.timeline(medication);
    final today = now ?? DateTime.now();
    final current = TaperPhaseResolver.phaseAt(medication, today);
    final currentIndex = current?.index ?? -1;
    final pastCount = phases
        .where(
          (DatedPhase phase) =>
              phase.endExclusive != null &&
              !LocalDate.dayOnlyLocal(
                phase.endExclusive!,
              ).isAfter(LocalDate.dayOnlyLocal(today)),
        )
        .length;
    final pendingBar = neutral.withValues(alpha: 0.14);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            for (int index = 0; index < phases.length; index++) ...<Widget>[
              if (index > 0) const SizedBox(width: 4),
              Expanded(
                child: Container(
                  height: 4,
                  decoration: BoxDecoration(
                    color: index < pastCount
                        ? neutral.withValues(alpha: 0.32)
                        : index == currentIndex
                        ? activeColor
                        : pendingBar,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 16),
        for (int index = 0; index < phases.length; index++)
          _TaperPhaseRow(
            phase: phases[index],
            isLast: index == phases.length - 1,
            isCurrent: current?.index == phases[index].index,
            isPast:
                phases[index].endExclusive != null &&
                !LocalDate.dayOnlyLocal(
                  phases[index].endExclusive!,
                ).isAfter(LocalDate.dayOnlyLocal(today)),
            locale: resolvedLocale,
            accent: accent,
            activeColor: activeColor,
            currentLabel: currentLabel,
            pastLabel: pastLabel,
            upcomingLabel: upcomingLabel,
            ongoingDescription: ongoingDescription,
          ),
      ],
    );
  }
}

class _TaperPhaseRow extends StatelessWidget {
  const _TaperPhaseRow({
    required this.phase,
    required this.isLast,
    required this.isCurrent,
    required this.isPast,
    required this.locale,
    required this.accent,
    required this.activeColor,
    required this.currentLabel,
    required this.pastLabel,
    required this.upcomingLabel,
    required this.ongoingDescription,
  });

  final DatedPhase phase;
  final bool isLast;
  final bool isCurrent;
  final bool isPast;
  final String locale;
  final Color? accent;
  final Color activeColor;
  final String currentLabel;
  final String pastLabel;
  final String upcomingLabel;
  final String ongoingDescription;

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.colors;
    final typography = context.theme.typography;
    final formatter = DateFormat('yMMMd', locale);
    final dateRange = phase.endExclusive == null
        ? formatter.format(phase.start)
        : '${formatter.format(phase.start)} — '
              '${formatter.format(phase.lastDay!)}';
    final status = isCurrent
        ? currentLabel
        : isPast
        ? pastLabel
        : upcomingLabel;
    final foreground = SemanticColor.primary.foreground(context);
    final tint = accent ?? activeColor;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SizedBox(
            width: 34,
            child: Column(
              children: <Widget>[
                LightGlass(
                  width: 28,
                  height: 28,
                  borderRadius: const BorderRadius.all(Radius.circular(99)),
                  fill: isCurrent
                      ? activeColor
                      : isPast
                      ? colors.secondary
                      : colors.card,
                  child: Center(
                    child: Icon(
                      isPast ? Icons.check : Icons.medication_outlined,
                      size: 13,
                      color: isCurrent ? foreground : colors.mutedForeground,
                    ),
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 1,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      color: colors.border,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: LightGlass(
              borderRadius: const BorderRadius.all(Radius.circular(20)),
              margin: const EdgeInsetsDirectional.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              tint: isCurrent ? tint : null,
              tintStrength: isCurrent ? 0.18 : 0.08,
              fill: isPast ? colors.secondary : null,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          _isolateLtr(
                            '${_formatDose(phase.phase.dose)} '
                            '${phase.phase.unit}',
                          ),
                          textDirection: TextDirection.ltr,
                          style: typography.body.sm.copyWith(
                            color: colors.foreground,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        status,
                        style: typography.body.xs2.copyWith(
                          color: isCurrent
                              ? colors.foreground
                              : colors.mutedForeground,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    dateRange,
                    style: typography.body.xs.copyWith(
                      color: colors.mutedForeground,
                    ),
                  ),
                  if (phase.phase.durationDays == null) ...<Widget>[
                    const SizedBox(height: 2),
                    Text(
                      ongoingDescription,
                      style: typography.body.xs2.copyWith(
                        color: colors.mutedForeground,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  static String _isolateLtr(String value) => '\u2066$value\u2069';

  static String _formatDose(double dose) {
    return dose == dose.roundToDouble()
        ? dose.toInt().toString()
        : dose.toStringAsFixed(1);
  }
}
