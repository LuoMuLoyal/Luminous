import 'dart:typed_data';

import 'package:collection/collection.dart';
import 'package:dio/dio.dart';
import 'package:lucent_api/lucent_api.dart' as lucent;
import 'package:luminous/core/network/api.dart';
import 'package:luminous/core/network/app_log.dart';
import 'package:luminous/core/network/contract/failure.dart';
import 'package:luminous/core/network/map_utils.dart';
import 'package:luminous/core/network/wire_time.dart';
import 'package:luminous/features/record/domain/entities/candidates.dart';
import 'package:luminous/features/record/domain/entities/inputs.dart';
import 'package:luminous/features/record/domain/entities/record.dart';
import 'package:luminous/features/record/domain/entities/trend_aggregate.dart';

/// Remote data source for daily records.
///
/// Transport only: returns plain `Future` and throws `DioException` /
/// `LucentFailure`; the repository boundary (`LucentDailyRecordRepository`)
/// maps every failure via `LucentErrorMapper.fromObject`. Reads, presign and
/// candidate generation go through the typed generated [lucent.DailyRecordsApi]
/// (responses carry typed DTOs again after the Lucent contract fix). An empty
/// success body is a `LucentFailure.network(emptyResponse)` (today `briefing_remote`
/// / medicine `dose_log_remote` precedent — never a transport exception); a
/// structurally malformed body or a delete status other than 204 is a thrown
/// protocol exception (logged via [appLog] for diagnosability) that
/// surfaces as a `Left(unknown)` at the repository boundary.
///
/// Raw [Dio] is kept only where the typed client cannot express the call:
/// the direct object-storage PUT ([uploadImage], shared through
/// `putPresignedObject`), the partial create/PATCH writes ([create] / [update]
/// send only changed keys with null-means-clear semantics the generated
/// all-optional request DTO cannot distinguish from "unchanged"), and [delete]
/// whose 204 invariant needs the raw status code.
class DailyRecordRemoteDataSource {
  DailyRecordRemoteDataSource({required this.api, required this.dio});

  final lucent.DailyRecordsApi api;
  final Dio dio;

  Future<DailyRecordListData> fetchRecords(
    String date, {
    String? kind,
    int page = 1,
    int pageSize = 50,
  }) async {
    final response = await api.listDailyRecords(
      date: date,
      kind: kind,
      page: page,
      pageSize: pageSize,
    );
    final dto = _requireData(response.data, operation: 'fetchRecords');
    return DailyRecordListData(
      items: dto.items.map(_toItem).toList(growable: false),
      total: dto.total,
    );
  }

  Future<DailyRecordSummaryData> fetchSummary(String date) async {
    final response = await api.summary(date: date);
    final dto = _requireData(response.data, operation: 'fetchSummary');
    return DailyRecordSummaryData(
      summaries: dto.summaries.mapIndexed((_, s) {
        final latest = s.latest;
        return DailyRecordSummary(
          kind: _parseKind(s.kind.value),
          count: s.count,
          latest: latest == null ? null : _toItem(_canonicalLatest(latest)),
        );
      }).toList(),
    );
  }

  /// Fetches the server-side per-kind trend aggregate for the trailing window
  /// ending on [date] (`YYYY-MM-DD`).
  Future<RecordTrendReport> fetchTrends({
    required String date,
    required RecordTrendPeriod period,
  }) async {
    final response = await api.getDailyRecordTrends(
      date: date,
      period: period.name,
    );
    final dto = _requireData(response.data, operation: 'fetchTrends');
    return _toTrendReport(dto);
  }

  Future<DailyRecordItem> get(String id) async {
    final response = await api.getDailyRecord(id: id);
    final dto = _requireData(response.data, operation: 'get');
    return _toItem(_canonicalResponse(dto));
  }

