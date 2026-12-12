import 'book_search_page.dart';

class BookSearchResult {
  const BookSearchResult({
    required this.page,
    this.isStale = false,
    this.savedAt,
  });

  final BookSearchPage page;
  final bool isStale;
  final DateTime? savedAt;
}
