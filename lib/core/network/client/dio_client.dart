// ignore_for_file: prefer_initializing_formals

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:lucent_api/lucent_api.dart';
import 'package:luminous/core/network/client/base_url.dart';
import 'package:luminous/core/network/client/interceptors/auth_interceptor.dart';
import 'package:luminous/core/network/client/interceptors/error_interceptor.dart';
import 'package:luminous/core/network/client/interceptors/retry_interceptor.dart';
import 'package:luminous/core/network/client/interceptors/trace_interceptor.dart';
import 'package:luminous/core/network/client/session_store.dart';
import 'package:luminous/core/network/client/web/streaming_adapter.dart';
import 'package:sentry/sentry.dart';
import 'package:sentry_dio/sentry_dio.dart';

/// Thin wrapper over the generated [LucentApi] that exposes individual API
/// clients as property getters, preserving the `.assistant`, `.medicines` etc.
/// access pattern used throughout feature datasources.
class LucentClient {
  LucentClient(this._api);

  final LucentApi _api;

  AccountApi get account => _api.getAccountApi();
  AssistantApi get assistant => _api.getAssistantApi();
  AuthApi get auth => _api.getAuthApi();
  ConnectorsApi get connectors => _api.getConnectorsApi();
  CycleApi get cycle => _api.getCycleApi();
  HabitApi get habit => _api.getHabitApi();
  LabsApi get labs => _api.getLabsApi();
  MedsApi get meds => _api.getMedsApi();
  PlansApi get plans => _api.getPlansApi();
  SkillsApi get skills => _api.getSkillsApi();
  DailyRecordsApi get dailyRecords => _api.getDailyRecordsApi();
  MealApi get meal => _api.getMealApi();
  DataExportApi get dataExport => _api.getDataExportApi();
  DataPortabilityApi get dataPortability => _api.getDataPortabilityApi();
  EnvironmentApi get environment => _api.getEnvironmentApi();
  FilesApi get files => _api.getFilesApi();
  HealthApi get health => _api.getHealthApi();
  EventsApi get events => _api.getEventsApi();
  SafetyApi get safety => _api.getSafetyApi();
  ClinicApi get clinic => _api.getClinicApi();
  LayoutsApi get layouts => _api.getLayoutsApi();
  LegalDocumentsApi get legalDocuments => _api.getLegalDocumentsApi();
  MedicineDoseLogsApi get medicineDoseLogs => _api.getMedicineDoseLogsApi();
  MedicineRemindersApi get medicineReminders => _api.getMedicineRemindersApi();
  MedicinesApi get medicines => _api.getMedicinesApi();
  NotificationPreferencesApi get notificationPreferences =>
      _api.getNotificationPreferencesApi();
  NotificationsApi get notifications => _api.getNotificationsApi();
  PluginsApi get plugins => _api.getPluginsApi();
  ChannelsApi get channels => _api.getChannelsApi();
  // ProductEventsApi was added via the filtered generation path, so the
  // generated LucentApi class has no getter for it yet. Constructing it from
  // the shared Dio is equivalent to the generated getters and keeps the
  // generated client untouched.
  ProductEventsApi get productEvents => ProductEventsApi(_api.dio);
  ReminderDeliveriesApi get reminderDeliveries =>
      _api.getReminderDeliveriesApi();
  TrailsApi get trails => _api.getTrailsApi();
  ReportsApi get reports => _api.getReportsApi();
  ReviewsApi get reviews => _api.getReviewsApi();
  SummaryApi get summary => _api.getSummaryApi();
  RunnersApi get runners => _api.getRunnersApi();
  AppInfoApi get appInfo => _api.getAppInfoApi();
  TodayAnalysisApi get todayAnalysis => _api.getTodayAnalysisApi();
  TodaySuggestionApi get todaySuggestion => _api.getTodaySuggestionApi();
  UserHealthContextApi get userHealthContext => _api.getUserHealthContextApi();
  UserSettingsApi get userSettings => _api.getUserSettingsApi();
  UserModelsApi get userModels => _api.getUserModelsApi();
}