  Future<DailyRecordAttachmentInput> uploadImage(
    DailyRecordImageUploadInput input,
  ) async {
    // The daily-records endpoint is a domain-specific presign (its own object
    // key prefix), so it stays; only the direct-to-storage PUT is shared with
    // every other upload path.
    final presignResponse = await api.createImageUpload(
      createImageUploadRequest: lucent.CreateImageUploadRequest(
        contentType: input.contentType,
        sizeBytes: input.sizeBytes,
        fileName: input.fileName,
      ),
    );
    final upload = PresignedUpload.fromDailyRecordImageUpload(
      _requireData(presignResponse.data, operation: 'uploadImage'),
    );

    await putPresignedObject(
      dio,
      upload: upload,
      bytes: Uint8List.fromList(input.bytes),
      contentType: input.contentType,
      sizeBytes: input.sizeBytes,
    );

    return DailyRecordAttachmentInput(
      objectKey: upload.objectKey,
      bucket: upload.bucket,
      provider: upload.provider,
      fileName: input.fileName,
      contentType: input.contentType,
      sizeBytes: input.sizeBytes,
      publicUrl: _asStringOrNull(upload.publicUrl),
    );
  }

  Future<DailyRecordCandidateResult> generateCandidates({
    required String text,
    required String occurredAt,
  }) async {
    final response = await api.generateCandidates(
      generateCandidatesRequest: lucent.GenerateCandidatesRequest(
        text: text,
        // 候选基准日与 record occurredAt 同属日键 wire 契约(String,
        // YYYY-MM-DD),调用方传参即"生成哪一天候选"的纯日期字符串,直传
        // 不经 DateTime 中转。
        occurredAt: occurredAt,
      ),
    );
    final dto = _requireData(response.data, operation: 'generateCandidates');
    return DailyRecordCandidateResult(
      locale: dto.locale,
      generatedAt: dto.generatedAt,
      confirmationHint: dto.confirmationHint,
      items: dto.items.map(_toCandidateItem).toList(growable: false),
    );
  }

  Future<DailyRecordItem> create(DailyRecordCreateInput input) async {
    final payload = <String, dynamic>{
      'kind': input.kind.name,
      'occurredAt': input.occurredAt,
    };
    _putIfNotNull(payload, 'occurredTime', input.occurredTime);
    _putIfNotNull(payload, 'title', input.title);
    _putIfNotNull(payload, 'value', input.value);
    _putIfNotNull(payload, 'unit', input.unit);
    _putIfNotNull(payload, 'note', input.note);
    _putIfNotNull(payload, 'source', input.source);
    _putIfNotNull(payload, 'payload', input.payload);
    if (input.attachments.isNotEmpty) {
      payload['attachments'] = input.attachments
          .map(_attachmentToJson)
          .toList();
    }

    return _write('POST', LucentApiPaths.dailyRecords, payload);
  }

  Future<DailyRecordItem> update(
    String id,
    DailyRecordUpdateInput input,
  ) async {
    final payload = <String, dynamic>{};
    _putIfChanged(
      payload,
      'kind',
      input.kind,
      (v) => (v as DailyRecordKind).name,
    );
    _putIfChanged<String?>(
      payload,
      'occurredAt',
      input.occurredAt,
      (v) => v as String?,
    );
    _putIfChanged<String?>(
      payload,
      'occurredTime',
      input.occurredTime,
      (v) => v as String?,
    );
    _putIfChanged<String?>(payload, 'title', input.title, (v) => v as String?);
    _putIfChanged<String?>(payload, 'value', input.value, (v) => v as String?);
    _putIfChanged<String?>(payload, 'unit', input.unit, (v) => v as String?);
    _putIfChanged<String?>(payload, 'note', input.note, (v) => v as String?);
    _putIfChanged<Map<String, dynamic>?>(
      payload,
      'payload',
      input.payload,
      (v) => v as Map<String, dynamic>?,
    );
    _putIfChanged<List<Map<String, dynamic>>>(
      payload,
      'attachments',
      input.attachments,
      (v) => (v as List<DailyRecordAttachmentInput>)
          .map(_attachmentToJson)
          .toList(),
    );

    return _write('PATCH', LucentApiPaths.dailyRecord(id), payload);
  }

  Future<void> delete(String id) async {
    final response = await dio.request<Object>(
      LucentApiPaths.dailyRecord(id),
      options: Options(method: 'DELETE', contentType: Headers.jsonContentType),
    );

    if (response.statusCode != 204) {
      // Protocol invariant: a delete that did not return 204 is a structural
      // mismatch, logged for diagnosability and reported as the failure the
      // repository returns (Left with a preserved cause).
      appLog.error(
        'DailyRecordRemoteDataSource.delete: expected 204, got '
        '${response.statusCode}.',
      );
      throw LucentFailure.network(
        message: 'Daily record delete returned ${response.statusCode}.',
        networkErrorCode: NetworkErrorCode.badResponse,
        cause: response.statusCode,
      );
    }
  }

