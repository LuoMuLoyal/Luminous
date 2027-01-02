import 'package:flutter_test/flutter_test.dart';
import 'package:luminous/features/plugins/data/datasources/plugins_local_catalog.dart';
import 'package:luminous/features/plugins/domain/entities/plugin.dart';
import 'package:luminous/features/plugins/domain/services/plugin_rules_sync.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('loads rule pack ids from resolved contributions', () async {
    final items = await PluginsLocalCatalog().loadCompatible(
      appVersion: '0.1.0',
    );
    final directory = items.firstWhere(
      (item) => item.id == OfficialPluginIds.lifestyleRules,
    );
    final packs = await loadPluginRulesContributions(directory: directory);
    expect(packs, hasLength(1));
    expect(packs.single.packId, 'lifestyle');
    expect(packs.single.ruleIds, contains('water_behind_target'));
    expect(packs.single.ruleIds, contains('diet_imbalance'));
  });
}
