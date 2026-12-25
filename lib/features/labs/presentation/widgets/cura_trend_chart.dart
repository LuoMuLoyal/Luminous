// Vendored from Tarun-032/Cura (Apache License 2.0).
// Sources: lib/features/trends/trend_chart.dart,
//          lib/features/trends/trend_card.dart,
//          lib/features/trends/trend_series.dart,
//          plus the alias-group table from lib/features/ai/query_router.dart
// Commit: b417455 (https://github.com/Tarun-032/Cura/commit/b417455)
// Copyright 2026 Tarun-032
//
// NOTICE (retained per Apache-2.0 section 4(d)):
//   Cura
//   Copyright 2026 Tarun-032
//
//   This product includes software developed at
//   https://github.com/Tarun-032/Cura
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//     http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.
//
// Adapted for Luminous: static AppColors replaced with Luminous
// SemanticColor/design tokens; Material import switched to material_ui; the
// heavy ai/query_router import is removed and only the small synonym table
// needed by trend grouping is inlined here. Chart math is unchanged.
import 'dart:math' as math;

import 'package:forui/forui.dart';
import 'package:luminous/core/design/design.dart';
import 'package:material_ui/material_ui.dart';

import 'cura_document_row.dart';
import 'cura_result_rows.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Alias groups (inlined from lib/features/ai/query_router.dart)
// ─────────────────────────────────────────────────────────────────────────────

/// Synonym groups for the same measure.
const _aliasGroups = <List<String>>[
  ['hemoglobin', 'haemoglobin', 'hb', 'hgb'],
  ['hba1c', 'a1c', 'glycated'],
  ['glucose', 'blood sugar', 'sugar', 'fasting glucose', 'fbs'],
  ['white blood cell', 'white blood cells', 'wbc', 'leukocyte'],
  ['red blood cell', 'red blood cells', 'rbc'],
  ['platelet', 'platelets'],
  ['total cholesterol', 'cholesterol'],
  ['ldl'],
  ['hdl'],
  ['triglyceride', 'triglycerides'],
  ['creatinine'],
  ['urea', 'bun'],
  ['uric acid'],
  ['tsh', 'thyroid'],
  ['vitamin d', 'vit d', '25-hydroxy'],
  ['vitamin b12', 'b12'],
  // Liver function panel.
  ['alkaline phosphatase', 'alkaline phosphate', 'alk phos', 'alp'],
  ['bilirubin'],
  ['sgpt', 'alt'],
  ['sgot', 'ast'],
  ['total protein', 'total proteins'],
  ['albumin'],
  ['globulin'],
  ['a/g ratio', 'ag ratio'],
  // Kidney / electrolytes.
  ['potassium'],
  ['sodium'],
  ['chloride'],
  ['calcium'],
  ['esr'],
  // Red cell indices and the differential.
  ['hematocrit', 'haematocrit', 'pcv', 'packed cell volume'],
  ['mcv'],
  ['mchc'],
  ['mch'],
  ['rdw'],
  ['neutrophil'],
  ['lymphocyte'],
  ['eosinophil'],
  ['monocyte'],
  ['basophil'],
  // Rest of the liver panel.
  ['ggt', 'gamma gt', 'gamma glutamyl'],
  ['ldh', 'lactate dehydrogenase'],
  // Iron studies.
  ['ferritin'],
  ['tibc', 'total iron binding'],
  ['iron'],
  // Thyroid, beyond TSH.
  ['ft3', 'free t3'],
  ['ft4', 'free t4'],
  ['t3', 'triiodothyronine'],
  ['t4', 'thyroxine'],
  // Lipids, beyond the three above.
  ['vldl'],
  ['non-hdl', 'non hdl'],
  // Kidney, beyond creatinine.
  ['egfr', 'gfr'],
  ['microalbumin'],
  ['phosphorus', 'phosphate'],
  ['magnesium'],
  ['amylase'],
  ['lipase'],
  ['crp', 'c reactive protein', 'c-reactive'],
  ['psa', 'prostate specific'],
  ['insulin'],
  ['homocysteine'],
  ['inr', 'prothrombin'],
  // Own measure (not haemoglobin).
  ['hbsag', 'hbs ag', 'hepatitis b surface'],
  ['blood pressure'],
  ['heart rate', 'pulse'],
  ['dose', 'dosage'],
  ['frequency'],
  ['duration'],
];

