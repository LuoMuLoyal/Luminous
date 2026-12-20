import 'package:go_router/go_router.dart';
import 'package:luminous/app/router_helpers.dart';
import 'package:luminous/features/settings/presentation/pages/about/about.dart';
import 'package:luminous/features/settings/presentation/pages/about/help.dart';
import 'package:luminous/features/settings/presentation/pages/about/oss_licenses.dart';
import 'package:luminous/features/settings/presentation/pages/advanced/advanced.dart';
import 'package:luminous/features/settings/presentation/pages/advanced/assistant_backend.dart';
import 'package:luminous/features/settings/presentation/pages/advanced/feature_flags.dart';
import 'package:luminous/features/settings/presentation/pages/advanced/local_model.dart';
import 'package:luminous/features/settings/presentation/pages/appearance/accessibility.dart';
import 'package:luminous/features/settings/presentation/pages/appearance/language.dart';
import 'package:luminous/features/settings/presentation/pages/appearance/theme.dart';
import 'package:luminous/features/settings/presentation/pages/channels/detail.dart';
import 'package:luminous/features/settings/presentation/pages/channels/list.dart';
import 'package:luminous/features/settings/presentation/pages/connectors/detail.dart';
import 'package:luminous/features/settings/presentation/pages/connectors/list.dart';
import 'package:luminous/features/settings/presentation/pages/notification/dnd.dart';
import 'package:luminous/features/settings/presentation/pages/notification/notification.dart';
import 'package:luminous/features/settings/presentation/pages/notification/sleep_reminder.dart';
import 'package:luminous/features/settings/presentation/pages/page.dart';
import 'package:luminous/features/settings/presentation/pages/plugins/list.dart';
import 'package:luminous/features/settings/presentation/pages/profile.dart';
import 'package:luminous/features/settings/presentation/pages/runners/detail.dart';
import 'package:luminous/features/settings/presentation/pages/runners/files.dart';
import 'package:luminous/features/settings/presentation/pages/runners/list.dart';
import 'package:luminous/features/settings/presentation/pages/skills/detail.dart';
import 'package:luminous/features/settings/presentation/pages/skills/list.dart';
import 'package:luminous/features/settings/presentation/pages/storage/data_export.dart';
import 'package:luminous/features/settings/presentation/pages/storage/data_storage.dart';
import 'package:material_ui/material_ui.dart';

part 'routes.g.dart';

@TypedGoRoute<SettingsRoute>(
  path: '/settings',
  routes: [
    TypedGoRoute<SettingsLanguageRoute>(path: 'language'),
    TypedGoRoute<SettingsThemeRoute>(path: 'theme'),
    TypedGoRoute<SettingsMoreRoute>(
      path: 'more',
      routes: [TypedGoRoute<SettingsFeatureFlagsRoute>(path: 'feature-flags')],
    ),
    TypedGoRoute<SettingsNotificationsRoute>(
      path: 'notifications',
      routes: [
        TypedGoRoute<SettingsNotificationsSleepRoute>(path: 'sleep'),
        TypedGoRoute<SettingsNotificationsDndRoute>(path: 'dnd'),
      ],
    ),
    TypedGoRoute<SettingsAccessibilityRoute>(path: 'accessibility'),
    TypedGoRoute<SettingsAssistantBackendRoute>(
      path: 'ai',
      routes: [
        TypedGoRoute<SettingsLocalModelRoute>(path: 'local-model'),
        TypedGoRoute<SettingsConnectorsRoute>(
          path: 'connectors',
          routes: [TypedGoRoute<SettingsConnectorDetailRoute>(path: ':id')],
        ),
        TypedGoRoute<SettingsSkillsRoute>(
          path: 'skills',
          routes: [TypedGoRoute<SettingsSkillDetailRoute>(path: ':id')],
        ),
        TypedGoRoute<SettingsRunnersRoute>(
          path: 'runners',
          routes: [
            TypedGoRoute<SettingsRunnerDetailRoute>(
              path: ':id',
              routes: [TypedGoRoute<SettingsRunnerFilesRoute>(path: 'files')],
            ),
          ],
        ),
        TypedGoRoute<SettingsChannelsRoute>(
          path: 'channels',
          routes: [TypedGoRoute<SettingsChannelDetailRoute>(path: ':id')],
        ),
        TypedGoRoute<SettingsPluginsRoute>(path: 'plugins'),
      ],
    ),
    TypedGoRoute<SettingsExportRoute>(path: 'export'),
    TypedGoRoute<SettingsHelpRoute>(path: 'help'),
    TypedGoRoute<SettingsAboutRoute>(
      path: 'about',
      routes: [
        TypedGoRoute<SettingsOssLicensesRoute>(
          path: 'oss-licenses',
          routes: [TypedGoRoute<SettingsOssLicenseDetailRoute>(path: ':name')],
        ),
      ],
    ),
    TypedGoRoute<SettingsDataStorageRoute>(path: 'data-storage'),
  ],
)
class SettingsRoute extends GoRouteData with $SettingsRoute {
  const SettingsRoute();

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return slidePage(key: state.pageKey, child: const SettingsPage());
  }
}

