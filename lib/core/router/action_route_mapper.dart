import 'package:luminous/core/router/app_routes.dart';

/// Maps backend action tokens to in-app GoRouter routes.
///
/// Supported tokens:
/// - `today` -> [Routes.home]
/// - `report` -> [Routes.review]
/// - `assistant` -> [Routes.assistant]
/// - `medicine` -> [Routes.medicine]
/// - `record` -> [Routes.record]
/// - `mine` -> [Routes.mine]
/// - `settings` -> [Routes.settings]
/// - Any string starting with `/` is treated as an absolute route and returned as-is.
///
/// Returns `null` if the action is empty or unrecognized, letting callers decide
/// whether to ignore or show a fallback.
String? mapActionToRoute(String? action) {
  if (action == null || action.isEmpty) return null;

  return switch (action) {
    'today' => Routes.home,
    'report' => Routes.review,
    'assistant' => Routes.assistant,
    'medicine' => Routes.medicine,
    'record' => Routes.record,
    'mine' => Routes.mine,
    'settings' => Routes.settings,
    _ => action.startsWith('/') ? action : null,
  };
}


/// Resolves a safe in-app destination from a notification action and its
/// optional payload. Returns null when no trustworthy destination exists.
String? resolveNotificationDestination({
  String? action,
  Object? actionPayload,
}) {
  final direct = mapActionToRoute(action);
  if (direct != null) return direct;
  if (actionPayload is Map) {
    for (final key in const ['route', 'target']) {
      final candidate = actionPayload[key];
      if (candidate is String) {
        final resolved = mapActionToRoute(candidate);
        if (resolved != null) return resolved;
      }
    }
  }
  return null;
}
