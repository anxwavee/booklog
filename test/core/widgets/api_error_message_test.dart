import 'package:flutter_test/flutter_test.dart';
import 'package:booklog/core/api/api_exception.dart';
import 'package:booklog/core/widgets/api_error_message.dart';

void main() {
  test('each failure has its own sentence; 5xx shows the status', () {
    expect(
      apiErrorMessage(const NoConnectionException()),
      contains('internet'),
    );
    expect(apiErrorMessage(const ServerException(503)), contains('503'));
    expect(apiErrorMessage(const NotFoundException()), contains('Not found'));
  });
}
