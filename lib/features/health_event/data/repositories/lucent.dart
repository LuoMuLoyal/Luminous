import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:lucent_api/lucent_api.dart' as api;
import 'package:luminous/core/network/app_log.dart';
import 'package:luminous/core/network/contract/error_mapper.dart';
import 'package:luminous/core/network/contract/failure.dart';
import 'package:luminous/features/health_event/domain/entities/health_event.dart';
import 'package:luminous/features/health_event/domain/repositories/health_event.dart';
import 'package:luminous/shared/domain/failure.dart';

/// Lucent-backed implementation of [HealthEventRepository].
///
/// Repository boundary: every expected recoverable failure (network, server
/// business failure) is a `TaskEither` Left produced via
/// `LucentErrorMapper.fromObject`; a successful response is a Right. A legal
/// empty history stays a Right. An empty success response body on the list
/// endpoint is a `LucentFailure.network(emptyResponse)` (settings /
/// notification `_requireData` precedent).
///
/// 404 semantics: `fetchActive` / `fetchById` answer 404 when there is no
/// active event / no such event — a normal business state ("未配置可选数据"),
/// kept as `Right(null)` and observed via [appLog] ("记录+继续"); it is
/// not a catch-all — other 4xx/5xx and network errors are rethrown into the
/// mapper and become a Left.
///
/// Transport goes through the typed generated [api.EventsApi] again
/// after the Lucent contract fix. The history list item DTO is the canonical
/// event shape; the per-endpoint detail/active DTOs share its JSON shape and
/// are normalized into it before mapping (same pattern as the record
/// datasource and the pre-raw-Dio typed usage).
///
/// Protocol invariants (kept as recorded `StateError`, mapped to
/// `Left(unknown)` with the cause preserved, scan/medicine pattern): a
/// write/detail response missing the event body (`_mapRequired`), and an
/// unknown enum value (`_mapStatus` / `_mapOutcome` / `_mapCheckInOutcome`).
/// Structurally malformed payloads fail the generated client's checked
/// deserialization and surface here as a `CheckedFromJsonException` /
/// `DioException` (unknown) that the mapper turns into a `Left(unknown)`
/// keeping the cause. Protocol violations on error bodies (non `problem+json`)
/// keep the mapper's `FormatException` which propagates from `.run()`.
class LucentHealthEventRepository implements HealthEventRepository {
  LucentHealthEventRepository({required api.EventsApi apiClient})
    : _api = apiClient;

  final api.EventsApi _api;

