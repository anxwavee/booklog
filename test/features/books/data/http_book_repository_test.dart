import 'dart:convert';
import 'dart:io';

import 'package:booklog/core/api/api_client.dart';
import 'package:booklog/core/api/api_exception.dart';
import 'package:booklog/core/storage/memory_json_cache.dart';
import 'package:booklog/features/books/data/http_book_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

HttpBookRepository repositoryWith(MockClient client) {
  return HttpBookRepository(
    ApiClient(client, host: 'openlibrary.org'),
    MemoryJsonCache(),
  );
}

void main() {
  final searchBody = jsonEncode({
    'numFound': 1,
    'docs': [
      {'key': '/works/OL893414W', 'title': 'Dune'},
    ],
  });

  test('offline, the last good list comes back from the cache', () async {
    var online = true;
    final repository = repositoryWith(
      MockClient((request) async {
        if (!online) throw const SocketException('down');
        return http.Response(searchBody, 200);
      }),
    );

    final fresh = await repository.search('dune');
    online = false;
    final cached = await repository.search('dune');

    expect(fresh.isStale, isFalse);
    expect(cached.isStale, isTrue);
    expect(cached.savedAt, isNotNull);
    expect(cached.page.books.single.title, 'Dune');
  });

  test('offline with no cache, NoConnection reaches the screen', () {
    final repository = repositoryWith(
      MockClient((request) async => throw const SocketException('down')),
    );
    expect(repository.search('dune'), throwsA(isA<NoConnectionException>()));
  });

  test('a redirect record is followed to the real work', () async {
    final repository = repositoryWith(
      MockClient((request) async {
        if (request.url.path == '/works/OLOLDW.json') {
          return http.Response(
            jsonEncode({'key': '/works/OLOLDW', 'location': '/works/OLNEWW'}),
            200,
          );
        }
        return http.Response(
          jsonEncode({'key': '/works/OLNEWW', 'title': 'Dune'}),
          200,
        );
      }),
    );
    final work = await repository.work('/works/OLOLDW');
    expect(work.key, '/works/OLNEWW');
  });

  test('a bad field becomes BadResponseException with resource.field', () {
    final repository = repositoryWith(
      MockClient((request) async {
        return http.Response(jsonEncode({'key': '/works/X', 'title': 1}), 200);
      }),
    );
    expect(
      repository.work('/works/X'),
      throwsA(
        isA<BadResponseException>().having(
          (e) => e.message,
          'message',
          'work.title',
        ),
      ),
    );
  });
}
