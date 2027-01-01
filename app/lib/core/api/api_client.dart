import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show SynchronousFuture, debugPrint;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app_language.dart';

/// Where the BhoomiIQ backend is, from `--dart-define=API_BASE_URL=...`.
/// Empty, the default, is demo mode: the app uses its scripted data and sends
/// nothing anywhere.
const apiBaseUrl = String.fromEnvironment('API_BASE_URL');

/// Thin wrapper around [Dio] pointed at the BhoomiIQ backend.
class ApiClient {
  ApiClient({required String baseUrl, required String userId})
    : this.withDio(
        Dio(
          BaseOptions(
            baseUrl: baseUrl,
            connectTimeout: const Duration(seconds: 10),
            // A free server that was asleep takes most of a minute to wake,
            // and reading a leaf photo is slow too.
            sendTimeout: const Duration(seconds: 60),
            receiveTimeout: const Duration(seconds: 90),
            // Says which phone is asking, so a farmer sees their own pools.
            headers: {'X-User-Id': userId},
          ),
        ),
      );

  ApiClient.withDio(this.dio);

  final Dio dio;

  Future<Map<String, dynamic>> getMap(
    String path, [
    Map<String, dynamic>? query,
  ]) async {
    final response = await dio.get<Map<String, dynamic>>(
      path,
      queryParameters: query,
    );
    return response.data!;
  }

  Future<List<Map<String, dynamic>>> getList(
    String path, [
    Map<String, dynamic>? query,
  ]) async {
    final response = await dio.get<List<dynamic>>(path, queryParameters: query);
    return response.data!.cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> post(String path, Object body) async {
    final response = await dio.post<Map<String, dynamic>>(path, data: body);
    return response.data!;
  }

  /// Posts [body] and returns the bytes the server sends back, such as audio,
  /// with their content type. A [timeout] shorter than the default stops a
  /// slow server from holding up a caller that has something else to try.
  Future<({Uint8List bytes, String? contentType})> postForBytes(
    String path,
    Object body, {
    Duration? timeout,
  }) async {
    final response = await dio.post<List<int>>(
      path,
      data: body,
      options: Options(
        responseType: ResponseType.bytes,
        receiveTimeout: timeout,
        sendTimeout: timeout,
      ),
    );
    return (
      bytes: Uint8List.fromList(response.data ?? const []),
      contentType: response.headers.value(Headers.contentTypeHeader),
    );
  }
}

/// The backend, or null in demo mode. `main` sets it when the app is built
/// with an [apiBaseUrl]; every repository provider picks its live or its
/// scripted version by it.
final apiClientProvider = Provider<ApiClient?>((ref) => null);

/// Reads `{"english": "Bargarh", "hindi": "बरगढ़"}`, the way the backend sends
/// names. Languages the app does not know are left out.
Map<AppLanguage, String> namesFromJson(Object? json) => {
  if (json is Map)
    for (final language in AppLanguage.values)
      if (json[language.name] case final String name when name.isNotEmpty)
        language: name,
};

/// What the numbers on screen are.
enum DataSource {
  /// Demo mode: scripted inside the app.
  scripted,

  /// A backend that says it serves sample data.
  sampleServer,

  /// A backend with its own database.
  liveServer,

  /// A backend that cannot be reached.
  offline,
}

/// Asks the backend what data it has. Null until it answers.
final dataSourceProvider = FutureProvider<DataSource>((ref) {
  final api = ref.watch(apiClientProvider);
  // Synchronous, so the demo notice is there from the first frame.
  if (api == null) return SynchronousFuture(DataSource.scripted);
  return _askServer(ref, api);
});

Future<DataSource> _askServer(Ref<Object?> ref, ApiClient api) async {
  try {
    final status = await api.getMap('/status');
    ref.refreshAfter(liveRefresh);
    return status['data'] == 'demo'
        ? DataSource.sampleServer
        : DataSource.liveServer;
  } on Exception catch (error) {
    debugPrint('dataSource: $error');
    ref.refreshAfter(retryRefresh);
    return DataSource.offline;
  }
}

/// How long live prices, weather and alerts are kept before they are read
/// again, and how soon a failed read is tried again.
const liveRefresh = Duration(minutes: 10);
const retryRefresh = Duration(seconds: 20);

extension RefreshAfter on Ref<Object?> {
  /// Reads this provider again after [delay]. The old value stays on screen
  /// until the new one is there.
  void refreshAfter(Duration delay) {
    final timer = Timer(delay, invalidateSelf);
    onDispose(timer.cancel);
  }
}

/// Reads live data that goes out of date: again after [liveRefresh], or after
/// [retryRefresh] when it failed, so a phone that was offline recovers by
/// itself. A value that [isSaved] says is a saved copy counts as failed too:
/// it is shown, and the server is soon asked again.
Future<T> readLive<T>(
  Ref<Object?> ref,
  Future<T> Function() read, {
  bool Function(T value)? isSaved,
}) async {
  try {
    final value = await read();
    final saved = isSaved?.call(value) ?? false;
    ref.refreshAfter(saved ? retryRefresh : liveRefresh);
    return value;
  } catch (_) {
    ref.refreshAfter(retryRefresh);
    rethrow;
  }
}
