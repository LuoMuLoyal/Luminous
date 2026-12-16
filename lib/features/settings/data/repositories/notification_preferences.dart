import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:lucent_api/lucent_api.dart';
import 'package:luminous/core/network/contract/api_paths.dart';
import 'package:luminous/core/network/contract/error_mapper.dart';
import 'package:luminous/core/network/contract/failure.dart';
import 'package:luminous/features/settings/domain/entities/notification_preferences.dart';
import 'package:luminous/features/settings/domain/repositories/notification_preferences.dart';

/// Lucent-backed implementation of [NotificationPreferencesRepository].
///
/// Single implementation of the interface, so it returns `TaskEither`
/// directly (today suggestion datasource precedent). Every expected
/// recoverable failure (network, server business failure) is a Left produced
/// via `LucentErrorMapper.fromObject`; a successful response is a Right.
/// An empty success response body is a `LucentFailure.network(emptyResponse)`
/// (auth `_requireBody` precedent).
class LucentNotificationPreferencesRepository
    implements NotificationPreferencesRepository {
  LucentNotificationPreferencesRepository({
    required this.api,
    required this.dio,
  });

  final NotificationPreferencesApi api;
  final Dio dio;

  @override
  TaskEither<LucentFailure, NotificationPreferences> getPreferences() {
    return TaskEither.tryCatch(() async {
      final response = await api.getNotificationPreferences();
      return _map(
        _requireData(response.data, operation: 'getNotificationPreferences'),
      );
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, NotificationPreferences> patchPreferences(
    NotificationPreferencesPatch patch,
  ) {
    return TaskEither.tryCatch(() async {
      final needsRawNull =
          patch.clearSleepBedtime ||
          patch.clearSleepWakeTime ||
          patch.clearDndStart ||
          patch.clearDndEnd;
      final response = needsRawNull
          ? await dio.patch<Object>(
              LucentApiPaths.notificationPreferences,
              data: patch.toJson(),
            )
          : await api.callPatch(
              patchRequest: PatchRequest(
                isHealthAlertsEnabled: patch.isHealthAlertsEnabled,
                isWeeklyInsightEnabled: patch.isWeeklyInsightEnabled,
                isWaterRemindersEnabled: patch.isWaterRemindersEnabled,
                isSleepReminderEnabled: patch.isSleepReminderEnabled,
                sleepBedtimeMinutes: patch.sleepBedtimeMinutes,
                sleepWakeTimeMinutes: patch.sleepWakeTimeMinutes,
                isProactiveAssistantEnabled: patch.isProactiveAssistantEnabled,
                isDndEnabled: patch.isDndEnabled,
                dndStartMinutes: patch.dndStartMinutes,
                dndEndMinutes: patch.dndEndMinutes,
              ),
            );

      if (response is Response<NotificationSettingsResponse>) {
        return _map(
          _requireData(
            response.data,
            operation: 'patchNotificationPreferences',
          ),
        );
      }

      final raw = response.data;
      if (raw is! Map<String, dynamic>) {
        throw LucentFailure.network(
          message: 'Empty notification preferences response',
          networkErrorCode: NetworkErrorCode.emptyResponse,
        );
      }
      return _map(NotificationSettingsResponse.fromJson(raw));
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  /// Extracts a non-null generated-client payload, throwing
  /// [LucentFailure.network] (emptyResponse) when the success body is absent
  /// (auth `_requireBody` / medicine `dose_log_remote` precedent).
  T _requireData<T>(T? data, {String? operation}) {
    if (data == null) {
      final context = operation != null ? ' ($operation)' : '';
      throw LucentFailure.network(
        message: 'Empty response body$context',
        networkErrorCode: NetworkErrorCode.emptyResponse,
      );
    }
    return data;
  }

  NotificationPreferences _map(NotificationSettingsResponse data) {
    return NotificationPreferences(
      isHealthAlertsEnabled: data.isHealthAlertsEnabled,
      isWeeklyInsightEnabled: data.isWeeklyInsightEnabled,
      isWaterRemindersEnabled: data.isWaterRemindersEnabled,
      isSleepReminderEnabled: data.isSleepReminderEnabled,
      sleepBedtimeMinutes: data.sleepBedtimeMinutes?.toInt(),
      sleepWakeTimeMinutes: data.sleepWakeTimeMinutes?.toInt(),
      isProactiveAssistantEnabled: data.isProactiveAssistantEnabled,
      isDndEnabled: data.isDndEnabled,
      dndStartMinutes: data.dndStartMinutes?.toInt(),
      dndEndMinutes: data.dndEndMinutes?.toInt(),
      configured: data.configured,
      updatedAt: data.updatedAt,
    );
  }
}
