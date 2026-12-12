import '../api/api_exception.dart';

String apiErrorMessage(ApiException error) {
  return switch (error) {
    NoConnectionException() => 'No internet connection.',
    UnauthorizedException() => 'Your session has expired. Sign in again.',
    NotFoundException() => 'Not found. It may have been removed.',
    ClientErrorException(:final statusCode) =>
      'The server rejected the request ($statusCode).',
    ServerException(:final statusCode) =>
      'Server error ($statusCode). Try again.',
    BadResponseException() => 'The server sent data the app cannot read.',
  };
}
