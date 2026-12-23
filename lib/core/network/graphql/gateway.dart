import 'package:dio/dio.dart';
import 'package:luminous/core/network/contract/error_mapper.dart';
import 'package:luminous/core/network/map_utils.dart';
import 'package:luminous/core/providers/channel.dart';
import 'package:luminous/shared/domain/failure.dart';

/// Thin GraphQL-over-HTTP transport shared by generated-schema callers.
///
/// Successes return the operation's `data` object; HTTP failures reuse the
/// central REST mapper and GraphQL `errors[].extensions` map to the same
/// `LucentFailure` vocabulary used by Problem Details.
class GraphqlGateway {
  GraphqlGateway({required this.dio, this.path = '/api/v1/graphql'});

  final Dio dio;
  final String path;

  Future<Map<String, dynamic>> query(
    String document, {
    Map<String, dynamic>? variables,
    String? operationName,
  }) async {
    final payload = <String, dynamic>{'query': document};
    if (operationName != null) payload['operationName'] = operationName;
    if (variables != null) payload['variables'] = variables;
    Response<dynamic> response;
    try {
      response = await dio.post<dynamic>(path, data: payload);
    } on DioException catch (error) {
      throw LucentFailureException(LucentErrorMapper.fromObject(error));
    }

    final body = coerceToStringMap(response.data);
    if (body == null) {
      throw malformedGraphqlPayload('GraphQL response body');
    }
    final errors = body['errors'];
    if (errors is List<dynamic> && errors.isNotEmpty) {
      throw LucentFailureException(_fromGraphqlError(errors.first));
    }
    final data = coerceToStringMap(body['data']);
    if (data == null) {
      throw malformedGraphqlPayload('GraphQL response data');
    }
    return data;
  }
}

/// Extracts one object field from a GraphQL `data` payload or fails with the
/// shared empty-response failure vocabulary.
Map<String, dynamic> requireGraphqlObject(
  Map<String, dynamic> data,
  String field,
) {
  final value = coerceToStringMap(data[field]);
  if (value == null) {
    throw malformedGraphqlPayload('GraphQL field $field');
  }
  return value;
}

LucentFailureException malformedGraphqlPayload(String detail) {
  return LucentFailureException(
    LucentFailure.network(
      message: '$detail is missing or has an invalid shape.',
      networkErrorCode: NetworkErrorCode.emptyResponse,
    ),
  );
}

LucentFailure _fromGraphqlError(Object? error) {
  final map = coerceToStringMap(error) ?? const <String, dynamic>{};
  final extensions =
      coerceToStringMap(map['extensions']) ?? const <String, dynamic>{};
  final code = extensions['code'] is String
      ? extensions['code']! as String
      : null;
  final rawStatus = extensions['status'];
  final statusCode = rawStatus is int ? rawStatus : (code == null ? 500 : 400);
  final message = map['message'] is String
      ? map['message']! as String
      : 'GraphQL request failed';
  final kind = switch ((code, statusCode)) {
    (final code?, _) when code.startsWith('AUTH_') =>
      LucentFailureKind.authentication,
    (_, final status) when status >= 500 => LucentFailureKind.server,
    _ => LucentFailureKind.business,
  };
  final retryAfter = extensions['retryAfter'];
  final errors = coerceToStringMap(extensions['errors']);
  return LucentFailure(
    kind: kind,
    message: message,
    type: extensions['type'] is String ? extensions['type'] as String : null,
    title: extensions['title'] is String ? extensions['title'] as String : null,
    detail: extensions['detail'] is String
        ? extensions['detail'] as String
        : null,
    code: code,
    statusCode: statusCode,
    errors: errors,
    retryable: extensions['retryable'] is bool
        ? extensions['retryable'] as bool
        : null,
    retryAfter: retryAfter is num ? Duration(seconds: retryAfter.ceil()) : null,
    traceId: extensions['traceId'] is String
        ? extensions['traceId'] as String
        : null,
    cause: error,
  );
}
