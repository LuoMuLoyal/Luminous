//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lucent_api/src/model/admin_analysis_refresh_ready_data_analysis_metrics.dart';
import 'package:lucent_api/src/model/admin_analysis_refresh_ready_data_analysis_bullets.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_analysis_refresh_ready_data_analysis.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminAnalysisRefreshReadyDataAnalysis {
  /// Returns a new [AdminAnalysisRefreshReadyDataAnalysis] instance.
  AdminAnalysisRefreshReadyDataAnalysis({
    required this.date,

    required this.generatedAt,

    this.sourceVersion,

    required this.summary,

    required this.bullets,

    required this.actionLabel,

    required this.action,

    required this.confidenceNote,

    required this.briefingGenerated,

    this.metrics,
  });

  @JsonKey(name: r'date', required: true, includeIfNull: false)
  final String date;

  @JsonKey(name: r'generatedAt', required: true, includeIfNull: false)
  final String generatedAt;

  @JsonKey(name: r'sourceVersion', required: false, includeIfNull: false)
  final num? sourceVersion;

  @JsonKey(name: r'summary', required: true, includeIfNull: false)
  final String summary;

  @JsonKey(name: r'bullets', required: true, includeIfNull: false)
  final List<AdminAnalysisRefreshReadyDataAnalysisBullets> bullets;

  @JsonKey(name: r'actionLabel', required: true, includeIfNull: false)
  final String actionLabel;

  @JsonKey(name: r'action', required: true, includeIfNull: false)
  final String action;

  @JsonKey(name: r'confidenceNote', required: true, includeIfNull: false)
  final String confidenceNote;

  @JsonKey(name: r'briefingGenerated', required: true, includeIfNull: false)
  final bool briefingGenerated;

  @JsonKey(name: r'metrics', required: false, includeIfNull: false)
  final List<AdminAnalysisRefreshReadyDataAnalysisMetrics>? metrics;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminAnalysisRefreshReadyDataAnalysis &&
          other.date == date &&
          other.generatedAt == generatedAt &&
          other.sourceVersion == sourceVersion &&
          other.summary == summary &&
          other.bullets == bullets &&
          other.actionLabel == actionLabel &&
          other.action == action &&
          other.confidenceNote == confidenceNote &&
          other.briefingGenerated == briefingGenerated &&
          other.metrics == metrics;

  @override
  int get hashCode =>
      date.hashCode +
      generatedAt.hashCode +
      sourceVersion.hashCode +
      summary.hashCode +
      bullets.hashCode +
      actionLabel.hashCode +
      action.hashCode +
      confidenceNote.hashCode +
      briefingGenerated.hashCode +
      metrics.hashCode;

  factory AdminAnalysisRefreshReadyDataAnalysis.fromJson(
    Map<String, dynamic> json,
  ) => _$AdminAnalysisRefreshReadyDataAnalysisFromJson(json);

  Map<String, dynamic> toJson() =>
      _$AdminAnalysisRefreshReadyDataAnalysisToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
