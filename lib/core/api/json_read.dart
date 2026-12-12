extension JsonRead on Map<String, dynamic> {
  String readString(String key) {
    final value = this[key];
    if (value is String) return value;
    throw FormatException(key);
  }

  String? readStringOrNull(String key) {
    final value = this[key];
    if (value == null) return null;
    if (value is String) return value;
    throw FormatException(key);
  }

  int readInt(String key) {
    final value = this[key];
    if (value is num) return value.toInt();
    throw FormatException(key);
  }

  int? readIntOrNull(String key) {
    final value = this[key];
    if (value == null) return null;
    if (value is num) return value.toInt();
    throw FormatException(key);
  }

  DateTime readDate(String key) {
    final text = readString(key);
    try {
      return DateTime.parse(text);
    } on FormatException {
      throw FormatException(key);
    }
  }

  Map<String, dynamic> readObject(String key) {
    final value = this[key];
    if (value is Map<String, dynamic>) return value;
    throw FormatException(key);
  }

  Map<String, dynamic>? readObjectOrNull(String key) {
    final value = this[key];
    if (value == null) return null;
    if (value is Map<String, dynamic>) return value;
    throw FormatException(key);
  }

  List<dynamic> readList(String key) {
    final value = this[key];
    if (value is List<dynamic>) return value;
    throw FormatException(key);
  }

  List<String> readStringListOrEmpty(String key) {
    final value = this[key];
    if (value == null) return const [];
    if (value is! List<dynamic>) throw FormatException(key);
    final result = <String>[];
    for (final item in value) {
      if (item is! String) throw FormatException('$key[]');
      result.add(item);
    }
    return result;
  }

  List<dynamic> readListOrEmpty(String key) {
    final value = this[key];
    if (value == null) return const [];
    if (value is List<dynamic>) return value;
    throw FormatException(key);
  }
}
