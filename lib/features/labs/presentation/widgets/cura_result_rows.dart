// Vendored from Tarun-032/Cura (Apache License 2.0).
// Sources: lib/features/library/result_range.dart,
//          lib/features/library/document_detail_screen.dart (_ResultsCard)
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
// SemanticColor/design tokens; Material import switched to material_ui;
// Drink/Riverpod action buttons removed. Range math unchanged.
import 'package:forui/forui.dart';
import 'package:luminous/core/design/design.dart';
import 'package:material_ui/material_ui.dart';

import 'cura_document_row.dart';

/// Value vs printed range.
enum CuraRangeVerdict { low, high, inRange, unknown }

extension CuraRangeVerdictLabel on CuraRangeVerdict {
  /// Null = no badge.
  String? get label => switch (this) {
    CuraRangeVerdict.low => 'Low',
    CuraRangeVerdict.high => 'High',
    _ => null,
  };
}

/// ↑/↓ only; * and # just cast doubt.
const _directional = <String, CuraRangeVerdict>{
  '↑': CuraRangeVerdict.high,
  '↓': CuraRangeVerdict.low,
};

/// Range compare; unknown if unsure. No flag beats a wrong one.
CuraRangeVerdict curaVerdictFor(CuraDocumentResult r) {
  final computed = _compare(r);
  final marked = _directional[r.labFlag];
  if (computed == CuraRangeVerdict.unknown) {
    return marked ?? CuraRangeVerdict.unknown;
  }
  // Lab flag vs our normal — distrust.
  if (r.labFlag != null && computed == CuraRangeVerdict.inRange) {
    return CuraRangeVerdict.unknown;
  }
  if (marked != null && marked != computed) return CuraRangeVerdict.unknown;
  return computed;
}

/// Healthy band names. Serology left to [curaBandFor].
const _normalBands = {
  'nondiabetic',
  'normal',
  'optimal',
  'desirable',
  'lowrisk',
  'goodcontrol',
  'sufficient',
  'adequate',
};

/// Abnormal band names; others stay uncoloured.
const _abnormalBands = {
  'prediabetic',
  'diabetic',
  'reactive',
  'positive',
  'borderline',
  'equivocal',
  'highrisk',
  'poorcontrol',
  'unsatisfactorycontrol',
  'deficient',
  'insufficient',
};

/// Matching band name, or null if ambiguous.
({String name, bool abnormal})? curaBandFor(CuraDocumentResult r) {
  final parts = (r.range ?? '').split(';');
  if (parts.length < 2) return null;
  final measured = _parseValue(r.value);
  if (measured == null) return null;

  final hits = <String>[];
  for (final part in parts) {
    final split = part.split(':');
    if (split.length != 2) return null;
    final name = split.first.trim();
    if (name.isEmpty || !RegExp('^[A-Za-z]').hasMatch(name)) return null;
    final bounds = _parseRange(split.last, null);
    if (bounds == null) return null;
    final below = bounds.low != null && measured.number < bounds.low!;
    final above = bounds.high != null && measured.number > bounds.high!;
    if (!below && !above) hits.add(name);
  }
  if (hits.length != 1) return null;

  return (
    name: hits.single,
    abnormal: _abnormalBands.contains(_word(hits.single)),
  );
}

/// Letters only for band match.
String _word(String s) => s.toLowerCase().replaceAll(RegExp('[^a-z]'), '');

/// Healthy band's numeric bound.
String? _normalBandBound(String text) {
  for (final part in text.split(';')) {
    final split = part.split(':');
    if (split.length != 2) return null;
    if (_normalBands.contains(_word(split.first))) return split.last.trim();
  }
  return null;
}

/// Precomputed verdict string (no model math).
String? curaVerdictNote(CuraDocumentResult r) {
  final parts = <String>[?curaVerdictFor(r).label, ?curaBandFor(r)?.name];
  return parts.isEmpty ? null : parts.join(', ').toUpperCase();
}

/// Display range; healthy bound for banded intervals.
String? curaRangeText(CuraDocumentResult r) {
  final range = r.range?.trim();
  if (range == null || range.isEmpty) return null;
  if (!range.contains(':')) return range;
  return _normalBandBound(range) ?? range;
}

/// Live summary from current rows.
String? curaResultsSummary(List<CuraDocumentResult> results) {
  if (results.isEmpty) return null;
  final flagged = <String>[];
  var judged = false;
  for (final r in results) {
    final verdict = curaVerdictFor(r);
    final band = verdict == CuraRangeVerdict.unknown ? curaBandFor(r) : null;
    if (verdict != CuraRangeVerdict.unknown || band != null) judged = true;
    if (verdict == CuraRangeVerdict.low ||
        verdict == CuraRangeVerdict.high ||
        (band?.abnormal ?? false)) {
      flagged.add(r.label);
    }
  }
  final n = results.length;
  final count = '$n result${n == 1 ? '' : 's'}';
  if (!judged) return count;
  if (flagged.isEmpty) return '$count · all within the normal range';
  final names = flagged.length <= 3
      ? flagged.join(', ')
      : '${flagged.take(3).join(', ')} +${flagged.length - 3} more';
  return '$count · ${flagged.length} outside the normal range: $names';
}

