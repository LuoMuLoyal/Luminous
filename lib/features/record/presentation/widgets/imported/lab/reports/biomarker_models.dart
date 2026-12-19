// Vendored from mandarnilange/health_tracker_reports (MIT License).
// Sources: lib/domain/entities/biomarker.dart,
//          lib/domain/entities/biomarker_comparison.dart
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
// Adapted for Luminous: Equatable dependency dropped in favour of plain
// value equality; no behavioural changes.
library;

import 'vital_models.dart';

/// Represents a biomarker (lab test parameter) with its value and range.
class Biomarker {
  const Biomarker({
    required this.id,
    required this.name,
    required this.value,
    required this.unit,
    required this.referenceRange,
    required this.measuredAt,
  });

  /// Unique identifier for this biomarker measurement.
  final String id;

  /// Name of the biomarker (e.g. "Hemoglobin", "Glucose").
  final String name;

  /// Measured value of the biomarker.
  final double value;

  /// Unit of measurement (e.g. "g/dL", "mg/dL", "mmol/L").
  final String unit;

  /// Reference range (normal range) for this biomarker.
  final ReferenceRange referenceRange;

  /// Date and time when this biomarker was measured.
  final DateTime measuredAt;

  /// Whether this biomarker's value is outside the reference range.
  bool get isOutOfRange => referenceRange.isOutOfRange(value);

  /// Status of this biomarker relative to its reference range.
  BiomarkerStatus get status {
    if (value < referenceRange.min) {
      return BiomarkerStatus.low;
    } else if (value > referenceRange.max) {
      return BiomarkerStatus.high;
    } else {
      return BiomarkerStatus.normal;
    }
  }

  /// Copy with replaced fields.
  Biomarker copyWith({
    String? id,
    String? name,
    double? value,
    String? unit,
    ReferenceRange? referenceRange,
    DateTime? measuredAt,
  }) {
    return Biomarker(
      id: id ?? this.id,
      name: name ?? this.name,
      value: value ?? this.value,
      unit: unit ?? this.unit,
      referenceRange: referenceRange ?? this.referenceRange,
      measuredAt: measuredAt ?? this.measuredAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Biomarker &&
          id == other.id &&
          name == other.name &&
          value == other.value &&
          unit == other.unit &&
          referenceRange == other.referenceRange &&
          measuredAt == other.measuredAt;

  @override
  int get hashCode =>
      Object.hash(id, name, value, unit, referenceRange, measuredAt);
}

/// Status of a biomarker value relative to its reference range.
enum BiomarkerStatus {
  /// Value is below the minimum of the reference range.
  low,

  /// Value is within the reference range.
  normal,

  /// Value is above the maximum of the reference range.
  high,
}

/// Overall trend direction for a biomarker across multiple reports.
enum TrendDirection {
  /// Biomarker values are consistently increasing over time.
  increasing,

  /// Biomarker values are consistently decreasing over time.
  decreasing,

  /// Biomarker values remain relatively stable.
  stable,

  /// Biomarker values show no clear pattern (up and down).
  fluctuating,

  /// Not enough data points to determine a trend (less than 2 points).
  insufficient,
}

/// A single data point in a biomarker comparison across multiple reports.
class ComparisonDataPoint {
  const ComparisonDataPoint({
    required this.reportId,
    required this.reportDate,
    required this.value,
    required this.unit,
    required this.status,
    required this.deltaFromPrevious,
    required this.percentageChangeFromPrevious,
  });

  /// ID of the report this data point came from.
  final String reportId;

  /// Date of the report.
  final DateTime reportDate;

  /// Measured value of the biomarker.
  final double value;

  /// Unit of measurement (e.g. "g/dL", "mg/dL", "mmol/L").
  final String unit;

  /// Status of this biomarker value relative to its reference range.
  final BiomarkerStatus status;

  /// Difference from the previous report's value (null for first report).
  final double? deltaFromPrevious;

  /// Percentage change from the previous report's value (null for first).
  final double? percentageChangeFromPrevious;

  /// Copy with replaced fields.
  ComparisonDataPoint copyWith({
    String? reportId,
    DateTime? reportDate,
    double? value,
    String? unit,
    BiomarkerStatus? status,
    double? deltaFromPrevious,
    double? percentageChangeFromPrevious,
  }) {
    return ComparisonDataPoint(
      reportId: reportId ?? this.reportId,
      reportDate: reportDate ?? this.reportDate,
      value: value ?? this.value,
      unit: unit ?? this.unit,
      status: status ?? this.status,
      deltaFromPrevious: deltaFromPrevious ?? this.deltaFromPrevious,
      percentageChangeFromPrevious:
          percentageChangeFromPrevious ?? this.percentageChangeFromPrevious,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ComparisonDataPoint &&
          reportId == other.reportId &&
          reportDate == other.reportDate &&
          value == other.value &&
          unit == other.unit &&
          status == other.status &&
          deltaFromPrevious == other.deltaFromPrevious &&
          percentageChangeFromPrevious == other.percentageChangeFromPrevious;

  @override
  int get hashCode => Object.hash(
    reportId,
    reportDate,
    value,
    unit,
    status,
    deltaFromPrevious,
    percentageChangeFromPrevious,
  );
}

/// Comparison of a specific biomarker across multiple reports.
class BiomarkerComparison {
  const BiomarkerComparison({
    required this.biomarkerName,
    required this.comparisons,
    required this.overallTrend,
  });

  /// Name of the biomarker being compared (normalized name).
  final String biomarkerName;

  /// Comparison data points, sorted chronologically by report date.
  final List<ComparisonDataPoint> comparisons;

  /// Overall trend direction across all data points.
  final TrendDirection overallTrend;

  /// Copy with replaced fields.
  BiomarkerComparison copyWith({
    String? biomarkerName,
    List<ComparisonDataPoint>? comparisons,
    TrendDirection? overallTrend,
  }) {
    return BiomarkerComparison(
      biomarkerName: biomarkerName ?? this.biomarkerName,
      comparisons: comparisons ?? this.comparisons,
      overallTrend: overallTrend ?? this.overallTrend,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BiomarkerComparison &&
          biomarkerName == other.biomarkerName &&
          comparisons == other.comparisons &&
          overallTrend == other.overallTrend;

  @override
  int get hashCode => Object.hash(biomarkerName, comparisons, overallTrend);
}
