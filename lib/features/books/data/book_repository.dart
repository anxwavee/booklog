import '../models/book_search_result.dart';
import '../models/book_work.dart';

abstract interface class BookRepository {
  Future<BookSearchResult> search(String query);

  Future<BookWork> work(String key);
}