/// Drop dots so "S.G.P.T" matches "SGPT".
String _dedot(String s) => s.replaceAll('.', '');

/// Public alias-group lookup (e.g. trends).
int curaAliasGroupOf(String label) => _groupOf(label.toLowerCase());

/// Stable canonical name for a group.
String curaAliasGroupName(int group) => _aliasGroups[group].first;

/// Alias-group index, or -1.
int _groupOf(String labelLower) => _bestGroup(_dedot(labelLower));

/// Alias start index in [dq], or -1.
int _aliasAt(String dq, String alias) =>
    RegExp('\\b${RegExp.escape(alias)}').firstMatch(dq)?.start ?? -1;

/// Earliest alias group; longest alias wins ties.
int _bestGroup(String dedotted) {
  var best = -1;
  var bestAt = 1 << 30;
  var bestLen = 0;
  for (var i = 0; i < _aliasGroups.length; i++) {
    for (final t in _aliasGroups[i]) {
      final at = _aliasAt(dedotted, t);
      if (at < 0) continue;
      if (at < bestAt || (at == bestAt && t.length > bestLen)) {
        best = i;
        bestAt = at;
        bestLen = t.length;
      }
    }
  }
  return best;
}

// ─────────────────────────────────────────────────────────────────────────────
// Trend series models
// ─────────────────────────────────────────────────────────────────────────────

/// One reading from one report.
class CuraTrendPoint {
  const CuraTrendPoint({
    required this.date,
    required this.value,
    required this.unit,
    required this.result,
    required this.documentId,
  });

  final DateTime date;
  final double value;
  final String? unit;

  /// Source row (for verdict).
  final CuraDocumentResult result;
  final String documentId;

  String get dateLabel => curaShortDate(date);
}

/// One measure across reports (oldest first).
class CuraTrendSeries {
  const CuraTrendSeries({
    required this.key,
    required this.label,
    required this.unit,
    required this.points,
  });

  /// Stable measure key (survives wording changes).
  final String key;

  /// Latest report's wording.
  final String label;
  final String? unit;
  final List<CuraTrendPoint> points;

  CuraTrendPoint get latest => points.last;

  /// Latest reading out of range / abnormal band.
  bool get flagged {
    final verdict = curaVerdictFor(latest.result);
    return verdict == CuraRangeVerdict.low ||
        verdict == CuraRangeVerdict.high ||
        (curaBandFor(latest.result)?.abnormal ?? false);
  }

  /// Latest − previous.
  double get delta => latest.value - points[points.length - 2].value;
}

/// Mentioned once; not chartable yet.
class CuraTrendMeasure {
  const CuraTrendMeasure({required this.key, required this.label});

  final String key;
  final String label;
}

/// Scan result: charted, other, pending.
class CuraTrendScan {
  const CuraTrendScan({
    required this.series,
    required this.others,
    required this.pending,
  });

  /// Shortlist + pinned.
  final List<CuraTrendSeries> series;

  /// Chartable but not shortlisted/pinned.
  final List<CuraTrendSeries> others;

  /// Read once so far (newest first).
  final List<CuraTrendMeasure> pending;

  bool get isEmpty => series.isEmpty && others.isEmpty && pending.isEmpty;
}

/// Default charted measures (headline markers only).
const curaShortlist = {
  'hemoglobin',
  'platelet',
  'bilirubin',
  'sgpt',
  'hba1c',
  'glucose',
  'crp',
};

/// Charted series only.
List<CuraTrendSeries> curaBuildTrends(
  List<CuraDocument> docs, {
  Set<String> pinned = const {},
}) => curaScanTrends(docs, pinned: pinned).series;

