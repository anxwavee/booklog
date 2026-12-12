part of 'api_exception.dart';

final class ServerException extends ApiException {
  const ServerException(this.statusCode);

  final int statusCode;

  @override
  String toString() => 'ServerException($statusCode)';
}
