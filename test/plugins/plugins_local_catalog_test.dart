import 'package:flutter_test/flutter_test.dart';
import 'package:luminous/features/plugins/data/datasources/plugins_local_catalog.dart';
import 'package:luminous/features/plugins/domain/entities/plugin.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('loadCompatible validates and maps bundled official plugins', () async {
    final items = await PluginsLocalCatalog().loadCompatible(
      appVersion: '0.1.0',
    );
    expect(items.map((item) => item.id), [
      OfficialPluginIds.safetyTip,
      OfficialPluginIds.ocr,
      OfficialPluginIds.medicationSkill,
      OfficialPluginIds.doseSkills,
      OfficialPluginIds.notesConnector,
      OfficialPluginIds.todayFocusLayout,
      OfficialPluginIds.lifestyleRules,
      OfficialPluginIds.healthPingTool,
      OfficialPluginIds.medicineGraph,
      OfficialPluginIds.medicineFocusLayout,
      OfficialPluginIds.reviewEventLite,
      OfficialPluginIds.adherence,
      OfficialPluginIds.recordQuickLayout,
      OfficialPluginIds.foodDrugCare,
      OfficialPluginIds.healthKit,
      OfficialPluginIds.mealKit,
      OfficialPluginIds.labsKit,
      OfficialPluginIds.medsKit,
      OfficialPluginIds.cycleKit,
      OfficialPluginIds.workoutKit,
      OfficialPluginIds.todayCore,
      OfficialPluginIds.recordCore,
      OfficialPluginIds.medicineCore,
      OfficialPluginIds.reviewCore,
      OfficialPluginIds.mineCore,
      OfficialPluginIds.assistantCore,
      OfficialPluginIds.authCore,
      OfficialPluginIds.onboardingCore,
      OfficialPluginIds.shellCore,
      OfficialPluginIds.customizerCore,
      OfficialPluginIds.settingsCore,
      OfficialPluginIds.pluginsCore,
      OfficialPluginIds.connectorsCore,
      OfficialPluginIds.skillsCore,
      OfficialPluginIds.runnersCore,
      OfficialPluginIds.channelsCore,
      OfficialPluginIds.modelsCore,
      OfficialPluginIds.notificationCore,
      OfficialPluginIds.legalCore,
      OfficialPluginIds.clinicCore,
      OfficialPluginIds.searchCore,
      OfficialPluginIds.healthDataCore,
      OfficialPluginIds.storageCore,
      OfficialPluginIds.syncCore,
      OfficialPluginIds.safetyCore,
      OfficialPluginIds.networkCore,
      OfficialPluginIds.analyticsCore,
    ]);
    expect(
      items
          .firstWhere((item) => item.id == OfficialPluginIds.safetyTip)
          .defaultEnabled,
      isFalse,
    );
    expect(
      items
          .firstWhere((item) => item.id == OfficialPluginIds.ocr)
          .defaultEnabled,
      isTrue,
    );
    expect(
      items
          .firstWhere((item) => item.id == OfficialPluginIds.ocr)
          .permissions
          .isNotEmpty,
      isTrue,
    );
    expect(
      items
          .firstWhere((item) => item.id == OfficialPluginIds.medicineGraph)
          .defaultEnabled,
      isFalse,
    );
    final recordQuickLayout = items.firstWhere(
      (item) => item.id == OfficialPluginIds.recordQuickLayout,
    );
    expect(recordQuickLayout.kind, PluginKind.declarative);
    expect(recordQuickLayout.defaultEnabled, isFalse);
    expect(recordQuickLayout.permissions.single.scope, 'layout.write');
    expect(recordQuickLayout.permissions.single.resources, ['record']);
    final foodDrugCare = items.firstWhere(
      (item) => item.id == OfficialPluginIds.foodDrugCare,
    );
    expect(foodDrugCare.kind, PluginKind.server);
    expect(foodDrugCare.defaultEnabled, isFalse);
    expect(
      foodDrugCare.permissions.map((permission) => permission.scope).toList(),
      ['assistant.tools', 'assistant.skills'],
    );
    for (final id in [
      OfficialPluginIds.healthKit,
      OfficialPluginIds.mealKit,
      OfficialPluginIds.workoutKit,
      OfficialPluginIds.labsKit,
      OfficialPluginIds.medsKit,
      OfficialPluginIds.cycleKit,
    ]) {
      final item = items.firstWhere((item) => item.id == id);
      expect(item.defaultEnabled, isFalse, reason: '$id 默认关闭');
      expect(item.kind, PluginKind.builtin, reason: '$id 是内建插件');
      expect(item.permissions, isNotEmpty, reason: '$id 声明所需权限');
    }
    for (final id in [
      OfficialPluginIds.todayCore,
      OfficialPluginIds.recordCore,
      OfficialPluginIds.medicineCore,
      OfficialPluginIds.reviewCore,
      OfficialPluginIds.mineCore,
      OfficialPluginIds.assistantCore,
    ]) {
      final item = items.firstWhere((item) => item.id == id);
      expect(item.defaultEnabled, isTrue, reason: '$id 默认开启');
      expect(item.kind, PluginKind.builtin, reason: '$id 是内建插件');
      expect(item.permissions, isNotEmpty, reason: '$id 声明所需权限');
    }
    final healthKit = items.firstWhere(
      (item) => item.id == OfficialPluginIds.healthKit,
    );
    expect(healthKit.componentIds, contains('calendar.heatmap'));
    final todayCore = items.firstWhere(
      (item) => item.id == OfficialPluginIds.todayCore,
    );
    final ocr = items.firstWhere((item) => item.id == OfficialPluginIds.ocr);
    expect(ocr.dependencies.plugins, contains(OfficialPluginIds.medicineCore));
    expect(todayCore.componentIds, contains('daily.greeting'));
    expect(todayCore.contributions.tabs.single.id, 'today');
    expect(todayCore.contributions.tabs.single.path, '/');
  });
}
