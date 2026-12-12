import '../models/reading_status.dart';

abstract final class DiaryValidators {
  static String? status(ReadingStatus? value) {
    return value == null ? 'Pick a status' : null;
  }

  static String? rating(double? rating, ReadingStatus? status) {
    if (rating == null) return null;
    if (status != ReadingStatus.read) {
      return 'You can rate a book once you have read it';
    }
    if (rating < 0.5 || rating > 5) return 'Between 0.5 and 5';
    return null;
  }

  static String? review(String? value) {
    final text = value?.trim() ?? '';
    return text.length > 500 ? 'Keep it under 500 characters' : null;
  }

  static String? loggedOn(DateTime? value, DateTime now) {
    if (value == null) return 'Pick the date';
    if (value.isAfter(now)) return 'The date cannot be in the future';
    return null;
  }
}
