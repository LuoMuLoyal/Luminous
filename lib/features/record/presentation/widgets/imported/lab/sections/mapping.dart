import 'package:luminous/features/record/domain/entities/extensions/lab_report.dart';
import 'package:luminous/features/record/presentation/widgets/imported/lab/cura_document_row.dart';
import 'package:luminous/features/record/presentation/widgets/imported/lab/cura_trend_chart.dart';
import 'package:luminous/features/record/presentation/widgets/imported/lab/reports/biomarker_models.dart';
import 'package:luminous/features/record/presentation/widgets/imported/lab/reports/vital_models.dart';

/// Trims a double's trailing `.0` for display in vendored string-based rows.
String formatLabNumber(double value) {
  final fixed = value.toStringAsFixed(value == value.roundToDouble() ? 0 : 2);
  return fixed.replaceFirst(RegExp(r'\.?0+$'), '');
}

String? _labFlagGlyph(LabResultFlag flag) => switch (flag) {
  LabResultFlag.low => '↓',
  LabResultFlag.high => '↑',
  LabResultFlag.normal || LabResultFlag.unknown => null,
};

String? _rangeText({
  double? low,
  double? high,
  String? rangeText,
}) {
  final raw = rangeText?.trim();
  if (raw != null && raw.isNotEmpty) return raw;
  if (low != null && high != null) {
    return '${formatLabNumber(low)}–${formatLabNumber(high)}';
  }
  return null;
}

CuraDocumentResult curaResultFromLab(LabResult result) {
  final text = result.text?.trim();
  final value = result.value != null
      ? formatLabNumber(result.value!)
      : (text ?? '');
  return CuraDocumentResult(
    result.name,
    value,
    unit: result.unit,
    range: _rangeText(
      low: result.low,
      high: result.high,
      rangeText: result.rangeText,
    ),
    labFlag: _labFlagGlyph(result.flag),
  );
}

CuraDocument curaDocumentFromSummary(LabReportSummary summary) {
  return CuraDocument(
    id: summary.id,
    title: summary.title,
    type: _documentType(summary.type),
    date: summary.occurredAt,
    tags: [if (summary.lab != null) summary.lab!],
  );
}

CuraDocumentType _documentType(String? raw) {
  return switch (raw?.trim().toLowerCase()) {
    'lab' || 'lab_report' || 'laboratory' => CuraDocumentType.lab,
    'prescription' => CuraDocumentType.prescription,
    'receipt' => CuraDocumentType.receipt,
    'discharge' => CuraDocumentType.discharge,
    'imaging' => CuraDocumentType.imaging,
    'visit' => CuraDocumentType.visit,
    _ => CuraDocumentType.lab,
  };
}

CuraTrendSeries? curaTrendFromLab(LabTrendSeries series) {
  if (series.points.length < 2) return null;
  final points = <CuraTrendPoint>[];
  for (final point in series.points) {
    final range = _rangeText(
      low: point.low,
      high: point.high,
      rangeText: point.rangeText,
    );
    final result = CuraDocumentResult(
      series.name,
      formatLabNumber(point.value),
      unit: series.unit,
      range: range,
      labFlag: _labFlagGlyph(point.flag),
    );
    points.add(
      CuraTrendPoint(
        date: point.occurredAt,
        value: point.value,
        unit: series.unit,
        result: result,
        documentId: point.reportId,
      ),
    );
  }
  return CuraTrendSeries(
    key: series.name,
    label: series.name,
    unit: series.unit,
    points: points,
  );
}

Biomarker? biomarkerFromTrend(LabTrendSeries series) {
  if (series.points.isEmpty) return null;
  final latest = series.points.last;
  final low = latest.low;
  final high = latest.high;
  if (low == null || high == null || low > high) return null;
  return Biomarker(
    id: '${series.name}:${latest.reportId}',
    name: series.name,
    value: latest.value,
    unit: series.unit ?? '',
    referenceRange: ReferenceRange(min: low, max: high),
    measuredAt: latest.occurredAt,
  );
}

BiomarkerComparison? comparisonFromTrend(LabTrendSeries series) {
  if (series.points.length < 2) return null;
  final points = series.points;
  final comparisons = <ComparisonDataPoint>[];
  for (var i = 0; i < points.length; i++) {
    final point = points[i];
    comparisons.add(
      ComparisonDataPoint(
        reportId: point.reportId,
        reportDate: point.occurredAt,
        value: point.value,
        unit: series.unit ?? '',
        status: switch (point.flag) {
          LabResultFlag.low => BiomarkerStatus.low,
          LabResultFlag.high => BiomarkerStatus.high,
          LabResultFlag.normal || LabResultFlag.unknown =>
            BiomarkerStatus.normal,
        },
        deltaFromPrevious: point.delta,
        percentageChangeFromPrevious: point.deltaPct,
      ),
    );
  }
  final first = points.first.value;
  final last = points.last.value;
  final TrendDirection overall;
  if (points.length < 2) {
    overall = TrendDirection.insufficient;
  } else if ((last - first).abs() < 1e-9) {
    overall = TrendDirection.stable;
  } else if (last > first) {
    overall = TrendDirection.increasing;
  } else {
    overall = TrendDirection.decreasing;
  }
  return BiomarkerComparison(
    biomarkerName: series.name,
    comparisons: comparisons,
    overallTrend: overall,
  );
}

({VitalType type, List<VitalMeasurement> measurements, List<DateTime> dates})?
vitalTrendFromLab(LabTrendSeries series) {
  if (series.points.length < 2) return null;
  final type = _vitalTypeFor(series.name);
  if (type == null) return null;
  final measurements = <VitalMeasurement>[];
  final dates = <DateTime>[];
  for (final point in series.points) {
    final status = switch (point.flag) {
      LabResultFlag.normal => VitalStatus.normal,
      LabResultFlag.low || LabResultFlag.high => VitalStatus.warning,
      LabResultFlag.unknown => VitalStatus.normal,
    };
    measurements.add(
      VitalMeasurement(
        id: '${series.name}:${point.reportId}',
        type: type,
        value: point.value,
        unit: series.unit ?? '',
        status: status,
        referenceRange: point.low != null && point.high != null
            ? ReferenceRange(min: point.low!, max: point.high!)
            : null,
      ),
    );
    dates.add(point.occurredAt);
  }
  return (type: type, measurements: measurements, dates: dates);
}

VitalType? _vitalTypeFor(String name) {
  final lower = name.toLowerCase();
  if (lower.contains('systolic')) return VitalType.bloodPressureSystolic;
  if (lower.contains('diastolic')) return VitalType.bloodPressureDiastolic;
  if (lower.contains('heart') || lower.contains('pulse')) {
    return VitalType.heartRate;
  }
  if (lower.contains('oxygen') ||
      lower.contains('spo2') ||
      lower.contains('saturation')) {
    return VitalType.oxygenSaturation;
  }
  if (lower.contains('temperature') || lower.contains('temp')) {
    return VitalType.bodyTemperature;
  }
  if (lower.contains('weight')) return VitalType.weight;
  if (lower.contains('glucose') || lower.contains('sugar')) {
    return VitalType.bloodGlucose;
  }
  return null;
}