class SettingsLanguageRoute extends GoRouteData with $SettingsLanguageRoute {
  const SettingsLanguageRoute();

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return slidePage(key: state.pageKey, child: const LanguageSettingsPage());
  }
}

class SettingsThemeRoute extends GoRouteData with $SettingsThemeRoute {
  const SettingsThemeRoute();

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return slidePage(key: state.pageKey, child: const ThemeSettingsPage());
  }
}

class SettingsMoreRoute extends GoRouteData with $SettingsMoreRoute {
  const SettingsMoreRoute();

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return slidePage(key: state.pageKey, child: const AdvancedSettingsPage());
  }
}

class SettingsFeatureFlagsRoute extends GoRouteData
    with $SettingsFeatureFlagsRoute {
  const SettingsFeatureFlagsRoute();

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return slidePage(
      key: state.pageKey,
      child: const FeatureFlagsSettingsPage(),
    );
  }
}

class SettingsNotificationsRoute extends GoRouteData
    with $SettingsNotificationsRoute {
  const SettingsNotificationsRoute();

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return slidePage(
      key: state.pageKey,
      child: const NotificationSettingsPage(),
    );
  }
}

class SettingsNotificationsSleepRoute extends GoRouteData
    with $SettingsNotificationsSleepRoute {
  const SettingsNotificationsSleepRoute();

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return slidePage(
      key: state.pageKey,
      child: const SleepReminderSettingsPage(),
    );
  }
}

class SettingsNotificationsDndRoute extends GoRouteData
    with $SettingsNotificationsDndRoute {
  const SettingsNotificationsDndRoute();

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return slidePage(key: state.pageKey, child: const DndSettingsPage());
  }
}

class SettingsAccessibilityRoute extends GoRouteData
    with $SettingsAccessibilityRoute {
  const SettingsAccessibilityRoute();

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return slidePage(
      key: state.pageKey,
      child: const AccessibilitySettingsPage(),
    );
  }
}

class SettingsAssistantBackendRoute extends GoRouteData
    with $SettingsAssistantBackendRoute {
  const SettingsAssistantBackendRoute();

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return slidePage(
      key: state.pageKey,
      child: const AssistantBackendSettingsPage(),
    );
  }
}

class SettingsLocalModelRoute extends GoRouteData
    with $SettingsLocalModelRoute {
  const SettingsLocalModelRoute();

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return slidePage(key: state.pageKey, child: const LocalModelPage());
  }
}

class SettingsConnectorsRoute extends GoRouteData
    with $SettingsConnectorsRoute {
  const SettingsConnectorsRoute();

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return slidePage(key: state.pageKey, child: const ConnectorsSettingsPage());
  }
}

