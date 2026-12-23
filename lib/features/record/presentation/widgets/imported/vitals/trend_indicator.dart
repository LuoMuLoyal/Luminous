// Vendored from mandarnilange/health_tracker_reports (MIT License).
// Source: lib/presentation/widgets/trend_indicator.dart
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
// Adapted for Luminous: TrendAnalysis replaced with TrendDirection +
// percentageChange props, static Material colors replaced with host tokens and
// Lucide icons; direction is conveyed by icon and signed text rather than color
// alone, and the row carries an accessibility label.
import 'package:forui/forui.dart';
import 'package:luminous/core/design/design.dart';
import 'package:material_ui/material_ui.dart';

import '../lab/reports/biomarker_models.dart';

/// Compact inline indicator for a percentage change with a direction arrow.
class TrendIndicator extends StatelessWidget {
  const TrendIndicator({
    super.key,
    required this.direction,
    required this.percentageChange,
    this.semanticsLabel,
  });

  final TrendDirection direction;
  final double percentageChange;

  /// Optional screen-reader label; defaults to the visible signed percentage.
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final neutral = SemanticColor.neutral.solid(context);
    final icon = switch (direction) {
      TrendDirection.increasing => FLucideIcons.arrowUp,
      TrendDirection.decreasing => FLucideIcons.arrowDown,
      TrendDirection.stable ||
      TrendDirection.fluctuating ||
      TrendDirection.insufficient => FLucideIcons.arrowRight,
    };
    final percentageText = _formatPercentage();
    final label = semanticsLabel ?? percentageText;

    return Semantics(
      label: label,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: neutral, size: 16),
          const SizedBox(width: 4),
          Text(
            percentageText,
            style: context.theme.typography.body.xs.copyWith(
              color: neutral,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  String _formatPercentage() {
    final formatted = percentageChange.abs().toStringAsFixed(1);
    if (percentageChange > 0) return '+$formatted%';
    if (percentageChange < 0) return '-$formatted%';
    return '$formatted%';
  }
}