  @override
  TaskEither<LucentFailure, HealthEvent?> fetchActive() {
    return TaskEither.tryCatch(() async {
      try {
        final response = await _api.active();
        final dto = response.data;
        // 200 with an empty / JSON-null body: no active event — a normal
        // business state, mapped to Right(null).
        return dto == null ? null : _map(_canonicalNullable(dto));
      } on DioException catch (error) {
        if (error.response?.statusCode == 404) {
          // 文档化语义：无活动事件是正常业务状态（"未配置可选数据保持
          // Right"），404 → Right(null)，观察记录后继续。
          appLog.warning('LucentHealthEventRepository: fetchActive 404, 无活动事件');
          return null;
        }
        rethrow;
      }
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, HealthEvent?> fetchById(String eventId) {
    return TaskEither.tryCatch(() async {
      try {
        final response = await _api.getEvent(id: eventId);
        final dto = response.data;
        return dto == null ? null : _map(_canonical(dto));
      } on DioException catch (error) {
        if (error.response?.statusCode == 404) {
          // 文档化语义：查询不存在的事件详情是正常业务状态 → Right(null)。
          appLog.warning('LucentHealthEventRepository: fetchById 404, 事件不存在');
          return null;
        }
        rethrow;
      }
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, List<HealthEvent>> fetchHistory() {
    return TaskEither.tryCatch(() async {
      final response = await _api.listEvents();
      final dto = _requireData(response.data, operation: 'fetchHistory');
      return dto.items.map(_map).toList(growable: false);
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, HealthEvent> create({
    required String title,
    String? reasonRecordId,
    List<String> currentMedicineIds = const [],
  }) {
    return TaskEither.tryCatch(() async {
      final response = await _api.createEvent(
        createEventRequest: api.CreateEventRequest(
          title: title,
          reasonRecordId: reasonRecordId,
          currentMedicineIds: currentMedicineIds.isEmpty
              ? null
              : List<String>.of(currentMedicineIds),
        ),
      );
      return _mapRequired(response.data);
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, HealthEvent> checkIn({
    required String eventId,
    required String date,
    required HealthEventOutcome outcome,
  }) {
    return TaskEither.tryCatch(() async {
      final response = await _api.upsertCheckIn(
        id: eventId,
        // 日键 wire 形态为纯 YYYY-MM-DD 字符串(方案 A),直接透传调用方入参
        // 字符串;不再经 DateTime 中转(此前 DateTime.parse 会让生成客户端把
        // date.toString() 塞进路径,产出带时间的畸形日键)。
        date: date,
        upsertCheckInRequest: api.UpsertCheckInRequest(
          outcome: _toCheckInApiOutcome(outcome),
        ),
      );
      return _mapRequired(response.data);
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, HealthEvent> end({
    required String eventId,
    required HealthEventOutcome outcome,
  }) {
    return TaskEither.tryCatch(() async {
      final response = await _api.end(
        id: eventId,
        endRequest: api.EndRequest(outcome: _toEndApiOutcome(outcome)),
      );
      return _mapRequired(response.data);
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  /// Extracts a non-null generated-client payload, throwing
  /// [LucentFailure.network] (emptyResponse) when the success body is absent
  /// (settings / notification `_requireData` precedent).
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

  /// Protocol invariant: a write/detail response without event data is not a
  /// valid success. Reported as the failure value the repository returns.
  HealthEvent _mapRequired(api.EventResponse? dto) {
    if (dto == null) {
      appLog.error('LucentHealthEventRepository: 响应缺少事件数据（协议不变量）');
      throw _protocolFailure(
        'Health event response did not include event data.',
        cause: dto,
      );
    }
    return _map(_canonical(dto));
  }

  /// 协议不变量失败的统一出口：与其它 data 层失败一样，抛出的就是仓库要
  /// 返回的 `LucentFailure`（`TaskEither.tryCatch` 把它变成 `Left`）。
  LucentFailure _protocolFailure(String message, {Object? cause}) {
    return LucentFailure.network(
      message: message,
      networkErrorCode: NetworkErrorCode.emptyResponse,
      cause: cause,
    );
  }

  /// Normalizes a per-endpoint event DTO to the canonical list-item DTO
  /// (identical JSON shape).
  api.EventListResponseItems _canonical(api.EventResponse dto) {
    return api.EventListResponseItems.fromJson(dto.toJson());
  }

  /// Normalizes the nullable active-event DTO to the canonical list-item DTO
  /// (identical JSON shape).
  api.EventListResponseItems _canonicalNullable(api.EventNullableResponse dto) {
    return api.EventListResponseItems.fromJson(dto.toJson());
  }

  HealthEvent _map(api.EventListResponseItems dto) {
    final outcome = dto.outcome;
    final checkIn = dto.checkIn;
    return HealthEvent(
      id: dto.id,
      title: dto.title,
      status: _mapStatus(dto.status),
      startedAt: dto.startedAt,
      endedAt: dto.endedAt,
      outcome: outcome == null ? null : _mapOutcome(outcome),
      reasonRecordId: dto.reasonRecordId,
      currentMedicineIds: List<String>.unmodifiable(dto.currentMedicineIds),
      checkIn: checkIn == null ? null : _mapCheckIn(checkIn),
      coverage: HealthEventCoverage(
        checkInCount: dto.coverage.checkInCount,
        firstCheckInDate: dto.coverage.firstCheckInDate,
        lastCheckInDate: dto.coverage.lastCheckInDate,
      ),
    );
  }

  HealthEventCheckIn _mapCheckIn(api.EventListResponseItemsCheckIn dto) {
    return HealthEventCheckIn(
      id: dto.id,
      eventId: dto.eventId,
      date: dto.date,
      outcome: _mapCheckInOutcome(dto.outcome),
      createdAt: dto.createdAt,
      updatedAt: dto.updatedAt,
    );
  }

  HealthEventStatus _mapStatus(api.EventListResponseItemsStatusEnum value) {
    return switch (value) {
      api.EventListResponseItemsStatusEnum.active => HealthEventStatus.active,
      api.EventListResponseItemsStatusEnum.ended => HealthEventStatus.ended,
      api.EventListResponseItemsStatusEnum.unknownDefaultOpenApi =>
        _unknownStatus(value.value),
    };
  }

  /// 协议不变量：未知状态枚举，记录后抛仓库 failure →
  /// `Left(...)`（cause 保留）。
  Never _unknownStatus(String value) {
    appLog.error('LucentHealthEventRepository: 未知健康事件状态 $value');
    throw _protocolFailure('Unknown health event status: $value', cause: value);
  }

  HealthEventOutcome _mapOutcome(api.EventListResponseItemsOutcomeEnum value) {
    return switch (value) {
      api.EventListResponseItemsOutcomeEnum.improved =>
        HealthEventOutcome.improved,
      api.EventListResponseItemsOutcomeEnum.unchanged =>
        HealthEventOutcome.unchanged,
      api.EventListResponseItemsOutcomeEnum.worsened =>
        HealthEventOutcome.worsened,
      api.EventListResponseItemsOutcomeEnum.unknownDefaultOpenApi =>
        _unknownOutcome(value.value),
    };
  }

  /// 协议不变量：未知结果枚举，记录后抛仓库 failure →
  /// `Left(...)`（cause 保留）。
  Never _unknownOutcome(String value) {
    appLog.error('LucentHealthEventRepository: 未知健康事件结果 $value');
    throw _protocolFailure(
      'Unknown health event outcome: $value',
      cause: value,
    );
  }

  HealthEventOutcome _mapCheckInOutcome(
    api.EventListResponseItemsCheckInOutcomeEnum value,
  ) {
    return switch (value) {
      api.EventListResponseItemsCheckInOutcomeEnum.improved =>
        HealthEventOutcome.improved,
      api.EventListResponseItemsCheckInOutcomeEnum.unchanged =>
        HealthEventOutcome.unchanged,
      api.EventListResponseItemsCheckInOutcomeEnum.worsened =>
        HealthEventOutcome.worsened,
      api.EventListResponseItemsCheckInOutcomeEnum.unknownDefaultOpenApi =>
        _unknownOutcome(value.value),
    };
  }

  api.UpsertCheckInRequestOutcomeEnum _toCheckInApiOutcome(
    HealthEventOutcome value,
  ) {
    return switch (value) {
      HealthEventOutcome.improved =>
        api.UpsertCheckInRequestOutcomeEnum.improved,
      HealthEventOutcome.unchanged =>
        api.UpsertCheckInRequestOutcomeEnum.unchanged,
      HealthEventOutcome.worsened =>
        api.UpsertCheckInRequestOutcomeEnum.worsened,
    };
  }

  api.EndRequestOutcomeEnum _toEndApiOutcome(HealthEventOutcome value) {
    return switch (value) {
      HealthEventOutcome.improved => api.EndRequestOutcomeEnum.improved,
      HealthEventOutcome.unchanged => api.EndRequestOutcomeEnum.unchanged,
      HealthEventOutcome.worsened => api.EndRequestOutcomeEnum.worsened,
    };
  }
}
