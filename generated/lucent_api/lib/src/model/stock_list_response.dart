//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lucent_api/src/model/stock_list_response_items.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'stock_list_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class StockListResponse {
  /// Returns a new [StockListResponse] instance.
  StockListResponse({required this.items});

  @JsonKey(name: r'items', required: true, includeIfNull: false)
  final List<StockListResponseItems> items;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StockListResponse && other.items == items;

  @override
  int get hashCode => items.hashCode;

  factory StockListResponse.fromJson(Map<String, dynamic> json) =>
      _$StockListResponseFromJson(json);

  Map<String, dynamic> toJson() => _$StockListResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
