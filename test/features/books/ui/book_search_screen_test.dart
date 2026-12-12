import 'package:booklog/core/api/api_exception.dart';
import 'package:booklog/features/books/state/book_search_controller.dart';
import 'package:booklog/features/books/ui/book_search_screen.dart';
import 'package:booklog/features/books/data/fake_book_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('the error state shows the status, and Retry loads the books', (
    tester,
  ) async {
    final repository = FakeBookRepository(failWith: const ServerException(503));
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => BookSearchController(repository)..search('jane'),
        child: const MaterialApp(home: BookSearchScreen()),
      ),
    );
    await tester.pump();

    expect(find.text('Server error (503). Try again.'), findsOneWidget);

    repository.failWith = null;
    await tester.tap(find.text('Retry'));
    await tester.pump();
    await tester.pump();

    expect(find.text('Jane Eyre'), findsOneWidget);
    expect(find.text('Retry'), findsNothing);
  });
}