  /// Maps a raw create/update/get JSON body into the domain entity.
  ///
  /// Create/update resolve to the same record resource shape as the list
  /// item; the generated list-item DTO is the canonical record shape. Public
  /// so offline replay decodes the replayed response through the same mapping.
  DailyRecordItem parseItemResponse(Object? data) {
    final body = coerceToStringMap(data);
    if (body == null) {
      throw LucentFailure.network(
        message: 'Daily record response is empty.',
        networkErrorCode: NetworkErrorCode.emptyResponse,
      );
    }
    return _toItem(lucent.DailyRecordListResponseItems.fromJson(body));
  }

  Future<DailyRecordItem> _write(
    String method,
    String path,
    Map<String, dynamic>? payload,
  ) async {
    final response = await dio.request<Object>(
      path,
      data: payload,
      options: Options(method: method, contentType: Headers.jsonContentType),
    );
    return parseItemResponse(response.data);
  }

  /// Extracts a non-null generated-client payload, throwing
  /// [LucentFailure.network] (emptyResponse) when the success body is absent.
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

  /// Re-typed as the canonical list-item DTO. The contract splits the record
  /// resource into per-endpoint classes that share one JSON shape (see
  /// [lucent.DailyRecordListResponseItems]), so summary/detail payloads
  /// are normalized to it before mapping.
  RecordTrendReport _toTrendReport(lucent.DailyRecordTrendsResponse dto) {
    final period = switch (dto.period) {
      lucent.DailyRecordTrendsResponsePeriodEnum.week => RecordTrendPeriod.week,
      lucent.DailyRecordTrendsResponsePeriodEnum.month =>
        RecordTrendPeriod.month,
      lucent.DailyRecordTrendsResponsePeriodEnum.unknownDefaultOpenApi =>
        throw const FormatException('Unknown daily record trend period'),
    };
    return RecordTrendReport(
      period: period,
      windowStart: _parseTrendDate(dto.windowStart),
      windowEnd: _parseTrendDate(dto.windowEnd),
      previousWindowStart: _parseTrendDate(dto.previousWindowStart),
      previousWindowEnd: _parseTrendDate(dto.previousWindowEnd),
      aggregates: dto.aggregates
          .map(
            (aggregate) => RecordTrendAggregate(
              kind: _parseKind(aggregate.kind.value),
              points: aggregate.points
                  .map(
                    (point) => RecordDailyPoint(
                      date: _parseTrendDate(point.date),
                      recorded: point.recorded,
                      value: point.value?.toDouble(),
                    ),
                  )
                  .toList(growable: false),
              recordedDays: aggregate.recordedDays,
              mean: aggregate.mean?.toDouble(),
              previousMean: aggregate.previousMean?.toDouble(),
              delta: aggregate.delta?.toDouble(),
            ),
          )
          .toList(growable: false),
    );
  }

  DateTime _parseTrendDate(String value) {
    final parsed = parseDateTimeOrNull(value);
    if (parsed == null) {
      throw FormatException('Invalid daily record trend date: $value');
    }
    return DateTime(parsed.year, parsed.month, parsed.day);
  }

  DailyRecordItem _toItem(lucent.DailyRecordListResponseItems item) {
    return DailyRecordItem(
      id: item.id,
      kind: _parseKind(item.kind.value),
      occurredAt: item.occurredAt,
      occurredTime: _asStringOrNull(item.occurredTime),
      title: item.title,
      value: item.value,
      unit: item.unit,
      note: item.note,
      source: item.source_,
      payload: _parsePayload(item.payload),
      mealAnalysisStatus: _asStringOrNull(item.mealAnalysisStatus),
      mealAnalysisUpdatedAt: _asStringOrNull(item.mealAnalysisUpdatedAt),
      mealAnalysisFailureReason: _asStringOrNull(
        item.mealAnalysisFailureReason,
      ),
      mealHeadline: _asStringOrNull(item.mealHeadline),
      mealCalorieMin: item.mealCalorieMin?.toInt(),
      mealCalorieMax: item.mealCalorieMax?.toInt(),
      mealCalorieBucket: item.mealCalorieBucket?.value,
      attachments: item.attachments.map(_toAttachment).toList(),
      createdAt: item.createdAt,
      updatedAt: item.updatedAt,
    );
  }

