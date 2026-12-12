import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/api/json_guard.dart';
import '../../../core/api/json_read.dart';
import '../../../core/storage/json_cache.dart';
import 'book_repository.dart';
import '../models/book_search_page.dart';
import '../models/book_search_result.dart';
import '../models/book_work.dart';

class HttpBookRepository implements BookRepository {
  HttpBookRepository(this._api, this._cache);

  static const String _cacheKey = 'last_book_search';
  static const String _fields =
      'key,title,author_name,first_publish_year,cover_i,edition_count';

  final ApiClient _api;
  final JsonCache _cache;

  @override
  Future<BookSearchResult> search(String query) async {
    try {
      final body = await _api.get(
        '/search.json',
        query: {'q': query, 'limit': '20', 'fields': _fields},
      );
      final page = parseJson(
        'search',
        () => BookSearchPage.fromJson(jsonObject(body, 'search')),
      );
      await _cache.write(_cacheKey, {
        'savedAt': DateTime.now().toIso8601String(),
        'page': page.toJson(),
      });
      return BookSearchResult(page: page);
    } on NoConnectionException {
      final cached = await _readCache();
      if (cached == null) rethrow;
      return cached;
    }
  }

  @override
  Future<BookWork> work(String key) async {
    var json = jsonObject(await _api.get('$key.json'), 'work');
    final redirect = json['location'];
    if (redirect is String) {
      json = jsonObject(await _api.get('$redirect.json'), 'work');
    }
    final work = json;
    return parseJson('work', () => BookWork.fromJson(work));
  }

  Future<BookSearchResult?> _readCache() async {
    final json = await _cache.read(_cacheKey);
    if (json == null) return null;
    try {
      return BookSearchResult(
        page: BookSearchPage.fromJson(json.readObject('page')),
        isStale: true,
        savedAt: json.readDate('savedAt'),
      );
    } on FormatException {
      return null;
    }
  }
}
