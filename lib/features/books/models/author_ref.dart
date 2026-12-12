import '../../../core/api/json_read.dart';

class AuthorRef {
  const AuthorRef({required this.key});

  factory AuthorRef.fromJson(Map<String, dynamic> json) {
    return AuthorRef(key: json.readObject('author').readString('key'));
  }

  final String key;

  Map<String, dynamic> toJson() => {
    'author': {'key': key},
  };
}
