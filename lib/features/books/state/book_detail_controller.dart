import 'package:flutter/foundation.dart';

import '../../../core/api/api_exception.dart';
import '../data/book_repository.dart';
import '../models/book_summary.dart';
import '../models/book_work.dart';

class BookDetailController extends ChangeNotifier {
  BookDetailController(this._repository, this.book);

  final BookRepository _repository;
  final BookSummary book;

  BookWork? _work;
  bool _isLoading = false;
  ApiException? _error;
  bool _disposed = false;

  BookWork? get work => _work;
  bool get isLoading => _isLoading;
  ApiException? get error => _error;

  Future<void> load() async {
    _isLoading = true;
    _error = null;
    _notify();
    try {
      final work = await _repository.work(book.key);
      if (_disposed) return;
      _work = work;
    } on ApiException catch (e) {
      if (_disposed) return;
      _error = e;
    }
    _isLoading = false;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
