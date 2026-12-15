import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:bhoomiiq/core/api/api_client.dart';
import 'package:dio/dio.dart';

/// A backend that answers from `test/fixtures/backend`, which holds real
/// answers saved by the backend's `scripts/make_app_fixtures.py`.
class FakeBackend implements HttpClientAdapter {
  final requests = <RequestOptions>[];
  final _answers = <String, (int, String)>{};

  final _bytes = <String, (int, Uint8List, String)>{};

  /// True when the phone has no connection.
  bool offline = false;

  /// While set, every request waits for it before the server answers.
  Future<void>? hold;

  late final ApiClient client = ApiClient.withDio(
    Dio(BaseOptions(baseUrl: 'http://backend.test'))..httpClientAdapter = this,
  );

  /// [path] answers with the fixture called [name].
  void fixture(String path, String name, {int status = 200}) {
    final file = File('test/fixtures/backend/$name.json');
    _answers[path] = (status, file.readAsStringSync());
  }

  void json(String path, Object body, {int status = 200}) =>
      _answers[path] = (status, jsonEncode(body));

  /// [path] answers with [body] as it is, such as audio.
  void bytes(
    String path,
    Uint8List body, {
    int status = 200,
    String contentType = 'audio/wav',
  }) => _bytes[path] = (status, body, contentType);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    if (offline) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'offline',
      );
    }
    await hold;
    if (_bytes[options.path] case (final status, final body, final type)) {
      return ResponseBody.fromBytes(
        body,
        status,
        headers: {
          Headers.contentTypeHeader: [type],
        },
      );
    }
    final (status, body) = _answers[options.path] ?? (404, '{}');
    return ResponseBody.fromString(
      body,
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json; charset=utf-8'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
