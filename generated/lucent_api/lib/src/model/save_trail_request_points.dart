//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'save_trail_request_points.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SaveTrailRequestPoints {
  /// Returns a new [SaveTrailRequestPoints] instance.
  SaveTrailRequestPoints({
    required this.lat,

    required this.lng,

    required this.timestamp,

    this.altitudeM,

    this.speedMps,
  });

  /// Latitude in decimal degrees (-90 to 90).
  // minimum: -90
  // maximum: 90
  @JsonKey(name: r'lat', required: true, includeIfNull: false)
  final num lat;

  /// Longitude in decimal degrees (-180 to 180).
  // minimum: -180
  // maximum: 180
  @JsonKey(name: r'lng', required: true, includeIfNull: false)
  final num lng;

  /// Point timestamp (ISO 8601 with UTC offset).
  @JsonKey(name: r'timestamp', required: true, includeIfNull: false)
  final String timestamp;

  /// Optional altitude in meters.
  // minimum: -1000
  // maximum: 10000
  @JsonKey(name: r'altitudeM', required: false, includeIfNull: false)
  final num? altitudeM;

  /// Optional speed in meters per second.
  // minimum: 0
  // maximum: 200
  @JsonKey(name: r'speedMps', required: false, includeIfNull: false)
  final num? speedMps;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SaveTrailRequestPoints &&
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

  factory SaveTrailRequestPoints.fromJson(Map<String, dynamic> json) =>
      _$SaveTrailRequestPointsFromJson(json);

  Map<String, dynamic> toJson() => _$SaveTrailRequestPointsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
