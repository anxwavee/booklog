import 'package:flutter/foundation.dart';

import '../../../core/api/api_exception.dart';
import '../models/diary_entry.dart';
import '../data/diary_repository.dart';
import '../models/reading_status.dart';

class DiaryController extends ChangeNotifier {
  DiaryController(this._repository, {ReadingStatus? initialFilter})
    : _filter = initialFilter;

  final DiaryRepository _repository;

  List<DiaryEntry> _items = const [];
  bool _isLoading = false;
  ApiException? _error;
  ReadingStatus? _filter;
  final Set<String> _deleting = {};
  bool _disposed = false;

  List<DiaryEntry> get items => _items;
  bool get isLoading => _isLoading;
  ApiException? get error => _error;
  ReadingStatus? get filter => _filter;
  int get count => _items.length;

  int get booksRead =>
      _items.where((e) => e.status == ReadingStatus.read).length;

  List<DiaryEntry> get visibleItems {
    final filter = _filter;
    if (filter == null) return _items;
    return [
      for (final item in _items)
        if (item.status == filter) item,
    ];
  }

  bool isDeleting(String id) => _deleting.contains(id);

  void setFilter(ReadingStatus? filter) {
    _filter = filter;
    _notify();
  }

  Future<void> load() async {
    _isLoading = true;
    _error = null;
    _notify();
    try {
      _items = await _repository.getAll();
    } on ApiException catch (e) {
      _error = e;
    }
    _isLoading = false;
    _notify();
  }

  Future<DiaryEntry> create(DiaryEntry draft) async {
    final saved = await _repository.create(draft);
    _items = [..._items, saved];
    _notify();
    return saved;
  }

  Future<DiaryEntry> update(DiaryEntry entry) async {
    final saved = await _repository.update(entry);
    _items = [for (final item in _items) item.id == saved.id ? saved : item];
    _notify();
    return saved;
  }

  Future<void> delete(String id) async {
    _deleting.add(id);
    _notify();
    try {
      await _repository.delete(id);
      _items = [
        for (final item in _items)
          if (item.id != id) item,
      ];
    } finally {
      _deleting.remove(id);
      _notify();
    }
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
