import 'api_exception.dart';

Map<String, dynamic> jsonObject(Object? body, String resource) {
  if (body is Map<String, dynamic>) return body;
  throw BadResponseException('$resource: expected a JSON object');
}

List<dynamic> jsonList(Object? body, String resource) {
  if (body is List<dynamic>) return body;
  throw BadResponseException('$resource: expected a JSON list');
}

T parseJson<T>(String resource, T Function() parse) {
  try {
    return parse();
  } on FormatException catch (e) {
    throw BadResponseException('$resource.${e.message}');
  }
}
