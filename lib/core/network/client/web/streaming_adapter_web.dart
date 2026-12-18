import 'package:dio/dio.dart';
import 'package:http/http.dart' as http;
import 'package:luminous/core/network/client/streaming_http_adapter.dart';

/// Flutter Web: streaming fetch-backed adapter for SSE and normal requests.
HttpClientAdapter createStreamingWebHttpClientAdapter() =>
    StreamingHttpClientAdapter(http.Client());
