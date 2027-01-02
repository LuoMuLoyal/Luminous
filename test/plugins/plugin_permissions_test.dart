import 'package:flutter_test/flutter_test.dart';
import 'package:luminous/features/plugins/domain/entities/plugin.dart';
import 'package:luminous/features/plugins/domain/services/plugin_permissions.dart';

void main() {
  test('layout template requires layout.write for its surface', () {
    final violations = pluginContributionPermissionViolations(
      contributes: {
        'layoutTemplates': [
          {'id': 'focus', 'surface': 'today', 'path': 'layouts/today.json'},
        ],
      },
      permissions: const [
        PluginPermission(
          scope: 'layout.write',
          reason: 'write',
          resources: ['medicine'],
        ),
      ],
    );
    expect(violations, [
      'layoutTemplates[focus] requires layout.write for today',
    ]);
  });

  test(
    'skill, connector, tool and rule contributions require matching scope',
    () {
      final violations = pluginContributionPermissionViolations(
        contributes: {
          'skills': [
            {'path': 'skills/coach/SKILL.md'},
          ],
          'connectors': [
            {'slug': 'notes'},
          ],
          'tools': [
            {'name': 'plugin_ping'},
          ],
          'rules': [
            {'path': 'rules/lifestyle.json'},
          ],
        },
        permissions: const [
          PluginPermission(
            scope: 'assistant.skills',
            reason: 'skills',
            resources: ['other'],
          ),
          PluginPermission(
            scope: 'assistant.tools',
            reason: 'tools',
            resources: ['plugin_ping'],
          ),
          PluginPermission(
            scope: 'suggestion.rules',
            reason: 'rules',
            resources: ['other'],
          ),
        ],
      );
      expect(violations, [
        'skills[skills/coach/SKILL.md] requires assistant.skills for coach',
        'connectors[notes] requires assistant.connectors for notes',
        'rules[lifestyle] requires suggestion.rules for lifestyle',
      ]);
    },
  );

  test('matching permissions pass and components require a read scope', () {
    expect(
      pluginContributionPermissionViolations(
        contributes: {
          'components': [
            {'id': 'daily.greeting'},
          ],
          'layoutTemplates': [
            {'id': 'focus', 'surface': 'today', 'path': 'layouts/today.json'},
          ],
          'skills': [
            {'path': 'skills/coach/SKILL.md'},
          ],
          'connectors': [
            {'slug': 'notes'},
          ],
          'tools': [
            {'name': 'plugin_ping'},
          ],
          'rules': [
            {'path': 'rules/lifestyle.json'},
          ],
        },
        permissions: const [
          PluginPermission(scope: 'today.read', reason: 'read'),
          PluginPermission(
            scope: 'layout.write',
            reason: 'layout',
            resources: ['today'],
          ),
          PluginPermission(
            scope: 'assistant.skills',
            reason: 'skills',
            resources: ['coach'],
          ),
          PluginPermission(
            scope: 'assistant.connectors',
            reason: 'connectors',
            resources: ['notes'],
          ),
          PluginPermission(
            scope: 'assistant.tools',
            reason: 'tools',
            resources: ['plugin_ping'],
          ),
          PluginPermission(
            scope: 'suggestion.rules',
            reason: 'rules',
            resources: ['lifestyle'],
          ),
        ],
      ),
      isEmpty,
    );

    expect(
      pluginContributionPermissionViolations(
        contributes: {
          'components': [
            {'id': 'daily.greeting'},
          ],
        },
        permissions: const [
          PluginPermission(scope: 'assistant.skills', reason: 'skills'),
        ],
      ),
      ['components require a declared *.read permission'],
    );
  });
}
