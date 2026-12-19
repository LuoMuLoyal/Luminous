//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'save_stock_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SaveStockRequest {
  /// Returns a new [SaveStockRequest] instance.
  SaveStockRequest({required this.stock, this.total, this.refillAt});

  // minimum: 0
  // maximum: 100000
  @JsonKey(name: r'stock', required: true, includeIfNull: false)
  final int stock;

  // minimum: 0
  // maximum: 100000
  @JsonKey(name: r'total', required: false, includeIfNull: false)
  final int? total;

  @JsonKey(name: r'refillAt', required: false, includeIfNull: false)
  final String? refillAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SaveStockRequest &&
          other.stock == stock &&
          other.total == total &&
          other.refillAt == refillAt;

  @override
  int get hashCode =>
      stock.hashCode +
      (total == null ? 0 : total.hashCode) +
      (refillAt == null ? 0 : refillAt.hashCode);

  factory SaveStockRequest.fromJson(Map<String, dynamic> json) =>
      _$SaveStockRequestFromJson(json);

  Map<String, dynamic> toJson() => _$SaveStockRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
