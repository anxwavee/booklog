import '../../../core/api/api_client.dart';
import '../../../core/api/json_guard.dart';
import '../models/diary_entry.dart';
import 'diary_repository.dart';

class HttpDiaryRepository implements DiaryRepository {
  HttpDiaryRepository(this._api);

  static const String _path = '/entries';

  final ApiClient _api;

  @override
  Future<List<DiaryEntry>> getAll() async {
    final list = jsonList(await _api.get(_path), 'entries');
    return parseJson('entry', () {
      return [for (final item in list) DiaryEntry.fromJson(_object(item))];
    });
  }

  @override
  Future<DiaryEntry> getById(String id) async {
    return _parseOne(await _api.get('$_path/$id'));
  }

  @override
  Future<DiaryEntry> create(DiaryEntry draft) async {
    final body = draft.toJson()..remove('id');
    return _parseOne(await _api.post(_path, body));
  }

  @override
  Future<DiaryEntry> update(DiaryEntry entry) async {
    return _parseOne(await _api.put('$_path/${entry.id}', entry.toJson()));
  }

  @override
  Future<void> delete(String id) => _api.delete('$_path/$id');

  DiaryEntry _parseOne(Object? body) {
    return parseJson(
      'entry',
      () => DiaryEntry.fromJson(jsonObject(body, 'entry')),
    );
  }

  Map<String, dynamic> _object(Object? item) {
    if (item is Map<String, dynamic>) return item;
    throw const FormatException('item');
  }
}
