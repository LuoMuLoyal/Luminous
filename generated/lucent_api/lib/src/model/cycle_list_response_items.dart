//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'cycle_list_response_items.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CycleListResponseItems {
  /// Returns a new [CycleListResponseItems] instance.
  CycleListResponseItems({
    required this.id,

    required this.date,

    required this.type,

    required this.flow,

    required this.symptoms,

    required this.predicted,

    required this.uncertain,

    required this.createdAt,

    required this.updatedAt,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'date', required: true, includeIfNull: false)
  final String date;

  @JsonKey(
    name: r'type',
    required: true,
    includeIfNull: false,
    unknownEnumValue: CycleListResponseItemsTypeEnum.unknownDefaultOpenApi,
  )
  final CycleListResponseItemsTypeEnum type;

  @JsonKey(name: r'flow', required: true, includeIfNull: true)
  final String? flow;

  @JsonKey(name: r'symptoms', required: true, includeIfNull: false)
  final List<String> symptoms;

  @JsonKey(name: r'predicted', required: true, includeIfNull: false)
  final bool predicted;

  @JsonKey(name: r'uncertain', required: true, includeIfNull: false)
  final bool uncertain;

  @JsonKey(name: r'createdAt', required: true, includeIfNull: false)
  final String createdAt;

  @JsonKey(name: r'updatedAt', required: true, includeIfNull: false)
  final String updatedAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CycleListResponseItems &&
          other.id == id &&
          other.date == date &&
          other.type == type &&
          other.flow == flow &&
          other.symptoms == symptoms &&
          other.predicted == predicted &&
          other.uncertain == uncertain &&
          other.createdAt == createdAt &&
          other.updatedAt == updatedAt;

  @override
  int get hashCode =>
      id.hashCode +
      date.hashCode +
      type.hashCode +
      (flow == null ? 0 : flow.hashCode) +
      symptoms.hashCode +
      predicted.hashCode +
      uncertain.hashCode +
      createdAt.hashCode +
      updatedAt.hashCode;

  factory CycleListResponseItems.fromJson(Map<String, dynamic> json) =>
      _$CycleListResponseItemsFromJson(json);

  Map<String, dynamic> toJson() => _$CycleListResponseItemsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum CycleListResponseItemsTypeEnum {
  @JsonValue(r'period')
  period(r'period'),
  @JsonValue(r'symptoms')
  symptoms(r'symptoms'),
  @JsonValue(r'intimacy')
  intimacy(r'intimacy'),
  @JsonValue(r'fertile')
  fertile(r'fertile'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const CycleListResponseItemsTypeEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