  /// Normalizes the summary `latest` record payload to the canonical list-item
  /// DTO (identical JSON shape).
  lucent.DailyRecordListResponseItems _canonicalLatest(
    lucent.DailyRecordSummaryResponseSummariesLatest item,
  ) {
    return lucent.DailyRecordListResponseItems.fromJson(item.toJson());
  }

  /// Normalizes the get/create/update resource payload to the canonical
  /// list-item DTO (identical JSON shape).
  lucent.DailyRecordListResponseItems _canonicalResponse(
    lucent.DailyRecordResponse item,
  ) {
    return lucent.DailyRecordListResponseItems.fromJson(item.toJson());
  }

  DailyRecordAttachment _toAttachment(
    lucent.DailyRecordListResponseItemsAttachments item,
  ) {
    return DailyRecordAttachment(
      id: item.id,
      kind: _parseAttachmentKind(item.kind.value),
      objectKey: item.objectKey,
      bucket: _asStringOrNull(item.bucket),
      provider: _asStringOrNull(item.provider),
      fileName: _asStringOrNull(item.fileName),
      contentType: _asStringOrNull(item.contentType),
      sizeBytes: _asIntOrNull(item.sizeBytes),
      width: _asIntOrNull(item.width),
      height: _asIntOrNull(item.height),
      publicUrl: _asStringOrNull(item.publicUrl),
      createdAt: item.createdAt,
    );
  }

  DailyRecordCandidateItem _toCandidateItem(
    lucent.DailyRecordCandidateResponseItems item,
  ) {
    return DailyRecordCandidateItem(
      kind: _parseKind(item.kind.value),
      occurredAt: item.occurredAt,
      title: _asStringOrNull(item.title),
      value: _asStringOrNull(item.value),
      unit: _asStringOrNull(item.unit),
      note: _asStringOrNull(item.note),
      payload: _parsePayload(item.payload),
      rationale: item.rationale,
    );
  }

  DailyRecordKind _parseKind(String value) {
    return DailyRecordKind.values.firstWhere(
      (k) => k.name == value,
      orElse: () => DailyRecordKind.note,
    );
  }

  DailyRecordAttachmentKind _parseAttachmentKind(String value) {
    return DailyRecordAttachmentKind.values.firstWhere(
      (k) => k.name == value,
      orElse: () => DailyRecordAttachmentKind.image,
    );
  }

  void _putIfNotNull(Map<String, dynamic> map, String key, Object? value) {
    if (value != null) {
      map[key] = value;
    }
  }

  void _putIfChanged<T>(
    Map<String, dynamic> payload,
    String key,
    Object? value,
    T Function(dynamic v) convert,
  ) {
    if (identical(value, dailyRecordNoChange)) return;
    payload[key] = convert(value);
  }

  Map<String, dynamic> _attachmentToJson(DailyRecordAttachmentInput input) {
    final payload = <String, dynamic>{
      'kind': DailyRecordAttachmentKind.image.name,
      'objectKey': input.objectKey,
    };
    _putIfNotNull(payload, 'bucket', input.bucket);
    _putIfNotNull(payload, 'provider', input.provider);
    _putIfNotNull(payload, 'fileName', input.fileName);
    _putIfNotNull(payload, 'contentType', input.contentType);
    _putIfNotNull(payload, 'sizeBytes', input.sizeBytes);
    _putIfNotNull(payload, 'width', input.width);
    _putIfNotNull(payload, 'height', input.height);
    _putIfNotNull(payload, 'publicUrl', input.publicUrl);
    return payload;
  }

  Map<String, dynamic>? _parsePayload(Object? value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return value.map((k, v) => MapEntry(k.toString(), v));
    return null;
  }

  String? _asStringOrNull(Object? value) {
    final text = value?.toString().trim();
    return text == null || text.isEmpty ? null : text;
  }

  int? _asIntOrNull(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '');
  }
}
