import 'package:flutter_test/flutter_test.dart';
import 'package:luminous/core/router/action_route_mapper.dart';

void main() {
  group('mapActionToRoute', () {
    test('returns null for null or empty action', () {
      expect(mapActionToRoute(null), isNull);
      expect(mapActionToRoute(''), isNull);
      expect(mapActionToRoute('   '), isNull);
    });

    test('maps named tab actions to root routes', () {
      expect(mapActionToRoute('today'), '/');
      expect(mapActionToRoute('report'), '/review');
      expect(mapActionToRoute('assistant'), '/assistant');
      expect(mapActionToRoute('medicine'), '/medicine');
      expect(mapActionToRoute('record'), '/record');
      expect(mapActionToRoute('mine'), '/mine');
      expect(mapActionToRoute('settings'), '/settings');
    });

    test('passes through known in-app route templates only', () {
      expect(mapActionToRoute('/review/review/evt-1'), '/review/review/evt-1');
      expect(
        mapActionToRoute('/medicine/detail/cn/123'),
        '/medicine/detail/cn/123',
      );
      expect(
        mapActionToRoute('/settings/notifications'),
        '/settings/notifications',
      );
    });

    test(
      'rejects external links, schemes, ambiguous paths and unknown routes',
      () {
        expect(mapActionToRoute('https://example.com'), isNull);
        expect(mapActionToRoute('javascript:alert(1)'), isNull);
        expect(mapActionToRoute('//evil.example'), isNull);
        expect(mapActionToRoute('/settings/../account'), isNull);
        expect(mapActionToRoute('/does-not-exist'), isNull);
        expect(mapActionToRoute('/review/detail'), isNull);
      },
    );

    test('returns null for unrecognized tokens', () {
      expect(mapActionToRoute('unknown'), isNull);
      expect(mapActionToRoute('report-detail'), isNull);
      expect(mapActionToRoute('system_announcement'), isNull);
    });
  });
}
