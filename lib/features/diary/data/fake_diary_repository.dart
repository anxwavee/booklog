import '../../../core/api/api_exception.dart';
import '../models/diary_entry.dart';
import 'diary_repository.dart';
import '../models/reading_status.dart';

class FakeDiaryRepository implements DiaryRepository {
  FakeDiaryRepository({
    List<DiaryEntry>? seed,
    this.delay = Duration.zero,
    this.failWith,
  }) : _items = [...?seed] {
    _nextId = _items.length + 1;
  }

  static final List<DiaryEntry> sample = [
    DiaryEntry(
      id: '1',
      bookKey: '/works/FAKE1W',
      title: 'Pride and Prejudice',
      author: 'Jane Austen',
      status: ReadingStatus.read,
      loggedOn: DateTime.utc(2026, 11, 20),
      rating: 4.5,
      review: 'Witty and warm. Elizabeth is the best.',
      liked: true,
    ),
    DiaryEntry(
      id: '2',
      bookKey: '/works/FAKE2W',
      title: 'Crime and Punishment',
      author: 'Fyodor Dostoevsky',
      status: ReadingStatus.reading,
      loggedOn: DateTime.utc(2026, 12, 5),
    ),
  ];

  final List<DiaryEntry> _items;
  final Duration delay;
  ApiException? failWith;
  late int _nextId;

  @override
  Future<List<DiaryEntry>> getAll() async {
    await _wait();
    return List.unmodifiable(_items);
  }

  @override
  Future<DiaryEntry> getById(String id) async {
    await _wait();
    return _items[_indexOf(id)];
  }

  @override
  Future<DiaryEntry> create(DiaryEntry draft) async {
    await _wait();
    final saved = draft.copyWith(id: '${_nextId++}');
    _items.add(saved);
    return saved;
  }

  @override
  Future<DiaryEntry> update(DiaryEntry entry) async {
    await _wait();
    _items[_indexOf(entry.id)] = entry;
    return entry;
  }

  @override
  Future<void> delete(String id) async {
    await _wait();
    _items.removeAt(_indexOf(id));
  }

  int _indexOf(String id) {
    final index = _items.indexWhere((item) => item.id == id);
    if (index == -1) throw const NotFoundException();
    return index;
  }

  Future<void> _wait() async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    final error = failWith;
    if (error != null) throw error;
  }
}
