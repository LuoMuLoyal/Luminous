// Vendored from mandarnilange/health_tracker_reports (MIT License).
// Source: lib/presentation/widgets/biomarker_card.dart
// Commit: 146409e
// (https://github.com/mandarnilange/health_tracker_reports/commit/146409e)
// Copyright (c) 2025 Mandar Nilange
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
// Adapted for Luminous: Riverpod/GoRouter navigation removed; the card is pure
// presentation driven by [biomarker] and an optional [onTap]. Static Material
// colors replaced with Luminous SemanticColor/Forui tokens and the Material
// import switched to material_ui.
import 'package:forui/forui.dart';
import 'package:luminous/core/design/design.dart';
import 'package:material_ui/material_ui.dart';

import 'reports/biomarker_models.dart';

/// A reusable widget for displaying a biomarker with color-coded status.
///
/// Shows the biomarker name, value, unit, reference range and status badge.
/// Navigation is delegated to [onTap] so the card stays host-agnostic.
class BiomarkerCard extends StatelessWidget {
  const BiomarkerCard({
    super.key,
    required this.biomarker,
    this.onTap,
    this.actionHint = 'Tap to view trends',
  });

  final Biomarker biomarker;

  /// Called when the card is tapped; null disables the tap target.
  final VoidCallback? onTap;

  /// Hint shown at the bottom of the card; pass null to hide it.
  final String? actionHint;

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.colors;
    final typography = context.theme.typography;
    final status = biomarker.status;
    final tone = _toneFor(status);
    final neutral = SemanticColor.neutral.solid(context);
    final statusText = _statusText(status);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Material(
        color: colors.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: tone.border(context), width: 1.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [colors.card, tone.subtle(context)],
              ),
            ),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Biomarker name and status badge.
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        biomarker.name,
                        style: typography.body.md.copyWith(
                          fontWeight: FontWeight.w600,
                          color: colors.foreground,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: tone.solid(context),
                        borderRadius: BorderRadius.circular(6),
                        boxShadow: [
                          BoxShadow(
                            color: tone.solid(context).withValues(alpha: 0.3),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Text(
                        statusText,
                        style: typography.body.xs3.copyWith(
                          color: tone.foreground(context),
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                // Value and unit.
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      biomarker.value.toStringAsFixed(1),
                      style: typography.display.sm.copyWith(
                        fontWeight: FontWeight.bold,
                        color: tone.solid(context),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      biomarker.unit,
                      style: typography.body.sm.copyWith(
                        color: neutral,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                // Reference range.
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: colors.secondary,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.straighten, size: 14, color: neutral),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          '${biomarker.referenceRange.min.toStringAsFixed(1)}'
                          ' - '
                          '${biomarker.referenceRange.max.toStringAsFixed(1)}'
                          ' ${biomarker.unit}',
                          style: typography.body.xs.copyWith(
                            color: colors.foreground,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (actionHint != null) ...[
                  const SizedBox(height: 8),
                  // Tap hint.
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Icon(
                        Icons.trending_up,
                        size: 14,
                        color: neutral.withValues(alpha: 0.8),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        actionHint!,
                        style: typography.body.xs.copyWith(
                          color: neutral.withValues(alpha: 0.8),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

SemanticColor _toneFor(BiomarkerStatus status) {
  switch (status) {
    case BiomarkerStatus.normal:
      return SemanticColor.success;
    case BiomarkerStatus.high:
      return SemanticColor.destructive;
    case BiomarkerStatus.low:
      return SemanticColor.warning;
  }
}

String _statusText(BiomarkerStatus status) {
  switch (status) {
    case BiomarkerStatus.normal:
      return 'Normal';
    case BiomarkerStatus.high:
      return 'High';
    case BiomarkerStatus.low:
      return 'Low';
  }
}
