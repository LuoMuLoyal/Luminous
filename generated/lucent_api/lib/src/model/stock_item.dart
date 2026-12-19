//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'stock_item.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class StockItem {
  /// Returns a new [StockItem] instance.
  StockItem({
    required this.medId,

    required this.name,

    required this.strength,

    required this.stock,

    required this.total,

    required this.refillAt,

    required this.updatedAt,
  });

  @JsonKey(name: r'medId', required: true, includeIfNull: false)
  final String medId;

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  @JsonKey(name: r'strength', required: true, includeIfNull: true)
  final String? strength;

  // minimum: -9007199254740991
  // maximum: 9007199254740991
  @JsonKey(name: r'stock', required: true, includeIfNull: true)
  final int? stock;

  // minimum: -9007199254740991
  // maximum: 9007199254740991
  @JsonKey(name: r'total', required: true, includeIfNull: true)
  final int? total;

  @JsonKey(name: r'refillAt', required: true, includeIfNull: true)
  final String? refillAt;

  @JsonKey(name: r'updatedAt', required: true, includeIfNull: true)
  final String? updatedAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StockItem &&
          other.medId == medId &&
          other.name == name &&
          other.strength == strength &&
          other.stock == stock &&
          other.total == total &&
          other.refillAt == refillAt &&
          other.updatedAt == updatedAt;

  @override
  int get hashCode =>
      medId.hashCode +
      name.hashCode +
      (strength == null ? 0 : strength.hashCode) +
      (stock == null ? 0 : stock.hashCode) +
      (total == null ? 0 : total.hashCode) +
      (refillAt == null ? 0 : refillAt.hashCode) +
      (updatedAt == null ? 0 : updatedAt.hashCode);

  factory StockItem.fromJson(Map<String, dynamic> json) =>
      _$StockItemFromJson(json);

  Map<String, dynamic> toJson() => _$StockItemToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
