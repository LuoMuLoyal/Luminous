//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'model_catalog_list_response_items_oauth.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ModelCatalogListResponseItemsOauth {
  /// Returns a new [ModelCatalogListResponseItemsOauth] instance.
  ModelCatalogListResponseItemsOauth({
    required this.name,

    required this.isSubscription,

    this.loginLabel,

    this.signedInLabel,
  });

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  @JsonKey(name: r'isSubscription', required: true, includeIfNull: false)
  final bool isSubscription;

  @JsonKey(name: r'loginLabel', required: false, includeIfNull: false)
  final String? loginLabel;

  @JsonKey(name: r'signedInLabel', required: false, includeIfNull: false)
  final String? signedInLabel;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ModelCatalogListResponseItemsOauth &&
          other.name == name &&
          other.isSubscription == isSubscription &&
          other.loginLabel == loginLabel &&
          other.signedInLabel == signedInLabel;

  @override
  int get hashCode =>
      name.hashCode +
      isSubscription.hashCode +
      loginLabel.hashCode +
      signedInLabel.hashCode;

  factory ModelCatalogListResponseItemsOauth.fromJson(
    Map<String, dynamic> json,
  ) => _$ModelCatalogListResponseItemsOauthFromJson(json);

  Map<String, dynamic> toJson() =>
      _$ModelCatalogListResponseItemsOauthToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
