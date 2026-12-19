//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'trail_response_points.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class TrailResponsePoints {
  /// Returns a new [TrailResponsePoints] instance.
  TrailResponsePoints({
    required this.lat,

    required this.lng,

    required this.timestamp,

    required this.altitudeM,

    required this.speedMps,
  });

  /// Latitude in decimal degrees.
  @JsonKey(name: r'lat', required: true, includeIfNull: false)
  final num lat;

  /// Longitude in decimal degrees.
  @JsonKey(name: r'lng', required: true, includeIfNull: false)
  final num lng;

  /// Point timestamp (ISO 8601).
  @JsonKey(name: r'timestamp', required: true, includeIfNull: false)
  final String timestamp;

  /// Altitude in meters.
  @JsonKey(name: r'altitudeM', required: true, includeIfNull: true)
  final num? altitudeM;

  /// Speed in meters per second.
  @JsonKey(name: r'speedMps', required: true, includeIfNull: true)
  final num? speedMps;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TrailResponsePoints &&
          other.lat == lat &&
          other.lng == lng &&
          other.timestamp == timestamp &&
          other.altitudeM == altitudeM &&
          other.speedMps == speedMps;

  @override
  int get hashCode =>
      lat.hashCode +
      lng.hashCode +
      timestamp.hashCode +
      (altitudeM == null ? 0 : altitudeM.hashCode) +
      (speedMps == null ? 0 : speedMps.hashCode);

  factory TrailResponsePoints.fromJson(Map<String, dynamic> json) =>
      _$TrailResponsePointsFromJson(json);

  Map<String, dynamic> toJson() => _$TrailResponsePointsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
