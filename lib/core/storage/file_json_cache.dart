import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import 'json_cache.dart';

class FileJsonCache implements JsonCache {
  FileJsonCache({Future<Directory> Function()? directory})
    : _directory = directory ?? getApplicationDocumentsDirectory;

  final Future<Directory> Function() _directory;

  Future<File> _file(String key) async {
    final directory = await _directory();
    return File('${directory.path}/cache_$key.json');
  }

  @override
  Future<Map<String, dynamic>?> read(String key) async {
    final file = await _file(key);
    if (!await file.exists()) return null;
    try {
      final decoded = jsonDecode(await file.readAsString());
      return decoded is Map<String, dynamic> ? decoded : null;
    } on FormatException {
      return null;
    }
  }

  @override
  Future<void> write(String key, Map<String, dynamic> value) async {
    final file = await _file(key);
    await file.writeAsString(jsonEncode(value));
  }
}
