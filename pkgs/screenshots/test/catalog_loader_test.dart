import 'package:flutter_test/flutter_test.dart';
import 'package:luminous_screenshots/luminous_screenshots.dart';

void main() {
  test('loads YAML catalog with shell/today first', () {
    final targets = CatalogLoader().load();
    expect(targets, isNotEmpty);
    expect(targets.first.group, 'shell');
    expect(targets.first.id, 'today');
    expect(targets.first.route, '/');
    expect(
      targets.any((t) => t.group == 'settings' && t.id == 'connectors'),
      isTrue,
    );
    expect(
      targets.any((t) => t.group == 'settings' && t.id == 'plugins'),
      isTrue,
    );
  });
}
