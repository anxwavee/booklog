import 'dart:convert';

import 'package:booklog/features/diary/models/diary_entry.dart';
import 'package:booklog/features/diary/models/reading_status.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> entryJson() => {
  'id': '3',
  'bookKey': '/works/OL893414W',
  'title': 'Dune',
  'author': 'Frank Herbert',
  'status': 'read',
  'loggedOn': '2026-12-01T00:00:00.000Z',
  'coverId': 11481354,
  'rating': 4,
  'review': 'Spice must flow.',
  'liked': true,
};

void main() {
  test(
    'fromJson reads every field; a whole-number rating becomes a double',
    () {
      final entry = DiaryEntry.fromJson(entryJson());
      expect(entry.status, ReadingStatus.read);
      expect(entry.rating, 4.0);
      expect(entry.liked, isTrue);
      expect(entry.loggedOn, DateTime.utc(2026, 12, 1));
    },
  );

  test('optional fields may be missing or null', () {
    final json = entryJson()
      ..['rating'] = null
      ..remove('coverId')
      ..remove('review')
      ..remove('liked');
    final entry = DiaryEntry.fromJson(json);
    expect(entry.isRated, isFalse);
    expect(entry.coverUrl, isNull);
    expect(entry.review, '');
    expect(entry.liked, isFalse);
  });

  test('a wrong type throws FormatException naming the field', () {
    expect(
      () => DiaryEntry.fromJson(entryJson()..['rating'] = 'great'),
      throwsA(
        isA<FormatException>().having((e) => e.message, 'field', 'rating'),
      ),
    );
    expect(
      () => DiaryEntry.fromJson(entryJson()..['status'] = 'finished'),
      throwsFormatException,
    );
  });

  test('toJson round-trips through fromJson', () {
    final entry = DiaryEntry.fromJson(entryJson());
    final copy = DiaryEntry.fromJson(
      jsonDecode(jsonEncode(entry.toJson())) as Map<String, dynamic>,
    );
    expect(copy.toJson(), entry.toJson());
  });

  test('the rating shows as a number: 4.5, or 4 for whole stars', () {
    expect(
      DiaryEntry.fromJson(entryJson()..['rating'] = 4.5).ratingLabel,
      '★ 4.5',
    );
    expect(DiaryEntry.fromJson(entryJson()).ratingLabel, '★ 4');
  });
}
