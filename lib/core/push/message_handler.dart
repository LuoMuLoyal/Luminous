import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminous/core/notifications/local_notification_gateway.dart';
import 'package:luminous/core/push/event_handlers.dart';
import 'package:luminous/core/push/jpush_gateway.dart';
import 'package:luminous/core/router/action_route_mapper.dart';
import 'package:luminous/core/router/app_routes.dart';
import 'package:luminous/core/router/medicine/routes.dart';

export 'package:luminous/core/push/event_handlers.dart';

/// 推送跳转动作。默认空实现（不跳），由组合根
/// （`lib/app/push_handlers.dart`）覆盖成真正的 `appRouterProvider.go`。
///
/// 这样 `core/` 不必反向 import `lib/app/router.dart`——那是主依赖环上的一条边。
final pushNavigateProvider = Provider<void Function(String route)>(
  (ref) => (_) {},
);

/// Maps a remote notification to a safe in-app destination.
///
/// Admin system announcements carry their candidate target in `extras.target`;
/// `extras.action` is only the push category (`system_announcement`). Today
/// analysis pushes currently carry no target, so they keep the home fallback.
String routeForPushEvent(Map<String, dynamic> event) {
  final action = pushActionOf(event);
  final target = pushTargetOf(event);
  if (action == PushAction.systemAnnouncement) {
    return resolveNotificationDestination(action: target) ??
        Routes.notifications;
  }
  if (action == PushAction.todayBriefing) {
    return resolveNotificationDestination(action: target) ?? Routes.home;
  }
  final resolved = resolveNotificationDestination(action: action);
  return resolved ?? Routes.notifications;
}

/// Connects JPush events to the registered [PushEventHandlers] and to the
/// foreground AI-summary stream.
///
/// Core no longer imports `features/notification` or `features/today`; the
/// feature-backed behaviour (unread-count invalidation, today analysis
/// invalidation) is registered by `lib/app/push_handlers.dart`.
class PushMessageHandler {
  PushMessageHandler({
    required this.gateway,
    required this.handlers,
    required this.emitAiSummary,
    required this.navigate,
  });

  final JpushGateway gateway;
  final PushEventHandlers handlers;
  final void Function(Map<String, dynamic> event) emitAiSummary;
  final void Function(String route) navigate;

  StreamSubscription<Map<String, dynamic>>? _receiveSubscription;
  StreamSubscription<Map<String, dynamic>>? _openSubscription;

  void start() {
    if (_receiveSubscription != null) return;
    _receiveSubscription = gateway.receiveEvents.listen(_handleReceiveEvent);
    _openSubscription = gateway.openEvents.listen(handleOpenEvent);
  }

  void _handleReceiveEvent(Map<String, dynamic> event) {
    handlers.onReceive(event);
    if (pushActionOf(event) == PushAction.todayBriefing) {
      emitAiSummary(event);
    }
  }

  /// Public entry point used by [PushCoordinator] for cold-start open events.
  void handleOpenEvent(Map<String, dynamic> event) {
    handlers.onOpen(event);
    navigate(routeForPushEvent(event));
  }

  Future<void> dispose() async {
    await _receiveSubscription?.cancel();
    await _openSubscription?.cancel();
    _receiveSubscription = null;
    _openSubscription = null;
  }
}

final jpushGatewayProvider = Provider<JpushGateway>((ref) {
  return jpushGatewaySingleton;
});

/// The root widget watches this provider to keep event subscriptions alive.
final pushMessageHandlerProvider = Provider<PushMessageHandler>((ref) {
  final handler = PushMessageHandler(
    gateway: ref.watch(jpushGatewayProvider),
    handlers: ref.watch(pushEventHandlersProvider),
    emitAiSummary: (event) => ref.read(digestSinkProvider).add(event),
    navigate: (route) => ref.read(pushNavigateProvider)(route),
  );
  handler.start();
  ref.onDispose(handler.dispose);
  return handler;
});

/// Foreground push events with action `ai_today_summary`.
final briefingPushEventsProvider = StreamProvider<Map<String, dynamic>>((ref) {
  final sink = ref.watch(digestSinkProvider);
  final controller = StreamController<Map<String, dynamic>>.broadcast();
  sink.attach(controller.add);
  ref.onDispose(controller.close);
  return controller.stream;
});

/// Routes local-notification taps through the registered push handlers.
final localNotificationRouterProvider = Provider<void>((ref) {
  final gateway = ref.watch(localNotificationGatewayProvider);
  final subscription = gateway.tapEvents.listen((response) {
    final payload = response.payload;
    if (payload == null || payload.isEmpty) return;

    final Object? decoded;
    try {
      decoded = jsonDecode(payload);
    } on FormatException {
      return;
    }
    if (decoded is! Map<String, dynamic>) return;

    final action = decoded['action'];
    if (action == PushAction.todayBriefing) {
      ref.read(pushEventHandlersProvider).onOpen(decoded);
      ref.read(pushNavigateProvider)(
        routeForPushEvent(<String, dynamic>{'extras': decoded}),
      );
      return;
    }

    final notificationId = response.id;
    final reminderRoute = _reminderDoseRoute(decoded, notificationId);
    if (reminderRoute != null) {
      // Tapping a reminder dismisses it from the tray and lands directly on
      // the dose confirmation surface (no tab root in between).
      if (notificationId != null) {
        unawaited(gateway.cancel(notificationId));
      }
      ref.read(pushNavigateProvider)(reminderRoute);
    }
  });

  ref.onDispose(subscription.cancel);
});

final RegExp _reminderDatePattern = RegExp(r'^\d{4}-\d{2}-\d{2}$');
final RegExp _reminderTimePattern = RegExp(r'^([01]\d|2[0-3]):[0-5]\d$');

/// Builds the dose-confirmation route for a local reminder tap.
///
/// Accepts both the current payload (with `action: medicine_reminder`) and
/// legacy payloads that carried only `reminderId`/`date`/`time`.
String? _reminderDoseRoute(Map<String, dynamic> payload, int? notificationId) {
  final action = payload['action'];
  if (action != null && action != PushAction.medicineReminder) {
    return null;
  }
  final reminderId = payload['reminderId'];
  final date = payload['date'];
  final time = payload['time'];
  if (reminderId is! String ||
      reminderId.isEmpty ||
      date is! String ||
      !_reminderDatePattern.hasMatch(date) ||
      time is! String ||
      !_reminderTimePattern.hasMatch(time)) {
    return null;
  }
  final medicineId = payload['currentMedicineId'];
  return MedicineRoutes.doseConfirm(
    reminderId: reminderId,
    date: date,
    time: time,
    currentMedicineId: medicineId is String ? medicineId : null,
    notificationId: notificationId,
  );
}
