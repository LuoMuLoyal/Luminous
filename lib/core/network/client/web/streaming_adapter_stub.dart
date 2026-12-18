import 'package:dio/dio.dart';

/// Non-web platforms keep Dio's native adapter.
HttpClientAdapter? createStreamingWebHttpClientAdapter() => null;