class SettingsConnectorDetailRoute extends GoRouteData
    with $SettingsConnectorDetailRoute {
  const SettingsConnectorDetailRoute({required this.id});

  final String id;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return slidePage(
      key: state.pageKey,
      child: ConnectorDetailPage(id: id),
    );
  }
}

class SettingsSkillsRoute extends GoRouteData with $SettingsSkillsRoute {
  const SettingsSkillsRoute();

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return slidePage(key: state.pageKey, child: const SkillsSettingsPage());
  }
}

class SettingsSkillDetailRoute extends GoRouteData
    with $SettingsSkillDetailRoute {
  const SettingsSkillDetailRoute({required this.id});

  final String id;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return slidePage(
      key: state.pageKey,
      child: SkillDetailPage(id: id),
    );
  }
}

class SettingsRunnersRoute extends GoRouteData with $SettingsRunnersRoute {
  const SettingsRunnersRoute();

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return slidePage(key: state.pageKey, child: const RunnersSettingsPage());
  }
}

class SettingsPluginsRoute extends GoRouteData with $SettingsPluginsRoute {
  const SettingsPluginsRoute();

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return slidePage(key: state.pageKey, child: const PluginsSettingsPage());
  }
}

class SettingsChannelsRoute extends GoRouteData with $SettingsChannelsRoute {
  const SettingsChannelsRoute();

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return slidePage(key: state.pageKey, child: const ChannelsSettingsPage());
  }
}

class SettingsChannelDetailRoute extends GoRouteData
    with $SettingsChannelDetailRoute {
  const SettingsChannelDetailRoute({required this.id});

  final String id;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return slidePage(
      key: state.pageKey,
      child: ChannelDetailPage(id: id),
    );
  }
}

class SettingsRunnerDetailRoute extends GoRouteData
    with $SettingsRunnerDetailRoute {
  const SettingsRunnerDetailRoute({required this.id});

  final String id;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return slidePage(
      key: state.pageKey,
      child: RunnerDetailPage(id: id),
    );
  }
}

class SettingsRunnerFilesRoute extends GoRouteData
    with $SettingsRunnerFilesRoute {
  const SettingsRunnerFilesRoute({required this.id});

  final String id;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return slidePage(
      key: state.pageKey,
      child: RunnerFilesPage(id: id),
    );
  }
}

class SettingsExportRoute extends GoRouteData with $SettingsExportRoute {
  const SettingsExportRoute();

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return slidePage(key: state.pageKey, child: const DataExportPage());
  }
}

class SettingsHelpRoute extends GoRouteData with $SettingsHelpRoute {
  const SettingsHelpRoute();

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return slidePage(key: state.pageKey, child: const HelpSettingsPage());
  }
}

class SettingsAboutRoute extends GoRouteData with $SettingsAboutRoute {
  const SettingsAboutRoute();

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return slidePage(key: state.pageKey, child: const AboutSettingsPage());
  }
}

class SettingsOssLicensesRoute extends GoRouteData
    with $SettingsOssLicensesRoute {
  const SettingsOssLicensesRoute();

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return slidePage(key: state.pageKey, child: const OssLicensesPage());
  }
}

class SettingsOssLicenseDetailRoute extends GoRouteData
    with $SettingsOssLicenseDetailRoute {
  const SettingsOssLicenseDetailRoute({required this.name});

  final String name;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return slidePage(
      key: state.pageKey,
      child: OssLicenseDetailPage(name: name),
    );
  }
}

class SettingsDataStorageRoute extends GoRouteData
    with $SettingsDataStorageRoute {
  const SettingsDataStorageRoute();

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return slidePage(
      key: state.pageKey,
      child: const DataStorageSettingsPage(),
    );
  }
}

@TypedGoRoute<ProfileRoute>(path: '/profile')
class ProfileRoute extends GoRouteData with $ProfileRoute {
  const ProfileRoute({this.field});

  /// Optional health field whose edit form opens automatically.
  final String? field;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return slidePage(
      key: state.pageKey,
      child: ProfilePage(initialField: field),
    );
  }
}
