import 'package:flutter_test/flutter_test.dart';
import 'package:luminous/features/settings/data/datasources/plugins_local_catalog.dart';
import 'package:luminous/features/settings/domain/entities/plugin.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('loadCompatible validates and maps bundled safety-tip / ocr', () async {
    final items = await PluginsLocalCatalog().loadCompatible(
      appVersion: '0.1.0',
    );
    expect(items.map((item) => item.id), [
      OfficialPluginIds.safetyTip,
      OfficialPluginIds.ocr,
      OfficialPluginIds.medicationSkill,
      OfficialPluginIds.notesConnector,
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
  });
}
