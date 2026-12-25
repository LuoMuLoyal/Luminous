// Vendored from mandarnilange/health_tracker_reports (MIT License).
// Source: lib/presentation/pages/trends/widgets/comparison_table.dart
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
// Adapted for Luminous: Material import switched to material_ui; static
// Material colors replaced with Luminous SemanticColor tokens; table labels
// are overridable props for localisation. Layout and delta math unchanged.
import 'package:forui/forui.dart';
import 'package:intl/intl.dart';
import 'package:luminous/core/design/design.dart';
import 'package:material_ui/material_ui.dart';

import 'reports/biomarker_models.dart';

/// Widget that displays a comparison table for biomarker values across
/// multiple reports.
class ComparisonTable extends StatelessWidget {
  const ComparisonTable({
    super.key,
    required this.comparison,
    this.reportLabel = 'Report',
    this.valueLabel = 'Value',
    this.changeLabel = 'Change',
    this.statusLabel = 'Status',
    this.normalLabel = 'Normal',
    this.highLabel = 'High',
    this.lowLabel = 'Low',
    this.dateFormat,
  });

  final BiomarkerComparison comparison;

  final String reportLabel;
  final String valueLabel;
  final String changeLabel;
  final String statusLabel;
  final String normalLabel;
  final String highLabel;
  final String lowLabel;

  /// Overrides the default `MMM dd, yyyy` report header format.
  final DateFormat? dateFormat;

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.colors;
    final typography = context.theme.typography;
    final format = dateFormat ?? DateFormat('MMM dd, yyyy');

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        headingRowColor: WidgetStateProperty.all(colors.secondary),
        columns: [
          DataColumn(
            label: Text(
              reportLabel,
              style: typography.body.xs.copyWith(
                fontWeight: FontWeight.bold,
                color: colors.foreground,
              ),
            ),
          ),
          ...comparison.comparisons.map((dataPoint) {
            return DataColumn(
              label: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    format.format(dataPoint.reportDate),
                    style: typography.body.xs.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colors.foreground,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    dataPoint.reportId,
                    style: typography.body.xs3.copyWith(
                      color: colors.mutedForeground,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
        rows: [
          // Value row.
          DataRow(
            cells: [
              DataCell(
                Text(
                  valueLabel,
                  style: typography.body.xs.copyWith(
                    fontWeight: FontWeight.w500,
                    color: colors.foreground,
                  ),
                ),
              ),
              ...comparison.comparisons.map((dataPoint) {
                final color = _statusColor(context, dataPoint.status);
                return DataCell(
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.1),
                      border: Border.all(color: color.withValues(alpha: 0.3)),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      '${dataPoint.value} ${dataPoint.unit}',
                      style: typography.body.xs.copyWith(
                        fontWeight: FontWeight.w600,
                        color: color,
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
          // Change row.
          DataRow(
            cells: [
              DataCell(
                Text(
                  changeLabel,
                  style: typography.body.xs.copyWith(
                    fontWeight: FontWeight.w500,
                    color: colors.foreground,
                  ),
                ),
              ),
              ...comparison.comparisons.map((dataPoint) {
                if (dataPoint.deltaFromPrevious == null) {
                  return DataCell(
                    Text('-', style: TextStyle(color: colors.mutedForeground)),
                  );
                }

                final delta = dataPoint.deltaFromPrevious!;
                final percentage = dataPoint.percentageChangeFromPrevious ?? 0;
                final isIncrease = delta > 0;
                final deltaColor = isIncrease
                    ? SemanticColor.destructive.solid(context)
                    : SemanticColor.success.solid(context);

                return DataCell(
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isIncrease ? Icons.arrow_upward : Icons.arrow_downward,
                        size: 16,
                        color: deltaColor,
                      ),
                      const SizedBox(width: 4),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${delta.abs().toStringAsFixed(1)} '
                            '${dataPoint.unit}',
                            style: typography.body.xs.copyWith(
                              fontWeight: FontWeight.w600,
                              color: deltaColor,
                            ),
                          ),
                          Text(
                            '(${percentage.abs().toStringAsFixed(1)}%)',
                            style: typography.body.xs3.copyWith(
                              fontSize: 11,
                              color: colors.mutedForeground,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
          // Status row.
          DataRow(
            cells: [
              DataCell(
                Text(
                  statusLabel,
                  style: typography.body.xs.copyWith(
                    fontWeight: FontWeight.w500,
                    color: colors.foreground,
                  ),
                ),
              ),
              ...comparison.comparisons.map((dataPoint) {
                return DataCell(
                  Chip(
                    label: Text(
                      _statusText(dataPoint.status),
                      style: const TextStyle(fontSize: 12),
                    ),
                    backgroundColor: _statusColor(
                      context,
                      dataPoint.status,
                    ).withValues(alpha: 0.2),
                    side: BorderSide.none,
                    padding: EdgeInsets.zero,
                    labelPadding: const EdgeInsets.symmetric(horizontal: 8),
                    visualDensity: VisualDensity.compact,
                  ),
                );
              }),
            ],
          ),
        ],
      ),
    );
  }

  String _statusText(BiomarkerStatus status) {
    return switch (status) {
      BiomarkerStatus.normal => normalLabel,
      BiomarkerStatus.high => highLabel,
      BiomarkerStatus.low => lowLabel,
    };
  }
}

Color _statusColor(BuildContext context, BiomarkerStatus status) {
  switch (status) {
    case BiomarkerStatus.normal:
      return SemanticColor.success.solid(context);
    case BiomarkerStatus.high:
      return SemanticColor.destructive.solid(context);
    case BiomarkerStatus.low:
      return SemanticColor.warning.solid(context);
  }
}
