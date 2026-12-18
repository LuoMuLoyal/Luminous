import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:luminous/core/network/client/sse.dart';
import 'package:luminous/core/network/client/streaming_http_adapter.dart';

void main() {
  test(
    'forwards request body and status/headers through the adapter',
    () async {
      http.Request? seen;
      final client = MockClient.streaming((request, bodyStream) async {
        final bytes = await bodyStream.toBytes();
        seen = http.Request(request.method, request.url)
          ..headers.addAll(request.headers)
          ..bodyBytes = bytes;
        return http.StreamedResponse(
          Stream<List<int>>.value('{"ok":true}'.codeUnits),
          201,
          headers: const {'content-type': 'application/json'},
          reasonPhrase: 'Created',
        );
      });
      final dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
        ..httpClientAdapter = StreamingHttpClientAdapter(client);

      final response = await dio.post<Object>(
        '/items',
        data: <String, Object?>{'name': 'Luminous'},
        options: Options(headers: <String, Object?>{'X-Test': '1'}),
      );

      expect(response.statusCode, 201);
      expect(response.statusMessage, 'Created');
      expect(response.data, <String, dynamic>{'ok': true});
      expect(seen?.method, 'POST');
      expect(seen?.url.toString(), 'https://example.test/items');
      expect(seen?.headers['X-Test'], '1');
      expect(seen?.body, '{"name":"Luminous"}');
    },
  );

  test('emits SSE events before the response stream closes', () async {
    final controller = StreamController<List<int>>();
    final client = MockClient.streaming((request, bodyStream) async {
      return http.StreamedResponse(
        controller.stream,
        200,
        headers: const {'content-type': 'text/event-stream'},
      );
    });
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
      ..httpClientAdapter = StreamingHttpClientAdapter(client);

    final events = <LucentSseEvent>[];
    final firstEvent = Completer<LucentSseEvent>();
    final done = Completer<void>();
    final subscription = LucentSseClient(dio: dio)
        .postJson('/stream', body: const {})
        .listen((event) {
          events.add(event);
          if (!firstEvent.isCompleted) firstEvent.complete(event);
        }, onDone: done.complete);

    controller.add('event: chunk\ndata: "first"\n\n'.codeUnits);
    final first = await firstEvent.future.timeout(const Duration(seconds: 2));
    expect(first.event, 'chunk');
    expect(first.data, 'first');
    expect(controller.hasListener, isTrue);

    controller.add('event: done\ndata: {}\n\n'.codeUnits);
    await controller.close();
    await done.future.timeout(const Duration(seconds: 2));
    await subscription.cancel();
    expect(events.map((event) => event.event), <String>['chunk', 'done']);
  });

  test('maps transport failures to Dio connection errors', () async {
    final client = MockClient.streaming(
      (request, bodyStream) async => throw http.ClientException('offline'),
    );
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
      ..httpClientAdapter = StreamingHttpClientAdapter(client);

    await expectLater(
      dio.get<Object>('/broken'),
      throwsA(
        isA<DioException>().having(
          (error) => error.type,
          'type',
          DioExceptionType.connectionError,
        ),
      ),
    );
  });
}
