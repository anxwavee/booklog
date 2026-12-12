import 'package:booklog/features/diary/ui/star_rating_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('tapping a star sets it; tapping it again makes a half star', () {
    expect(StarRatingField.nextRating(null, 4), 4);
    expect(StarRatingField.nextRating(4, 4), 3.5);
    expect(StarRatingField.nextRating(3.5, 4), 4);
    expect(StarRatingField.nextRating(2, 5), 5);
  });

  test('each star shows full, half or empty', () {
    expect(StarRatingField.iconFor(3.5, 3), Icons.star);
    expect(StarRatingField.iconFor(3.5, 4), Icons.star_half);
    expect(StarRatingField.iconFor(3.5, 5), Icons.star_border);
    expect(StarRatingField.iconFor(null, 1), Icons.star_border);
  });
}
