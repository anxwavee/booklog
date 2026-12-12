import 'json_cache.dart';

class MemoryJsonCache implements JsonCache {
  final Map<String, Map<String, dynamic>> _entries = {};

  @override
  Future<Map<String, dynamic>?> read(String key) async => _entries[key];

  @override
  Future<void> write(String key, Map<String, dynamic> value) async {
    _entries[key] = value;
  }
}