/// Parsed value+unit, or null if not a plain measurement.
({double number, String? unit})? curaResultNumber(CuraDocumentResult r) {
  final measured = _parseValue(r.value);
  if (measured == null) return null;
  return (number: measured.number, unit: r.unit ?? measured.unit);
}

/// Parsed range bounds (same as [curaVerdictFor]).
({double? low, double? high})? curaRangeBounds(CuraDocumentResult r) =>
    _parseRange(r.range, curaResultNumber(r)?.unit);

/// Canonical unit; null matches anything.
String? curaCanonicalUnit(String? u) => u == null ? null : _canonUnit(u);

CuraRangeVerdict _compare(CuraDocumentResult r) {
  final measured = _parseValue(r.value);
  if (measured == null) return CuraRangeVerdict.unknown;
  final bounds = _parseRange(r.range, r.unit ?? measured.unit);
  if (bounds == null) return CuraRangeVerdict.unknown;
  // Boundary equality stays in-range.
  final low = bounds.low;
  if (low != null && measured.number < low) {
    return CuraRangeVerdict.low;
  }
  final high = bounds.high;
  if (high != null && measured.number > high) {
    return CuraRangeVerdict.high;
  }
  return CuraRangeVerdict.inRange;
}

({double number, String? unit})? _parseValue(String raw) {
  final text = raw.trim();
  // Censored (<x / >x) — skip.
  if (text.isEmpty || text.startsWith('<') || text.startsWith('>')) return null;
  final match = RegExp(r'^(\d[\d,]*(?:\.\d+)?)\s*(.*)$').firstMatch(text);
  if (match == null) return null;
  final numberText = match.group(1);
  if (numberText == null) return null;
  final number = double.tryParse(numberText.replaceAll(',', ''));
  if (number == null) return null;
  final tail = match.group(2)?.trim() ?? '';
  // Trailing non-unit → not a value.
  if (tail.isNotEmpty && !_looksLikeUnit(tail)) return null;
  return (number: number, unit: tail.isEmpty ? null : tail);
}

({double? low, double? high})? _parseRange(String? raw, String? rowUnit) {
  var text = raw?.trim() ?? '';
  if (text.isEmpty) return null;
  // Use healthy band only; refuse sex/branch ranges.
  if (text.contains(':')) {
    final bound = _normalBandBound(text);
    if (bound == null) return null;
    text = bound;
  }
  if (text.contains(';') || text.contains(':')) return null;
  // Leading '-' is a separator.
  if (text.startsWith('-')) return null;
  text = text.replaceAll(RegExp('[–—]'), '-');

  final split = _splitTrailingUnit(text);
  if (_unitsDisagree(split.unit, rowUnit)) return null;
  text = split.rest.replaceAll(RegExp(r'\bto\b', caseSensitive: false), '-');
  // Letters left → not a plain range.
  if (RegExp('[a-zA-Z]').hasMatch(text)) return null;

  final nums = RegExp(r'\d+(?:\.\d+)?').allMatches(text).toList();
  if (nums.isEmpty || nums.length > 2) return null;
  if (nums.length == 2) {
    if (!text.substring(nums[0].end, nums[1].start).contains('-')) return null;
    final low = double.parse(nums[0][0]!);
    final high = double.parse(nums[1][0]!);
    return low > high ? null : (low: low, high: high);
  }
  final bound = double.parse(nums.single[0]!);
  if (text.contains('<') || text.contains('≤')) return (low: null, high: bound);
  if (text.contains('>') || text.contains('≥')) return (low: bound, high: null);
  return null; // a lone number is not a range
}

({String rest, String? unit}) _splitTrailingUnit(String text) {
  final nums = RegExp(r'\d+(?:\.\d+)?').allMatches(text).toList();
  if (nums.isEmpty) return (rest: text, unit: null);
  final tail = text.substring(nums.last.end).trim();
  if (tail.isEmpty) return (rest: text, unit: null);
  return (rest: text.substring(0, nums.last.end), unit: tail);
}

/// True if both units set and differ.
bool _unitsDisagree(String? a, String? b) =>
    a != null && b != null && _canonUnit(a) != _canonUnit(b);

