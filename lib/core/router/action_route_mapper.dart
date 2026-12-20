import 'package:luminous/core/router/app_routes.dart';

const Map<String, String> _actionRoutes = <String, String>{
  'today': Routes.home,
  'report': Routes.review,
  'assistant': Routes.assistant,
  'medicine': Routes.medicine,
  'record': Routes.record,
  'mine': Routes.mine,
  'settings': Routes.settings,
  'notifications': Routes.notifications,
  // Backend notification-type token used by proactive suggestions. Keeps a
  // notification with this action out of the inbox fallback.
  'ai_proactive_suggestion': Routes.assistant,
};

/// Safe in-app route templates. Dynamic segments start with `:`.
///
/// Kept as plain strings so `core/router` never imports feature route classes;
/// `test/core/router/action_route_mapper_test.dart` locks the list against the
/// declared GoRouter paths.
const List<String> _routeTemplates = <String>[
  '/',
  '/onboarding',
  '/login',
  '/login/oauth/wechat',
  '/login/oauth/qq',
  '/login/oauth/google',
  '/forgot-password',
  '/register',
  '/account',
  '/account/sessions',
  '/account/oauth/wechat',
  '/account/change-email',
  '/account/security-center',
  '/settings',
  '/settings/language',
  '/settings/theme',
  '/settings/more',
  '/settings/more/feature-flags',
  '/settings/notifications',
  '/settings/notifications/sleep',
  '/settings/notifications/dnd',
  '/settings/accessibility',
  '/settings/ai',
  '/settings/ai/local-model',
  '/settings/ai/connectors',
  '/settings/ai/connectors/:id',
  '/settings/ai/skills',
  '/settings/ai/skills/:id',
  '/settings/export',
  '/settings/help',
  '/settings/about',
  '/settings/about/oss-licenses',
  '/settings/about/oss-licenses/:name',
  '/settings/data-storage',
  '/profile',
  '/record',
  '/record/create',
  '/record/quick-entry-settings',
  '/record/quick-entry-settings/reorder',
  '/record/:id',
  '/record/:id/edit',
  '/medicine',
  '/medicine/search',
  '/medicine/detail/:source/:id',
  '/medicine/risk-check',
  '/medicine/dose-confirm',
  '/medicine/reminders/new',
  '/medicine/reminders/:medicineId',
  '/medicine/reminders/:medicineId/edit',
  '/review',
  '/review/review/:eventId',
  '/review/clinic-summary/:token',
  '/mine',
  '/mine/sync/failures',
  '/mine/allergy/new',
  '/mine/allergy/:id/edit',
  '/mine/condition/new',
  '/mine/condition/:id/edit',
  '/mine/medicine/new',
  '/mine/medicine/:id/edit',
  '/notifications',
  '/notifications/:id',
  '/assistant',
  '/scan/barcode',
  '/health-sync',
  '/legal',
  '/legal/:docType',
  '/customize/:surface',
  '/customize/nav',
];

/// Maps a backend action token or a safe in-app path to a GoRouter location.
///
/// Known tokens map to their existing pages. Strings starting with `/` are only
/// accepted when they match an existing app route template (no schemes,
/// authority/`//host`, queries, fragments, traversal or unknown routes).
/// Returns `null` for anything else so callers can keep the current screen.
String? mapActionToRoute(String? action) {
  if (action == null) return null;
  final normalized = action.trim();
  if (normalized.isEmpty) return null;

  final known = _actionRoutes[normalized];
  if (known != null) return known;

  if (!normalized.startsWith('/')) return null;
  return _isSafeInAppPath(normalized) ? normalized : null;
}

bool _isSafeInAppPath(String value) {
  if (value.isEmpty || !value.startsWith('/') || value.startsWith('//')) {
    return false;
  }
  if (RegExp(r'[\s\x00-\x1F\x7F\\]').hasMatch(value)) return false;

  final uri = Uri.tryParse(value);
  if (uri == null) return false;
  if (uri.hasScheme || uri.hasAuthority || uri.hasQuery || uri.hasFragment) {
    return false;
  }
  if (uri.path != value) return false;

  final rawSegments = value == '/' ? <String>[] : value.substring(1).split('/');
  for (final segment in rawSegments) {
    if (segment.isEmpty || segment == '.' || segment == '..') return false;
    final String decoded;
    try {
      decoded = Uri.decodeComponent(segment);
    } on ArgumentError {
      return false;
    }
    if (decoded.isEmpty ||
        decoded == '.' ||
        decoded == '..' ||
        decoded.contains('/') ||
        decoded.contains('\\') ||
        RegExp(r'[\x00-\x1F\x7F]').hasMatch(decoded)) {
      return false;
    }
  }

  final pathSegments = value == '/'
      ? <String>[]
      : value.substring(1).split('/');
  for (final template in _routeTemplates) {
    final templateSegments = template == '/'
        ? <String>[]
        : template.substring(1).split('/');
    if (templateSegments.length != pathSegments.length) continue;
    var matched = true;
    for (var i = 0; i < templateSegments.length; i++) {
      final expected = templateSegments[i];
      if (expected.startsWith(':')) continue;
      if (expected != pathSegments[i]) {
        matched = false;
        break;
      }
    }
    if (matched) return true;
  }
  return false;
}

/// Resolves a notification action + optional payload to a safe in-app route.
///
/// `action` is preferred; only explicit route keys (`route` / `target`) in a
/// map payload are considered, so metadata payloads (`source`, `date`,
/// `ticketId`, …) never become navigation. Unknown or unsafe values yield null.
String? resolveNotificationDestination({
  String? action,
  Object? actionPayload,
}) {
  final direct = mapActionToRoute(action);
  if (direct != null) return direct;

  if (actionPayload is Map) {
    for (final key in const <String>['route', 'target']) {
      final candidate = actionPayload[key];
      if (candidate is String) {
        final resolved = mapActionToRoute(candidate);
        if (resolved != null) return resolved;
      }
    }
  }
  return null;
}
