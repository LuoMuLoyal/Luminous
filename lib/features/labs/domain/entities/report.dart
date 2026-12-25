/// Lab result flag resolved by the backend from the result value/range.
enum LabResultFlag { low, normal, high, unknown }

/// One structured result inside a lab report.
class LabResult {
  const LabResult({
    required this.id,
    required this.name,
    required this.flag,
    required this.position,
    this.value,
    this.text,
    this.unit,
    this.low,
    this.high,
    this.rangeText,
  });

  final String id;
  final String name;
  final double? value;
  final String? text;
  final String? unit;
  final double? low;
  final double? high;
  final String? rangeText;
  final LabResultFlag flag;
  final int position;
}

/// Timeline summary of a lab report (`GET /labs` item).
class LabReportSummary {
  const LabReportSummary({
    required this.id,
    required this.title,
    required this.occurredAt,
    required this.resultCount,
    required this.createdAt,
    required this.updatedAt,
    this.type,
    this.lab,
    this.source,
  });

  final String id;
  final String title;
  final String? type;
  final String? lab;
  final DateTime occurredAt;
  final String? source;
  final int resultCount;
  final DateTime createdAt;
  final DateTime updatedAt;
}

/// Full lab report, including ordered results.
class LabReport {
  const LabReport({
    required this.id,
    required this.title,
    required this.occurredAt,
    required this.results,
    required this.createdAt,
    required this.updatedAt,
    this.type,
    this.lab,
    this.note,
    this.source,
  });

  final String id;
  final String title;
  final String? type;
  final String? lab;
  final DateTime occurredAt;
  final String? note;
  final String? source;
  final List<LabResult> results;
  final DateTime createdAt;
  final DateTime updatedAt;
}

class LabReportListData {
  const LabReportListData({required this.items, required this.total});

  final List<LabReportSummary> items;
  final int total;
}

/// One numeric result in a cross-report trend series.
class LabTrendPoint {
  const LabTrendPoint({
    required this.reportId,
    required this.occurredAt,
    required this.value,
    required this.flag,
    this.low,
    this.high,
    this.rangeText,
    this.delta,
    this.deltaPct,
  });

  final String reportId;
  final DateTime occurredAt;
  final double value;
  final LabResultFlag flag;
  final double? low;
  final double? high;
  final String? rangeText;
  final double? delta;
  final double? deltaPct;
}

/// Trend series for one lab marker name.
class LabTrendSeries {
  const LabTrendSeries({required this.name, required this.points, this.unit});

  final String name;
  final String? unit;
  final List<LabTrendPoint> points;
}

class LabTrendData {
  const LabTrendData({required this.series, required this.total});

  final List<LabTrendSeries> series;
  final int total;
}

class LabResultInput {
  const LabResultInput({
    required this.name,
    this.value,
    this.text,
    this.unit,
    this.low,
    this.high,
    this.rangeText,
    this.flag,
    this.position,
  });

  final String name;
  final double? value;
  final String? text;
  final String? unit;
  final double? low;
  final double? high;
  final String? rangeText;
  final LabResultFlag? flag;
  final int? position;
}

class CreateLabInput {
  const CreateLabInput({
    required this.title,
    required this.occurredAt,
    this.type,
    this.lab,
    this.note,
    this.source,
    this.results,
  });

  final String title;
  final DateTime occurredAt;
  final String? type;
  final String? lab;
  final String? note;
  final String? source;
  final List<LabResultInput>? results;
}

/// Full replacement payload for `PATCH /labs/:id`.
///
/// Results replace the report's result list atomically; nullable report and
/// result fields are sent explicitly so clearing them clears the stored value.
class UpdateLabInput {
  const UpdateLabInput({
    required this.title,
    required this.occurredAt,
    required this.results,
    required this.source,
    this.type,
    this.lab,
    this.note,
  });

  final String title;
  final String? type;
  final String? lab;
  final DateTime occurredAt;
  final String? note;
  final String? source;
  final List<LabResultInput> results;
}
