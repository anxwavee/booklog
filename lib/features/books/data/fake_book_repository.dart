import '../../../core/api/api_exception.dart';
import '../models/author_ref.dart';
import 'book_repository.dart';
import '../models/book_search_page.dart';
import '../models/book_search_result.dart';
import '../models/book_summary.dart';
import '../models/book_work.dart';

class FakeBookRepository implements BookRepository {
  FakeBookRepository({this.delay = Duration.zero, this.failWith});

  final Duration delay;
  ApiException? failWith;

  static const List<BookSummary> books = [
    BookSummary(
      key: '/works/FAKE1W',
      title: 'Pride and Prejudice',
      authors: ['Jane Austen'],
      firstPublishYear: 1813,
    ),
    BookSummary(
      key: '/works/FAKE2W',
      title: 'Crime and Punishment',
      authors: ['Fyodor Dostoevsky'],
      firstPublishYear: 1866,
    ),
    BookSummary(
      key: '/works/FAKE3W',
      title: 'The Little Prince',
      authors: ['Antoine de Saint-Exupéry'],
      firstPublishYear: 1943,
    ),
    BookSummary(
      key: '/works/FAKE4W',
      title: 'Jane Eyre',
      authors: ['Charlotte Brontë'],
      firstPublishYear: 1847,
    ),
  ];

  @override
  Future<BookSearchResult> search(String query) async {
    await _wait();
    final text = query.trim().toLowerCase();
    final found = [
      for (final book in books)
        if (book.title.toLowerCase().contains(text) ||
            book.authorLabel.toLowerCase().contains(text))
          book,
    ];
    return BookSearchResult(
      page: BookSearchPage(numFound: found.length, books: found),
    );
  }

  @override
  Future<BookWork> work(String key) async {
    await _wait();
    for (final book in books) {
      if (book.key == key) {
        return BookWork(
          key: book.key,
          title: book.title,
          description: 'Sample description of ${book.title} (fake mode).',
          subjects: const ['Fiction', 'Classics', 'Sample data'],
          authors: const [AuthorRef(key: '/authors/FAKE1A')],
        );
      }
    }
    throw const NotFoundException();
  }

  Future<void> _wait() async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    final error = failWith;
    if (error != null) throw error;
  }
}
