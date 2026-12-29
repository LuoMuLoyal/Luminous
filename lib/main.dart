import 'dart:async';
import 'dart:io' show stderr;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminous/app/bootstrap.dart';
import 'package:luminous/app/composition/overrides.dart';
import 'package:luminous/app/window_manager_setup.dart';
import 'package:luminous/core/database/sync/background.dart';
import 'package:luminous/core/logger/log_level.dart';
import 'package:luminous/core/network/config/env_keys.dart';
import 'package:luminous/core/network/config/env_reader.dart';
import 'package:luminous/core/push/jpush_gateway.dart';
import 'package:luminous/core/storage/kv_store.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

Future<void> main() async {
  // Keep binding initialization in the root zone so that a synchronous
  // failure during init crashes visibly instead of being silently swallowed.
  WidgetsFlutterBinding.ensureInitialized();

  // Open the preference store before any widget reads a preference.
  await _openPreferenceStore();

  // Persist the background callback handle before the app starts scheduling.
  await initializeBackgroundSync();

  // Initialize desktop window management (no-op on web/mobile).
  await initDesktopWindow();

  await _initSentry();

  try {
    await jpushGatewaySingleton.init();
  } catch (error, stackTrace) {
    appTalker.error('JPush initialization failed: $error\n$stackTrace');
  }

  // Catch framework errors (sync errors in widget build / layout / paint).
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    unawaited(
      Sentry.captureException(details.exception, stackTrace: details.stack),
    );
  };

  // Catch uncaught async errors without creating a new zone — avoids
  // "Zone mismatch" between binding init and runApp.
  PlatformDispatcher.instance.onError = (error, stack) {
    unawaited(Sentry.captureException(error, stackTrace: stack));
    return true;
  };

  // Composition root: bind feature implementations to the feature-free core
  // seams (core cannot import features; app/ can import both).
  final root = buildRootContainer();
  runApp(
    UncontrolledProviderScope(container: root, child: const LuminousApp()),
  );
}

/// Initializes Sentry if a DSN is configured.
///
/// When the DSN is empty (e.g. debug builds without Sentry configured),
/// the entire [SentryFlutter.init] call is skipped to avoid any SDK
/// overhead. All [Sentry.captureException] calls are safe no-ops when
/// the SDK has not been initialized.
///
/// If the DSN is non-empty but invalid (e.g. a placeholder URL was
/// accidentally injected), the error is caught and logged so the app
/// can still start — Sentry simply won't be active.
Future<void> _initSentry() async {
  final dsn = EnvReader.string(EnvKey.sentryDsn);
  if (dsn.isEmpty) return;

  try {
    await SentryFlutter.init((options) {
      options.dsn = dsn;
      // Sample critical paths (sync, auth) at 100% so their propagated W3C
      // `traceparent` always carries the sampled flag (`01`) and Lucent's OTel
      // (parent-based sampler) keeps their spans in Jaeger. Non-critical
      // requests are sampled at 10% in release builds to limit battery, network
      // and quota cost; their unsampled traceparent (`sampled=00`) is dropped
      // by the backend sampler by design. Debug builds keep full sampling.
      options.tracesSampler = (context) {
        final name = context.transactionContext.name;
        if (name.contains('/sync/') || name.contains('/auth/')) {
          return 1.0;
        }
        return kReleaseMode ? 0.1 : 1.0;
      };
      // Propagate the W3C `traceparent` header on outgoing requests so the
      // backend OTel SDK continues the same trace — one traceId across
      // Sentry + Jaeger + the help-page "last trace id" display.
      options.propagateTraceparent = true;
      options.attachStacktrace = true;
      options.sendDefaultPii = false;
      // Request-bound errors get their trace context auto-bound by
      // `SentryDioInterceptor`; for errors forwarded by the Talker observer
      // we attach the per-error backend traceId (`trace_id` tag) carried in
      // the hint — no more global "last request" tag.
      options.beforeSend = (event, hint) {
        final traceId = hint.get('trace_id') as String?;
        if (traceId != null && traceId.isNotEmpty) {
          event.tags ??= <String, String>{};
          event.tags!['trace_id'] = traceId;
        }
        return event;
      };
    });
  } catch (e, st) {
    debugPrint(
      '⚠️ Sentry initialization failed (DSN invalid?), '
      'Sentry disabled for this session.\n  Error: $e\n  Stack: $st',
    );
  }
}

/// Opens the preference store, reporting a failure instead of crashing before
/// the first frame.
///
/// `main()` runs before `runApp`, so an exception escaping this point shows up
/// as "double-click does nothing" with no window and — on a release build — no
/// console either. The known trigger is a stale Hive `flock` on the box file
/// (`errno 11`), observed on Ubuntu 26 when the store lived in the shared
/// `$HOME/Documents` root; another root cause would fail the same way, so the
/// log is the only useful artefact either way.
///
/// Failures stay fatal on purpose: the app must not start with a store it
/// cannot persist to (`KvStore.instance` throws exactly so preferences cannot
/// silently appear to reset). The rerun is what turns a stale lock — which the
/// kernel releases when the holder dies — into a clean start.
Future<void> _openPreferenceStore() async {
  try {
    await HiveKvStore.open();
  } catch (error, stackTrace) {
    appTalker.error(
      'Failed to open the preference store at bootstrap: $error\n$stackTrace',
    );
    stderr.writeln(
      'Preference store failed to open: $error\n'
      'The app cannot start without it. If this is a Hive lock error '
      '(errno 11 / EAGAIN), another instance is still running: close it '
      '(pkill -f luminous on Linux) and start again.\n$stackTrace',
    );
    rethrow;
  }
}
