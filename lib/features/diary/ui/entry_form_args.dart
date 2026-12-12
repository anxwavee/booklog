import '../../books/models/book_summary.dart';
import '../models/diary_entry.dart';

class EntryFormArgs {
  const EntryFormArgs({this.existing, this.book});

  final DiaryEntry? existing;
  final BookSummary? book;
}
