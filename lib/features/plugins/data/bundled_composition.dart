import 'dart:convert';

import 'package:luminous/features/plugins/data/bundled_catalog.generated.dart';
import 'package:luminous/features/plugins/domain/entities/composition.dart';

/// Synchronous view of bundled plugin bundles/profiles generated from
/// `plugins/bundles/*.json` and `plugins/profiles/*.json`.
abstract final class BundledPluginComposition {
  static final List<PluginBundle> bundles = _parseBundles();
  static final List<PluginProfile> profiles = _parseProfiles();

  static final Map<String, PluginBundle> bundlesById = {
    for (final bundle in bundles) bundle.id: bundle,
  };

  static final Map<String, PluginProfile> profilesById = {
    for (final profile in profiles) profile.id: profile,
  };

  static List<PluginBundle> _parseBundles() {
    final decoded = jsonDecode(bundledBundlesJson);
    if (decoded is! List) return const [];
    return [
      for (final raw in decoded)
        if (raw is Map) PluginBundle.fromJson(Map<String, Object?>.from(raw)),
    ];
  }

  static List<PluginProfile> _parseProfiles() {
    final decoded = jsonDecode(bundledProfilesJson);
    if (decoded is! List) return const [];
    return [
      for (final raw in decoded)
        if (raw is Map) PluginProfile.fromJson(Map<String, Object?>.from(raw)),
    ];
  }
}
