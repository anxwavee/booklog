part of 'api_exception.dart';

final class ClientErrorException extends ApiException {
  const ClientErrorException(this.statusCode);

  final int statusCode;

  @override
  String toString() => 'ClientErrorException($statusCode)';
}
