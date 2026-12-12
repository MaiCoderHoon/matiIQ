import 'package:dio/dio.dart';

/// Thin wrapper around [Dio] pointed at the BhoomiIQ backend.
///
/// The base URL comes from a `--dart-define=API_BASE_URL=...` build
/// argument so dev/staging/prod can point at different backends without
/// touching code. Falls back to the local FastAPI dev server.
class ApiClient {
  ApiClient({Dio? dio})
      : dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: const String.fromEnvironment(
                  'API_BASE_URL',
                  defaultValue: 'http://10.0.2.2:8000',
                ),
                connectTimeout: const Duration(seconds: 10),
                receiveTimeout: const Duration(seconds: 10),
              ),
            );

  final Dio dio;

  Future<Response<dynamic>> health() => dio.get('/health');
}