/// Full scan of measures in [docs].
CuraTrendScan curaScanTrends(
  List<CuraDocument> docs, {
  Set<String> pinned = const {},
}) {
  // Skip bills and prescriptions.
  final sources = [
    for (final d in docs)
      if (d.type != CuraDocumentType.receipt &&
          d.type != CuraDocumentType.prescription)
        d,
  ]..sort((a, b) => a.date.compareTo(b.date));

  final grouped = <String, List<CuraTrendPoint>>{};
  for (final d in sources) {
    for (final r in d.results) {
      if (r.needsReview) continue;
      final measured = curaResultNumber(r);
      if (measured == null) continue;
      final group = curaAliasGroupOf(r.label);
      // Skip dose/frequency/duration rows.
      if (_dosageGroups.contains(group)) continue;
      final points = grouped.putIfAbsent(_keyFor(r.label, group), () => []);
      // One reading per measure per report.
      if (points.isNotEmpty && points.last.documentId == d.id) continue;
      points.add(
        CuraTrendPoint(
          date: d.date,
          value: measured.number,
          unit: measured.unit,
          result: r,
          documentId: d.id,
        ),
      );
    }
  }

  final series = <CuraTrendSeries>[];
  final others = <CuraTrendSeries>[];
  final pending = <({CuraTrendMeasure measure, DateTime date})>[];
  for (final entry in grouped.entries) {
    final points = entry.value;
    // Newest sets unit; drop mismatches.
    final unit = curaCanonicalUnit(points.last.unit);
    final kept = [
      for (final p in points)
        if (unit == null ||
            curaCanonicalUnit(p.unit) == null ||
            curaCanonicalUnit(p.unit) == unit)
          p,
    ];
    if (kept.length < 2) {
      pending.add((
        measure: CuraTrendMeasure(
          key: entry.key,
          label: points.last.result.label,
        ),
        date: points.last.date,
      ));
      continue;
    }
    final built = CuraTrendSeries(
      key: entry.key,
      label: kept.last.result.label,
      unit: kept.last.unit,
      points: kept,
    );
    // Shortlist by base measure; skip fractions.
    final wanted =
        pinned.contains(entry.key) ||
        (curaShortlist.contains(_base(entry.key)) && !_isFraction(entry.key));
    (wanted ? series : others).add(built);
  }

  // Flagged → more points → newest.
  int rank(CuraTrendSeries a, CuraTrendSeries b) {
    if (a.flagged != b.flagged) return a.flagged ? -1 : 1;
    if (a.points.length != b.points.length) {
      return b.points.length.compareTo(a.points.length);
    }
    return b.latest.date.compareTo(a.latest.date);
  }

  series.sort(rank);
  others.sort(rank);
  pending.sort((a, b) => b.date.compareTo(a.date));
  return CuraTrendScan(
    series: series,
    others: others,
    pending: [for (final p in pending) p.measure],
  );
}

/// Key without qualifiers.
String _base(String key) => key.split(':').first;

/// Direct/indirect fraction key.
bool _isFraction(String key) =>
    key.contains('direct') || key.contains('indirect');

/// "A, B and N more".
String curaNamesFrom(List<String> labels, {int cap = 3}) {
  if (labels.length == 1) return labels.single;
  if (labels.length <= cap) {
    return '${labels.take(labels.length - 1).join(', ')} and ${labels.last}';
  }
  return '${labels.take(cap).join(', ')} and ${labels.length - cap} more';
}

/// Dosage alias groups (by name, not index).
final _dosageGroups = {
  curaAliasGroupOf('dose'),
  curaAliasGroupOf('frequency'),
  curaAliasGroupOf('duration'),
};

/// Qualifiers that split one measure into separate charts.
const _qualifierWords = <String, List<String>>{
  'direct': ['direct'],
  'indirect': ['indirect'],
  'free': ['free'],
  'fasting': ['fasting', 'fbs'],
  'postprandial': ['post prandial', 'postprandial', 'pp', 'ppbs', 'ppbg'],
  'random': ['random'],
  'absolute': ['absolute'],
  'corrected': ['corrected'],
  'average': ['average'],
  'estimated': ['estimated'],
  'urine': ['urine', 'urinary'],
};

/// Qualifiers named in [text] (e.g. "fasting"), in key order.
List<String> curaQualifiersIn(String text) {
  final lower = text.toLowerCase();
  return [
    for (final entry in _qualifierWords.entries)
      if (entry.value.any((w) => RegExp('\\b$w\\b').hasMatch(lower))) entry.key,
  ];
}

