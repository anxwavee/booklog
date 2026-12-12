import 'package:booklog/features/diary/state/diary_validators.dart';
import 'package:booklog/features/diary/models/reading_status.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a rating is only allowed for a book you have read', () {
    expect(DiaryValidators.rating(4, ReadingStatus.reading), isNotNull);
    expect(DiaryValidators.rating(4, ReadingStatus.read), isNull);
    expect(DiaryValidators.rating(null, ReadingStatus.reading), isNull);
  });

  test('the date cannot be in the future', () {
    final now = DateTime(2026, 12, 12);
    expect(DiaryValidators.loggedOn(DateTime(2026, 12, 13), now), isNotNull);
    expect(DiaryValidators.loggedOn(DateTime(2026, 12, 1), now), isNull);
  });

  test('status is required and the review has a limit', () {
    expect(DiaryValidators.status(null), isNotNull);
    expect(DiaryValidators.status(ReadingStatus.read), isNull);
    expect(DiaryValidators.review('x' * 501), isNotNull);
    expect(DiaryValidators.review(''), isNull);
  });
}