/// Fold lab spellings of one unit (not real conversions).
const _sameUnit = {
  'gmdl': 'gdl',
  'gmsdl': 'gdl',
  'gm%': 'gdl',
  'g%': 'gdl',
  'mgsdl': 'mgdl',
  'mg%': 'mgdl',
  'ul': 'iul',
  'unitsl': 'iul',
  'uiuml': 'µiuml',
};

String _canonUnit(String u) {
  final stripped = u.toLowerCase().replaceAll(RegExp(r'[^a-z0-9%µ]'), '');
  return _sameUnit[stripped] ?? stripped;
}

bool _looksLikeUnit(String s) =>
    s.length <= 14 &&
    RegExp(r'^[%A-Za-zµ°0-9]+(?:[/.^-][%A-Za-zµ°0-9]+)*$').hasMatch(s) &&
    RegExp('[A-Za-zµ%]').hasMatch(s);

/// One structured result row: label left, value + range verdict right.
class CuraResultRow extends StatelessWidget {
  const CuraResultRow({
    super.key,
    required this.result,
    this.showRange = true,
    this.checkValueLabel = 'Check value',
  });

  final CuraDocumentResult result;

  /// Show the range / verdict line under the value.
  final bool showRange;

  /// Shown when the value is empty and needs manual review.
  final String checkValueLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.colors;
    final typography = context.theme.typography;
    final neutral = SemanticColor.neutral.solid(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 13),
      child: Row(
        children: [
          // Flex both sides so long ranges wrap.
          Expanded(
            flex: 3,
            child: Text(
              result.label,
              style: typography.body.sm.copyWith(color: neutral),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  result.needsReview ? checkValueLabel : result.valueWithUnit,
                  textAlign: TextAlign.end,
                  style: typography.body.sm.copyWith(
                    color: colors.foreground,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (showRange) CuraVerdictLine(result: result),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Range line; Low/High when sure.
class CuraVerdictLine extends StatelessWidget {
  const CuraVerdictLine({super.key, required this.result});

  final CuraDocumentResult result;

  @override
  Widget build(BuildContext context) {
    final typography = context.theme.typography;
    final neutral = SemanticColor.neutral.solid(context);
    final destructive = SemanticColor.destructive.solid(context);
    final style = typography.body.xs.copyWith(
      color: neutral.withValues(alpha: 0.72),
      fontSize: 11.5,
    );
    final verdict = curaVerdictFor(result).label;
    final band = curaBandFor(result);
    // Band name beats long interval.
    final String? flagged;
    final String? plain;
    if (verdict != null) {
      flagged = verdict;
      plain = band?.name ?? curaRangeText(result);
    } else if (band != null) {
      // No bounds → band is the verdict.
      flagged = band.abnormal ? band.name : null;
      plain = band.abnormal ? null : band.name;
    } else {
      flagged = null;
      plain = curaRangeText(result);
    }
    if (flagged == null && plain == null) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Text.rich(
        TextSpan(
          children: [
            if (flagged != null)
              TextSpan(
                text: plain == null ? flagged : '$flagged · ',
                style: style.copyWith(
                  color: destructive,
                  fontWeight: FontWeight.w600,
                ),
              ),
            if (plain != null) TextSpan(text: plain),
          ],
        ),
        textAlign: TextAlign.end,
        style: style,
      ),
    );
  }
}

/// Structured results card for one document (label/value rows + optional note).
class CuraResultRows extends StatelessWidget {
  const CuraResultRows({
    super.key,
    required this.results,
    this.sectionLabel = 'Results',
    this.note,
    this.showRangeDetails = true,
    this.checkValueLabel = 'Check value',
  });

  final List<CuraDocumentResult> results;

  /// Heading above the rows; pass null to hide it.
  final String? sectionLabel;

  /// Footnote under the rows (e.g. the report's results note).
  final String? note;

  /// Hide range/verdict details for receipt-like documents.
  final bool showRangeDetails;

  final String checkValueLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.colors;
    final typography = context.theme.typography;

    return Container(
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.border),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 12),
          if (sectionLabel != null)
            Text(
              sectionLabel!,
              style: typography.body.md.copyWith(
                color: colors.foreground,
                fontWeight: FontWeight.w700,
              ),
            ),
          const SizedBox(height: 4),
          for (var i = 0; i < results.length; i++) ...[
            if (i > 0)
              Divider(height: 1, color: colors.border.withValues(alpha: 0.6)),
            CuraResultRow(
              result: results[i],
              showRange: showRangeDetails,
              checkValueLabel: checkValueLabel,
            ),
          ],
          if (note case final noteText? when noteText.trim().isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              noteText,
              style: typography.body.xs.copyWith(color: colors.mutedForeground),
            ),
            const SizedBox(height: 14),
          ] else
            const SizedBox(height: 8),
        ],
      ),
    );
  }
}
