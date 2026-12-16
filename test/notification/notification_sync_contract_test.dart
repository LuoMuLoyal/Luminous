import 'package:flutter_test/flutter_test.dart';
import 'package:luminous/core/push/jpush_gateway.dart';
import 'package:luminous/core/router/action_route_mapper.dart';
import 'package:luminous/core/router/app_routes.dart';

/// Protocol table for the notification action / payload and push extras
/// contract. Kept table-driven so inbox detail and push opening are asserted
/// against the same destination rules.
void main() {
  group('notification destination contract', () {
    const cases =
        <(String label, String? action, Object? payload, String? expected)>[
          ('known token assistant', 'assistant', null, Routes.assistant),
          ('known token report maps review', 'report', null, Routes.review),
          ('known token settings', 'settings', null, Routes.settings),
          (
            'legal in-app path',
            '/settings/notifications',
            null,
            Routes.settingsNotifications,
          ),
          ('legal record detail path', '/record/rec-1', null, '/record/rec-1'),
          ('external https rejected', 'https://example.com', null, null),
          ('protocol-relative rejected', '//evil.example', null, null),
          ('scheme rejected', 'javascript:alert(1)', null, null),
          ('unknown token rejected', 'open_reminder', null, null),
          ('unknown route rejected', '/does-not-exist', null, null),
          (
            'metadata-only payload ignored',
            null,
            {'source': 'analysis', 'date': '2026-12-15'},
            null,
          ),
          (
            'recognized payload route',
            null,
            {'route': 'assistant'},
            Routes.assistant,
          ),
          (
            'payload target path',
            null,
            {'target': '/settings/notifications'},
            Routes.settingsNotifications,
          ),
          (
            'payload dangerous route rejected',
            null,
            {'route': 'https://example.com'},
            null,
          ),
        ];

    for (final c in cases) {
      test(c.$1, () {
        expect(
          resolveNotificationDestination(action: c.$2, actionPayload: c.$3),
          c.$4,
        );
      });
    }
  });

  test('push extras fixture keeps action / target shape', () {
    final extras = JpushGateway.extrasFrom(<String, dynamic>{
      'extras': <String, dynamic>{
        'action': 'system_announcement',
        'target': '/settings/notifications',
      },
    });
    expect(extras['action'], 'system_announcement');
    expect(extras['target'], '/settings/notifications');
  });
}
