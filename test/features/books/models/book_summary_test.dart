import 'dart:convert';

import 'package:booklog/features/books/models/book_search_page.dart';
import 'package:booklog/features/books/models/book_summary.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final searchJson = {
    'numFound': 2,
    'docs': [
      {
        'key': '/works/OL893414W',
        'title': 'Dune',
        'author_name': ['Frank Herbert'],
        'first_publish_year': 1965,
        'cover_i': 11481354,
        'edition_count': 120.0,
      },
      {'key': '/works/OL1W', 'title': 'No Author Book'},
    ],
  };

  test('fromJson reads the search docs, with optional fields', () {
    final page = BookSearchPage.fromJson(searchJson);
    expect(page.numFound, 2);
    final dune = page.books.first;
    expect(dune.subtitle, 'Frank Herbert · 1965');
    expect(dune.editionCount, 120);
    expect(dune.coverUrl()?.path, '/b/id/11481354-M.jpg');
    expect(page.books.last.authorLabel, 'Unknown author');
    expect(page.books.last.coverUrl(), isNull);
  });

  test('a wrong type throws FormatException naming the field', () {
    expect(
      () => BookSummary.fromJson({'key': '/works/X', 'title': 42}),
      throwsA(
        isA<FormatException>().having((e) => e.message, 'field', 'title'),
      ),
    );
  });

  test('toJson round-trips through fromJson', () {
    final page = BookSearchPage.fromJson(searchJson);
    final copy = BookSearchPage.fromJson(
      jsonDecode(jsonEncode(page.toJson())) as Map<String, dynamic>,
    );
    expect(copy.toJson(), page.toJson());
  });
}