/// Alias group + qualifiers (or raw label).
String _keyFor(String label, int group) {
  final lower = label.toLowerCase();
  final base = group >= 0
      ? curaAliasGroupName(group)
      : lower.replaceAll(RegExp('[^a-z0-9]'), '');
  final marks = curaQualifiersIn(lower);
  return marks.isEmpty ? base : '$base:${marks.join(',')}';
}

// ─────────────────────────────────────────────────────────────────────────────
// Trend chart + card
// ─────────────────────────────────────────────────────────────────────────────

/// Evenly spaced points (not time-scaled); dates under each.
class CuraTrendChart extends StatelessWidget {
  const CuraTrendChart({super.key, required this.series, this.compact = false});

  final CuraTrendSeries series;

  /// Home sparkline: shape only.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.colors;
    final typography = context.theme.typography;
    final neutral = SemanticColor.neutral.solid(context);
    return SizedBox(
      height: compact ? 22 : 138,
      child: CustomPaint(
        size: Size.infinite,
        painter: _CuraTrendPainter(
          series,
          compact,
          accent: SemanticColor.primary.solid(context),
          mint: SemanticColor.success.solid(context),
          surface: colors.card,
          destructive: SemanticColor.destructive.solid(context),
          bandFill: SemanticColor.success.muted(context),
          bandLabel: SemanticColor.success.solid(context),
          faint: neutral.withValues(alpha: 0.72),
          labelStyle: typography.body.xs.copyWith(color: colors.foreground),
        ),
      ),
    );
  }
}

class _CuraTrendPainter extends CustomPainter {
  _CuraTrendPainter(
    this.series,
    this.compact, {
    required this.accent,
    required this.mint,
    required this.surface,
    required this.destructive,
    required this.bandFill,
    required this.bandLabel,
    required this.faint,
    required this.labelStyle,
  });

  final CuraTrendSeries series;
  final bool compact;
  final Color accent;
  final Color mint;
  final Color surface;
  final Color destructive;
  final Color bandFill;
  final Color bandLabel;
  final Color faint;
  final TextStyle labelStyle;

  /// Space for two-line date labels.
  static const _labelBand = 34.0;

