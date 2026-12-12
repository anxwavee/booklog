import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../storage/secure_store.dart';
import 'api_exception.dart';

class ApiClient {
  ApiClient(
    this._client, {
    required this.host,
    this.basePath = '',
    this._secureStore,
    this.timeout = defaultTimeout,
  });

  static const Duration defaultTimeout = Duration(seconds: 10);

  final http.Client _client;
  final String host;
  final String basePath;
  final Duration timeout;
  final SecureStore? _secureStore;

  Future<Object?> get(String path, {Map<String, String>? query}) {
    return _send('GET', path, query: query, expected: const {200});
  }

  Future<Object?> post(
    String path,
    Object body, {
    Set<int> expected = const {201},
  }) {
    return _send('POST', path, body: body, expected: expected);
  }

  Future<Object?> put(String path, Object body) {
    return _send('PUT', path, body: body, expected: const {200});
  }

  Future<void> delete(String path) async {
    await _send('DELETE', path, expected: const {200, 204});
  }

  Future<Object?> _send(
    String method,
    String path, {
    required Set<int> expected,
    Map<String, String>? query,
    Object? body,
  }) async {
    final uri = Uri.https(host, '$basePath$path', query);
    final request = http.Request(method, uri)..headers.addAll(await _headers());
    if (body != null) request.body = jsonEncode(body);
    final stopwatch = Stopwatch()..start();
    final http.Response response;
    try {
      final streamed = await _client.send(request).timeout(timeout);
      response = await http.Response.fromStream(streamed).timeout(timeout);
    } on SocketException {
      throw const NoConnectionException();
    } on TimeoutException {
      throw const NoConnectionException();
    } on http.ClientException {
      throw const NoConnectionException();
    }
    _log(method, uri, response.statusCode, stopwatch.elapsedMilliseconds);
    _check(response.statusCode, expected);
    return _decode(response);
  }

  Future<Map<String, String>> _headers() async {
    final token = await _secureStore?.readToken();
    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  void _check(int status, Set<int> expected) {
    if (status == 401) throw const UnauthorizedException();
    if (status == 404) throw const NotFoundException();
    if (status >= 400 && status < 500) throw ClientErrorException(status);
    if (status >= 500) throw ServerException(status);
    if (!expected.contains(status)) {
      throw BadResponseException('expected $expected, got $status');
    }
  }

  Object? _decode(http.Response response) {
    if (response.bodyBytes.isEmpty) return null;
    try {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw const BadResponseException('the body is not valid JSON');
    }
  }

  void _log(String method, Uri uri, int status, int milliseconds) {
    if (!kDebugMode) return;
    log('$method ${uri.path} -> $status (${milliseconds}ms)', name: 'api');
  }
}
