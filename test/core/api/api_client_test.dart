import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:booklog/core/api/api_client.dart';
import 'package:booklog/core/api/api_exception.dart';
import 'package:booklog/core/storage/memory_secure_store.dart';

ApiClient clientAnswering(int status, String body) {
  return ApiClient(
    MockClient((request) async => http.Response(body, status)),
    host: 'example.com',
  );
}

void main() {
  group('ApiClient maps failures to ApiException', () {
    test('404 becomes NotFoundException', () {
      expect(
        clientAnswering(404, '{}').get('/x'),
        throwsA(isA<NotFoundException>()),
      );
    });

    test('500 becomes ServerException with the status', () {
      expect(
        clientAnswering(500, '').get('/x'),
        throwsA(
          isA<ServerException>().having((e) => e.statusCode, 'status', 500),
        ),
      );
    });

    test('401 becomes UnauthorizedException', () {
      expect(
        clientAnswering(401, '').get('/x'),
        throwsA(isA<UnauthorizedException>()),
      );
    });

    test('SocketException becomes NoConnectionException', () {
      final api = ApiClient(
        MockClient((request) async => throw const SocketException('down')),
        host: 'example.com',
      );
      expect(api.get('/x'), throwsA(isA<NoConnectionException>()));
    });

    test('a server that never answers times out as NoConnection', () {
      final api = ApiClient(
        MockClient((request) => Completer<http.Response>().future),
        host: 'example.com',
        timeout: const Duration(milliseconds: 50),
      );
      expect(api.get('/x'), throwsA(isA<NoConnectionException>()));
    });

    test('a body that is not JSON becomes BadResponseException', () {
      expect(
        clientAnswering(200, '<html>').get('/x'),
        throwsA(isA<BadResponseException>()),
      );
    });

    test('POST answered 200 instead of 201 is a bad response', () {
      expect(
        clientAnswering(200, '{}').post('/x', {'a': 1}),
        throwsA(isA<BadResponseException>()),
      );
    });
  });

  group('ApiClient and the token', () {
    test('adds the Bearer header from secure storage', () async {
      final store = MemorySecureStore();
      await store.writeToken('abc');
      http.BaseRequest? sent;
      final api = ApiClient(
        MockClient((request) async {
          sent = request;
          return http.Response('{}', 200);
        }),
        host: 'example.com',
        secureStore: store,
      );
      await api.get('/x');
      expect(sent?.headers['Authorization'], 'Bearer abc');
    });

    test('sends no Authorization header without a store', () async {
      http.BaseRequest? sent;
      final api = ApiClient(
        MockClient((request) async {
          sent = request;
          return http.Response('{}', 200);
        }),
        host: 'example.com',
      );
      await api.get('/x');
      expect(sent?.headers.containsKey('Authorization'), isFalse);
    });
  });
}
