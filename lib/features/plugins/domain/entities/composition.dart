import 'package:freezed_annotation/freezed_annotation.dart';

part 'composition.freezed.dart';
part 'composition.g.dart';

/// One plugin row in a bundle layer.
@freezed
abstract class PluginBundleEntry with _$PluginBundleEntry {
  const factory PluginBundleEntry({
    required String pluginId,
    @Default(true) bool enabled,
  }) = _PluginBundleEntry;

  factory PluginBundleEntry.fromJson(Map<String, Object?> json) =>
      _$PluginBundleEntryFromJson(json);
}

/// Distribution bundle: an ordered layer of plugin configuration rows.
@freezed
abstract class PluginBundle with _$PluginBundle {
  const factory PluginBundle({
    required int schemaVersion,
    required String id,
    required Map<String, String> name,
    Map<String, String>? description,
    @Default(<PluginBundleEntry>[]) List<PluginBundleEntry> entries,
  }) = _PluginBundle;

  factory PluginBundle.fromJson(Map<String, Object?> json) =>
      _$PluginBundleFromJson(json);
}

/// Patch applied by a profile after its bundles.
@freezed
abstract class PluginProfilePatch with _$PluginProfilePatch {
  const factory PluginProfilePatch({
    required String pluginId,
    bool? enabled,
    @Default(false) bool remove,
  }) = _PluginProfilePatch;

  factory PluginProfilePatch.fromJson(Map<String, Object?> json) =>
      _$PluginProfilePatchFromJson(json);
}

/// Named composition template; lists bundles to stack and user-side patches.
@freezed
abstract class PluginProfile with _$PluginProfile {
  const factory PluginProfile({
    required int schemaVersion,
    required String id,
    required Map<String, String> name,
    Map<String, String>? description,
    @Default(<String>[]) List<String> bundles,
    @Default(<PluginProfilePatch>[]) List<PluginProfilePatch> patches,
  }) = _PluginProfile;

  factory PluginProfile.fromJson(Map<String, Object?> json) =>
      _$PluginProfileFromJson(json);
}
