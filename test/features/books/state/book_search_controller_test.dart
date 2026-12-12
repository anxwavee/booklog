import 'package:booklog/core/api/api_exception.dart';
import 'package:booklog/features/books/state/book_search_controller.dart';
import 'package:booklog/features/books/data/fake_book_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('search shows the books from the repository', () async {
    final controller = BookSearchController(FakeBookRepository());
    await controller.search('  austen ');
    expect(controller.query, 'austen');
    expect(controller.books.single.title, 'Pride and Prejudice');
    expect(controller.error, isNull);
  });

  test('NoConnection becomes the error state, not a crash', () async {
    final controller = BookSearchController(
      FakeBookRepository(failWith: const NoConnectionException()),
    );
    await controller.search('dune');
    expect(controller.error, isA<NoConnectionException>());
    expect(controller.books, isEmpty);
    expect(controller.isLoading, isFalse);
  });

  test('an empty query does not call the server', () async {
    final controller = BookSearchController(
      FakeBookRepository(failWith: const ServerException(500)),
    );
    await controller.search('');
    expect(controller.error, isNull);
    expect(controller.books, isEmpty);
  });
}
