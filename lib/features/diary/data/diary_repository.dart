import '../models/diary_entry.dart';

abstract interface class DiaryRepository {
  Future<List<DiaryEntry>> getAll();

  Future<DiaryEntry> getById(String id);

  Future<DiaryEntry> create(DiaryEntry draft);

  Future<DiaryEntry> update(DiaryEntry entry);

  Future<void> delete(String id);
}
