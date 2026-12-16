import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucent_api/lucent_api.dart';
import 'package:luminous/features/settings/data/repositories/notification_preferences.dart';
import 'package:luminous/features/settings/domain/entities/notification_preferences.dart';
import 'package:luminous/shared/domain/failure.dart';

import '../helpers/kv_test_store.dart';
import '../helpers/task_either.dart';

void main() {
  setUp(() {
    KvTestStore.install();
  });

  test('maps the generated GET response into the domain entity', () async {
    final dio = Dio(BaseOptions(baseUrl: 'http://localhost'));
    dio.httpClientAdapter = _JsonAdapter(
      responseData: {
        'isHealthAlertsEnabled': false,
        'isWeeklyInsightEnabled': true,
        'isWaterRemindersEnabled': true,
        'isSleepReminderEnabled': true,
        'sleepBedtimeMinutes': 1380,
        'sleepWakeTimeMinutes': 420,
        'isProactiveAssistantEnabled': false,
        'isDndEnabled': false,
        'dndStartMinutes': null,
        'dndEndMinutes': null,
        'configured': true,
        'updatedAt': '2026-08-20T00:00:00.000Z',
      },
    );
    final repository = LucentNotificationPreferencesRepository(
      api: NotificationPreferencesApi(dio),
      dio: dio,
    );

    final result = await expectTaskRight(repository.getPreferences());

    expect(result.isHealthAlertsEnabled, isFalse);
    expect(result.isWeeklyInsightEnabled, isTrue);
    expect(result.sleepBedtimeMinutes, 1380);
    expect(result.configured, isTrue);
  });

  test(
    'uses raw PATCH JSON when a nullable sleep time must be cleared',
    () async {
      final dio = Dio(BaseOptions(baseUrl: 'http://localhost'));
      final adapter = _JsonAdapter(
        responseData: const {
          'isHealthAlertsEnabled': true,
          'isWeeklyInsightEnabled': false,
          'isWaterRemindersEnabled': true,
          'isSleepReminderEnabled': false,
          'sleepBedtimeMinutes': null,
          'sleepWakeTimeMinutes': null,
          'isProactiveAssistantEnabled': false,
          'isDndEnabled': false,
          'dndStartMinutes': null,
          'dndEndMinutes': null,
          'configured': true,
          'updatedAt': null,
        },
      );
      dio.httpClientAdapter = adapter;
      final repository = LucentNotificationPreferencesRepository(
        api: NotificationPreferencesApi(dio),
        dio: dio,
      );

      await expectTaskRight(
        repository.patchPreferences(
          const NotificationPreferencesPatch(clearSleepBedtime: true),
        ),
      );

      expect(adapter.capturedRequest?.path, '/api/v1/user/notification');
      expect(adapter.capturedRequest?.data, {'sleepBedtimeMinutes': null});
    },
  );

  test('empty GET success body maps to a network Left', () async {
    final dio = Dio(BaseOptions(baseUrl: 'http://localhost'));
    dio.httpClientAdapter = _JsonAdapter();
    final repository = LucentNotificationPreferencesRepository(
      api: NotificationPreferencesApi(dio),
      dio: dio,
    );

    final failure = await expectTaskLeft(repository.getPreferences());

    expect(failure.kind, LucentFailureKind.network);
    expect(failure.networkErrorCode, NetworkErrorCode.emptyResponse);
  });

  test('empty raw PATCH success body maps to a network Left', () async {
    final dio = Dio(BaseOptions(baseUrl: 'http://localhost'));
    dio.httpClientAdapter = _JsonAdapter();
    final repository = LucentNotificationPreferencesRepository(
      api: NotificationPreferencesApi(dio),
      dio: dio,
    );

    final failure = await expectTaskLeft(
      repository.patchPreferences(
        const NotificationPreferencesPatch(clearSleepBedtime: true),
      ),
    );

    expect(failure.kind, LucentFailureKind.network);
    expect(failure.networkErrorCode, NetworkErrorCode.emptyResponse);
  });

  test('404 Problem Details keeps code and status as a Left', () async {
    final dio = Dio(BaseOptions(baseUrl: 'http://localhost'));
    dio.httpClientAdapter = _JsonAdapter(
      statusCode: 404,
      contentType: 'application/problem+json',
      responseData: {
        'type':
            'https://api.lumos.example/problems/'
            'NOTIFICATION_PREFERENCES_NOT_FOUND',
        'title': 'Not found',
        'detail': '通知偏好不存在',
        'code': 'NOTIFICATION_PREFERENCES_NOT_FOUND',
      },
    );
    final repository = LucentNotificationPreferencesRepository(
      api: NotificationPreferencesApi(dio),
      dio: dio,
    );

    final failure = await expectTaskLeft(repository.getPreferences());

    expect(failure.code, 'NOTIFICATION_PREFERENCES_NOT_FOUND');
    expect(failure.statusCode, 404);
    expect(failure.kind, LucentFailureKind.business);
  });
}

class _JsonAdapter implements HttpClientAdapter {
  _JsonAdapter({
    this.responseData,
    this.statusCode = 200,
    this.contentType = 'application/json',
  });

  final Map<String, dynamic>? responseData;
  final int statusCode;
  final String contentType;
  RequestOptions? capturedRequest;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    capturedRequest = options;
    return ResponseBody.fromString(
      // A null body is an empty success response (dio leaves data null).
      responseData == null ? '' : jsonEncode(responseData),
      statusCode,
      headers: {
        Headers.contentTypeHeader: [contentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
