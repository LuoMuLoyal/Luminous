//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lucent_api/src/model/plugin_directory_response_items_contributions_layout_templates.dart';
import 'package:lucent_api/src/model/plugin_directory_response_items_contributions_tabs.dart';
import 'package:lucent_api/src/model/plugin_directory_response_items_contributions_services.dart';
import 'package:lucent_api/src/model/plugin_directory_response_items_contributions_assets.dart';
import 'package:lucent_api/src/model/plugin_directory_response_items_contributions_actions.dart';
import 'package:lucent_api/src/model/plugin_directory_response_items_contributions_routes.dart';
import 'package:lucent_api/src/model/plugin_directory_response_items_contributions_components.dart';
import 'package:lucent_api/src/model/plugin_directory_response_items_contributions_connectors.dart';
import 'package:lucent_api/src/model/plugin_directory_response_items_contributions_rules.dart';
import 'package:lucent_api/src/model/plugin_directory_response_items_contributions_skills.dart';
import 'package:lucent_api/src/model/plugin_directory_response_items_contributions_tools.dart';
import 'package:lucent_api/src/model/plugin_directory_response_items_contributions_settings.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'plugin_directory_response_items_contributions.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PluginDirectoryResponseItemsContributions {
  /// Returns a new [PluginDirectoryResponseItemsContributions] instance.
  PluginDirectoryResponseItemsContributions({
    required this.components,

    required this.layoutTemplates,

    required this.skills,

    required this.connectors,

    required this.tools,

    required this.rules,

    required this.settings,

    required this.models,

    required this.assets,

    required this.tabs,

    required this.services,

    required this.routes,

    required this.actions,
  });

  @JsonKey(name: r'components', required: true, includeIfNull: false)
  final List<PluginDirectoryResponseItemsContributionsComponents> components;

  @JsonKey(name: r'layoutTemplates', required: true, includeIfNull: false)
  final List<PluginDirectoryResponseItemsContributionsLayoutTemplates>
  layoutTemplates;

  @JsonKey(name: r'skills', required: true, includeIfNull: false)
  final List<PluginDirectoryResponseItemsContributionsSkills> skills;

  @JsonKey(name: r'connectors', required: true, includeIfNull: false)
  final List<PluginDirectoryResponseItemsContributionsConnectors> connectors;

  @JsonKey(name: r'tools', required: true, includeIfNull: false)
  final List<PluginDirectoryResponseItemsContributionsTools> tools;

  @JsonKey(name: r'rules', required: true, includeIfNull: false)
  final List<PluginDirectoryResponseItemsContributionsRules> rules;

  @JsonKey(name: r'settings', required: true, includeIfNull: false)
  final List<PluginDirectoryResponseItemsContributionsSettings> settings;

  @JsonKey(name: r'models', required: true, includeIfNull: false)
  final List<Map<String, Object>> models;

  @JsonKey(name: r'assets', required: true, includeIfNull: false)
  final List<PluginDirectoryResponseItemsContributionsAssets> assets;

  @JsonKey(name: r'tabs', required: true, includeIfNull: false)
  final List<PluginDirectoryResponseItemsContributionsTabs> tabs;

  @JsonKey(name: r'services', required: true, includeIfNull: false)
  final List<PluginDirectoryResponseItemsContributionsServices> services;

  @JsonKey(name: r'routes', required: true, includeIfNull: false)
  final List<PluginDirectoryResponseItemsContributionsRoutes> routes;

  @JsonKey(name: r'actions', required: true, includeIfNull: false)
  final List<PluginDirectoryResponseItemsContributionsActions> actions;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PluginDirectoryResponseItemsContributions &&
          other.components == components &&
          other.layoutTemplates == layoutTemplates &&
          other.skills == skills &&
          other.connectors == connectors &&
          other.tools == tools &&
          other.rules == rules &&
          other.settings == settings &&
          other.models == models &&
          other.assets == assets &&
          other.tabs == tabs &&
          other.services == services &&
          other.routes == routes &&
          other.actions == actions;

  @override
  int get hashCode =>
      components.hashCode +
      layoutTemplates.hashCode +
      skills.hashCode +
      connectors.hashCode +
      tools.hashCode +
      rules.hashCode +
      settings.hashCode +
      models.hashCode +
      assets.hashCode +
      tabs.hashCode +
      services.hashCode +
      routes.hashCode +
      actions.hashCode;

  factory PluginDirectoryResponseItemsContributions.fromJson(
    Map<String, dynamic> json,
  ) => _$PluginDirectoryResponseItemsContributionsFromJson(json);

  Map<String, dynamic> toJson() =>
      _$PluginDirectoryResponseItemsContributionsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