  @override
  void paint(Canvas canvas, Size size) {
    final points = series.points;
    final inset = compact ? 4.0 : 6.0;
    final plot = Rect.fromLTWH(
      inset,
      inset,
      size.width - inset * 2,
      size.height - inset - (compact ? inset : _labelBand),
    );
    // Normal band when range parses.
    final band = compact ? null : curaRangeBounds(series.latest.result);

    var lo = points.map((p) => p.value).reduce(math.min);
    var hi = points.map((p) => p.value).reduce(math.max);
    final low = band?.low;
    final high = band?.high;
    if (low != null) lo = math.min(lo, low);
    if (high != null) hi = math.max(hi, high);
    final pad = (hi - lo) * 0.18;
    lo -= pad == 0 ? math.max(hi.abs() * 0.1, 1) : pad;
    hi += pad == 0 ? math.max(hi.abs() * 0.1, 1) : pad;

    // Always ≥2 points.
    final step = plot.width / (points.length - 1);
    double y(double v) => plot.bottom - (v - lo) / (hi - lo) * plot.height;
    double x(int i) => plot.left + step * i;

    if (band != null && (band.low != null || band.high != null)) {
      final top = band.high == null ? plot.top : y(band.high!);
      final bottom = band.low == null ? plot.bottom : y(band.low!);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(plot.left, top, plot.right, bottom),
          const Radius.circular(6),
        ),
        Paint()..color = bandFill,
      );
      // Label the band.
      if (bottom - top >= 16) {
        final tag = _text('normal', 10.5, bandLabel);
        tag.paint(
          canvas,
          Offset(plot.left + 7, (top + bottom) / 2 - tag.height / 2),
        );
      }
    }

    final line = Path()..moveTo(x(0), y(points.first.value));
    for (var i = 1; i < points.length; i++) {
      line.lineTo(x(i), y(points[i].value));
    }
    canvas.drawPath(
      line,
      Paint()
        ..color = accent
        ..strokeWidth = compact ? 1.6 : 2
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    // Ends always labelled; middles if they fit.
    final everyLabel = step >= 50;

    for (var i = 0; i < points.length; i++) {
      final p = points[i];
      final verdict = curaVerdictFor(p.result);
      final flagged =
          verdict == CuraRangeVerdict.low ||
          verdict == CuraRangeVerdict.high ||
          (curaBandFor(p.result)?.abnormal ?? false);
      final centre = Offset(x(i), y(p.value));
      // Sparkline: end point only.
      if (compact && i != points.length - 1) continue;
      canvas.drawCircle(centre, compact ? 3.5 : 4.5, Paint()..color = surface);
      canvas.drawCircle(
        centre,
        compact ? 2.5 : 3.5,
        Paint()..color = flagged ? destructive : mint,
      );
      if (!compact && (everyLabel || i == 0 || i == points.length - 1)) {
        _label(canvas, p, x(i), plot.bottom + 5, plot);
      }
    }
  }

  TextPainter _text(String text, double size, Color color) => TextPainter(
    text: TextSpan(
      text: text,
      style: labelStyle.copyWith(fontSize: size, height: 1.25, color: color),
    ),
    textAlign: TextAlign.center,
    textDirection: TextDirection.ltr,
  )..layout();

  void _label(
    Canvas canvas,
    CuraTrendPoint p,
    double cx,
    double top,
    Rect plot,
  ) {
    final painter = _text('${p.dateLabel}\n${p.date.year}', 11.5, faint);
    final left = (cx - painter.width / 2).clamp(
      plot.left - 6,
      math.max(plot.left - 6, plot.right + 6 - painter.width),
    );
    painter.paint(canvas, Offset(left.toDouble(), top));
  }

  @override
  bool shouldRepaint(_CuraTrendPainter old) =>
      old.series != series ||
      old.compact != compact ||
      old.accent != accent ||
      old.mint != mint ||
      old.surface != surface ||
      old.destructive != destructive ||
      old.bandFill != bandFill ||
      old.bandLabel != bandLabel ||
      old.faint != faint;
}

/// Shared trends text size (a step above list rows).
const kCuraTrendTextSize = 16.5;

/// Meta under the value.
const kCuraTrendMetaSize = 13.5;

/// One measure card; tap opens its readings.
class CuraTrendCard extends StatelessWidget {
  const CuraTrendCard({
    super.key,
    required this.series,
    this.onTap,
    this.readingsSuffix,
  });

  final CuraTrendSeries series;

  /// Called when the card is tapped (e.g. to open its readings).
  final VoidCallback? onTap;

  /// Optional override for the "N readings" meta prefix, e.g. a localised word.
  final String Function(int count)? readingsSuffix;

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.colors;
    final typography = context.theme.typography;
    final neutral = SemanticColor.neutral.solid(context);
    final destructive = SemanticColor.destructive.solid(context);
    final latest = series.latest;
    final verdict = curaVerdictFor(latest.result).label;
    final range = curaRangeText(latest.result);
    final readingsLabel =
        readingsSuffix?.call(series.points.length) ??
        '${series.points.length} readings';

    return Material(
      color: colors.card,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: colors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      series.label,
                      style: typography.body.md.copyWith(
                        fontSize: kCuraTrendTextSize,
                        color: colors.foreground,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    latest.result.valueWithUnit,
                    // Same size, medium weight.
                    style: typography.body.md.copyWith(
                      fontSize: kCuraTrendTextSize,
                      fontWeight: FontWeight.w600,
                      color: verdict == null ? colors.foreground : destructive,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                [
                  readingsLabel,
                  ?verdict,
                  if (range != null) 'normal $range',
                ].join(' · '),
                style: typography.body.xs.copyWith(
                  fontSize: kCuraTrendMetaSize,
                  color: neutral.withValues(alpha: 0.72),
                ),
              ),
              const SizedBox(height: 8),
              CuraTrendChart(series: series),
            ],
          ),
        ),
      ),
    );
  }
}
