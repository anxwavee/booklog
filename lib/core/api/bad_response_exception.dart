part of 'api_exception.dart';

final class BadResponseException extends ApiException {
  const BadResponseException(this.message);

  final String message;

  @override
  String toString() => 'BadResponseException($message)';
}
