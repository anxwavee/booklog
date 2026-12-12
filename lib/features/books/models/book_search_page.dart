import '../../../core/api/json_read.dart';
import 'book_summary.dart';

class BookSearchPage {
  const BookSearchPage({required this.numFound, required this.books});

  factory BookSearchPage.fromJson(Map<String, dynamic> json) {
    final books = <BookSummary>[];
    for (final item in json.readList('docs')) {
      if (item is! Map<String, dynamic>) throw const FormatException('docs[]');
      books.add(BookSummary.fromJson(item));
    }
    return BookSearchPage(numFound: json.readInt('numFound'), books: books);
  }

  final int numFound;
  final List<BookSummary> books;

  Map<String, dynamic> toJson() => {
    'numFound': numFound,
    'docs': [for (final book in books) book.toJson()],
  };

  BookSearchPage copyWith({int? numFound, List<BookSummary>? books}) {
    return BookSearchPage(
      numFound: numFound ?? this.numFound,
      books: books ?? this.books,
    );
  }
}
