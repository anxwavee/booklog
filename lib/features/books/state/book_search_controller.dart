import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/api/api_exception.dart';
import '../data/book_repository.dart';
import '../models/book_summary.dart';

class BookSearchController extends ChangeNotifier {
  BookSearchController(
    this._repository, {
    this.debounce = const Duration(milliseconds: 400),
  });

  final BookRepository _repository;
  final Duration debounce;

  List<BookSummary> _books = const [];
  bool _isLoading = false;
  ApiException? _error;
  bool _isStale = false;
  DateTime? _savedAt;
  String _query = '';
  Timer? _debounceTimer;
  bool _disposed = false;

  List<BookSummary> get books => _books;
  bool get isLoading => _isLoading;
  ApiException? get error => _error;
  bool get isStale => _isStale;
  DateTime? get savedAt => _savedAt;
  String get query => _query;

  void onQueryChanged(String query) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(debounce, () {
      unawaited(search(query));
    });
  }

  Future<void> search(String query) {
    _debounceTimer?.cancel();
    _query = query.trim();
    return load();
  }

  Future<void> refresh() => load();

  Future<void> load() async {
    final requested = _query;
    if (requested.isEmpty) {
      _books = const [];
      _error = null;
      _isLoading = false;
      _isStale = false;
      _notify();
      return;
    }
    _isLoading = true;
    _error = null;
    _notify();
    try {
      final result = await _repository.search(requested);
      if (requested != _query) return;
      _books = result.page.books;
      _isStale = result.isStale;
      _savedAt = result.savedAt;
    } on ApiException catch (e) {
      if (requested != _query) return;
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
    _debounceTimer?.cancel();
    super.dispose();
  }
}
