import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:http/http.dart' as http;

/// A Dio [HttpClientAdapter] backed by `package:http`.
///
/// Used on Flutter Web: `dio_web_adapter` uses XHR + `arraybuffer`, which
/// buffers the whole SSE response before exposing any bytes. `package:http`'s
/// browser client is fetch + `ReadableStream`, so response chunks arrive as
/// the server writes them, while Dio's interceptor stack (auth refresh, trace,
/// error mapping) still sits in front of the adapter.
class StreamingHttpClientAdapter implements HttpClientAdapter {
  StreamingHttpClientAdapter(this._client);

  final http.Client _client;
  bool _closed = false;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final request = http.AbortableRequest(
      options.method,
      options.uri,
      abortTrigger: cancelFuture,
    );
    for (final entry in options.headers.entries) {
      final value = entry.value;
      if (value != null) request.headers[entry.key] = value.toString();
    }

    if (requestStream != null) {
      final body = await _collectBytes(requestStream);
      if (body.isNotEmpty) request.bodyBytes = body;
    } else if (options.data case final String text) {
      request.body = text;
    } else if (options.data case final List<int> bytes) {
      request.bodyBytes = bytes;
    }

    try {
      final response = await _client.send(request);
      final headers = <String, List<String>>{};
      response.headers.forEach((name, value) {
        headers[name] = <String>[value];
      });
      return ResponseBody(
        response.stream.map(
          (chunk) => chunk is Uint8List ? chunk : Uint8List.fromList(chunk),
        ),
        response.statusCode,
        headers: headers,
        statusMessage: response.reasonPhrase,
        isRedirect: response.isRedirect,
      );
    } on http.RequestAbortedException catch (error) {
      throw DioException(
        requestOptions: options,
        type: DioExceptionType.cancel,
        error: error,
      );
    } on http.ClientException catch (error) {
      throw DioException(
        requestOptions: options,
        type: DioExceptionType.connectionError,
        message: error.message,
        error: error,
      );
    } on Exception catch (error) {
      throw DioException(
        requestOptions: options,
        type: DioExceptionType.unknown,
        error: error,
      );
    }
  }

  @override
  void close({bool force = false}) {
    if (_closed) return;
    _closed = true;
    _client.close();
  }

  Future<Uint8List> _collectBytes(Stream<Uint8List> stream) async {
    final builder = BytesBuilder(copy: false);
    await for (final chunk in stream) {
      builder.add(chunk);
    }
    return builder.takeBytes();
  }
}
