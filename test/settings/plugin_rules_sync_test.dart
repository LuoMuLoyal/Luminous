import 'package:flutter_test/flutter_test.dart';
import 'package:luminous/features/settings/domain/entities/plugin.dart';
import 'package:luminous/features/settings/domain/services/plugin_rules_sync.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('loads rule pack ids from contributes.rules assets', () async {
    final packs = await loadPluginRulesContributions(
      pluginId: OfficialPluginIds.lifestyleRules,
      pluginRootPath: 'plugins/luminous.lifestyle-rules/',
    );
    expect(packs, hasLength(1));
    expect(packs.single.packId, 'lifestyle');
    expect(packs.single.ruleIds, contains('water_behind_target'));
    expect(packs.single.ruleIds, contains('diet_imbalance'));
  });
}
