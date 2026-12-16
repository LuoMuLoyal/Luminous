import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminous/features/notification/presentation/providers/notification.dart';

/// Watches app foregrounding and runs the shared notification data
/// invalidation (cache drop + unread refresh + live inbox reload).
final notificationLifecycleInvalidationProvider = Provider<bool>((ref) {
  late final AppLifecycleListener listener;
  listener = AppLifecycleListener(
    onStateChange: (state) {
      if (state == AppLifecycleState.resumed) {
        unawaited(ref.read(notificationInvalidationProvider)());
      }
    },
  );
  ref.onDispose(listener.dispose);
  return true;
});