/// Unified entry point for the Luminous Lucent API client.
///
/// Pure Dio instance configuration + interceptor registration; no business logic.
/// Auth refresh, error mapping, and retry strategy are handled by independent interceptors.
class LucentDioClient {
  LucentDioClient({
    required String baseUrl,
    required LucentSessionStore sessionStore,
    String Function()? localeResolver,
    Future<void> Function()? onSessionExpired,
    Dio? dio,
    Iterable<Interceptor> interceptors = const [],
    TraceInterceptor? traceInterceptor,
    void Function(String traceId)? onTraceId,
    HttpClientAdapter? httpClientAdapter,
    Duration connectTimeout = _defaultConnectTimeout,
    Duration receiveTimeout = _defaultReceiveTimeout,
    Duration sendTimeout = _defaultSendTimeout,
  }) : _dio =
           dio ??
           Dio(
             _createBaseOptions(
               baseUrl: baseUrl,
               connectTimeout: connectTimeout,
               receiveTimeout: receiveTimeout,
               sendTimeout: sendTimeout,
             ),
           ) {
    final resolvedAdapter =
        httpClientAdapter ??
        (dio == null ? createStreamingWebHttpClientAdapter() : null);
    if (resolvedAdapter != null) {
      _dio.httpClientAdapter = resolvedAdapter;
    }

    _client = LucentClient(LucentApi(dio: _dio));
    final refreshDio = Dio(
      _createBaseOptions(
        baseUrl: baseUrl,
        connectTimeout: connectTimeout,
        receiveTimeout: receiveTimeout,
        sendTimeout: sendTimeout,
        extraHeaders: const <String, String>{'Accept': 'application/json'},
      ),
    );
    if (resolvedAdapter != null) {
      refreshDio.httpClientAdapter = resolvedAdapter;
    }
    _refreshDio = refreshDio;

    _authInterceptor = AuthInterceptor(
      dio: _dio,
      sessionStore: sessionStore,
      refreshDio: refreshDio,
      localeResolver: localeResolver,
      onSessionExpired: onSessionExpired,
    );

    final skipInjection = _isSentryPropagatingTraceparent();
    _traceInterceptor =
        traceInterceptor ??
        TraceInterceptor(
          onTraceId: onTraceId,
          skipHeaderInjection: skipInjection,
        );
    // The refresh Dio gets its own interceptor instance so token-refresh
    // requests do not overwrite the user-visible lastTraceId (and the
    // lastTraceIdProvider / TraceContext it feeds) with their own trace ids.
    _refreshDio.interceptors.add(
      TraceInterceptor(skipHeaderInjection: skipInjection),
    );

    _dio.interceptors.addAll(<Interceptor>[
      _traceInterceptor,
      ...interceptors,
      _authInterceptor,
      RetryInterceptor(dio: _dio),
      ErrorInterceptor(),
    ]);

    // Sentry distributed tracing: wraps the HTTP adapter / transformer to
    // attach tracing headers (sentry-trace/baggage, plus W3C `traceparent`
    // when options.propagateTraceparent is set) and record request spans
    // under the active route transaction. `captureFailedRequests` stays off —
    // failures are already reported via the Talker→Sentry observer and the
    // framework error handlers. Must run last, after the interceptor chain.
    _dio.addSentry(captureFailedRequests: false);
    _refreshDio.addSentry(captureFailedRequests: false);
  }

  static const Duration _defaultConnectTimeout = Duration(seconds: 10);
  static const Duration _defaultReceiveTimeout = Duration(seconds: 10);
  static const Duration _defaultSendTimeout = Duration(seconds: 10);

  final Dio _dio;
  late final LucentClient _client;
  late final Dio _refreshDio;
  late final AuthInterceptor _authInterceptor;
  late final TraceInterceptor _traceInterceptor;

  static BaseOptions _createBaseOptions({
    required String baseUrl,
    required Duration connectTimeout,
    required Duration receiveTimeout,
    required Duration sendTimeout,
    Map<String, String> extraHeaders = const <String, String>{},
  }) {
    // `BaseOptions` parses `baseUrl` with `Uri.parse` and throws
    // `FormatException` for a scheme-less value (`host:port`), which used to
    // escape from the client provider and break the whole provider graph.
    // The constructor is also reachable from tests and diagnostics with a
    // hand-written URL, so normalize here as the last line of defence rather
    // than trusting every caller.
    final normalized = LucentBaseUrl.normalize(baseUrl);
    if (normalized == null) {
      debugPrint(
        '[LucentDioClient] invalid base URL "$baseUrl"; '
        'falling back to ${LucentBaseUrl.fallback}',
      );
    }
    return BaseOptions(
      baseUrl: normalized ?? LucentBaseUrl.fallback,
      connectTimeout: connectTimeout,
      receiveTimeout: receiveTimeout,
      sendTimeout: sendTimeout,
      contentType: Headers.jsonContentType,
      responseType: ResponseType.json,
      headers: extraHeaders,
    );
  }

  /// The underlying Dio instance. Used by SSE clients and other
  /// callers that need direct access to the configured Dio.
  Dio get dio => _dio;

  /// The generated Lucent API client.
  LucentClient get client => _client;

  /// The latest trace id seen by the trace interceptor, or null before the
  /// first request. Used for diagnostics / error reporting.
  String? get lastTraceId => _traceInterceptor.lastTraceId;

  /// Callback invoked when the session can no longer be refreshed.
  /// Delegates to [AuthInterceptor.onSessionExpired].
  set onSessionExpired(Future<void> Function()? callback) {
    _authInterceptor.onSessionExpired = callback;
  }

  /// Refreshes the session through the shared coalesced refresh path and
  /// returns the fresh tokens (already persisted to the session store).
  ///
  /// Feature code that needs an explicit refresh (the session restore flow)
  /// must go through here rather than calling `POST /auth/refresh` itself: the
  /// backend rotates refresh tokens with single-use semantics, so an explicit
  /// refresh racing the interceptor's automatic 401 refresh makes one of the
  /// two fail with `AUTH_REFRESH_TOKEN_INVALID` and sign the user out of a
  /// session that was still alive.
  ///
  /// Throws [DioException] when the refresh fails, preserving the original
  /// status code and Problem Details body for the caller's error mapping.
  Future<LucentSessionTokens> refreshSession() =>
      _authInterceptor.refreshSession();

  void dispose() {
    _dio.close(force: true);
    _refreshDio.close(force: true);
  }

  /// Returns true when Sentry is initialized and configured to propagate
  /// W3C `traceparent` headers (`propagateTraceparent = true`).
  ///
  /// When Sentry handles traceparent injection via the `sentry_dio` adapter,
  /// the [TraceInterceptor] can skip generating its own random traceparent
  /// to avoid a wasted RNG call and a stale intermediate [lastTraceId].
  ///
  /// Uses only the public [Sentry.isEnabled] flag. `main.dart` always enables
  /// `propagateTraceparent` whenever Sentry is initialized, so the flag is
  /// equivalent here — and unlike `HubAdapter` / `Sentry.currentHub`, it is
  /// covered by the SDK's semver guarantees.
  static bool _isSentryPropagatingTraceparent() {
    try {
      return Sentry.isEnabled;
    } catch (_) {
      return false;
    }
  }
}
