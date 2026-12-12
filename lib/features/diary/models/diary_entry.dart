import '../../../core/api/json_read.dart';
import 'reading_status.dart';

class DiaryEntry {
  const DiaryEntry({
    required this.id,
    required this.bookKey,
    required this.title,
    required this.author,
    required this.status,
    required this.loggedOn,
    this.coverId,
    this.rating,
    this.review = '',
    this.liked = false,
  });

  factory DiaryEntry.fromJson(Map<String, dynamic> json) {
    final rating = json['rating'];
    if (rating != null && rating is! num) throw const FormatException('rating');
    final liked = json['liked'];
    if (liked != null && liked is! bool) throw const FormatException('liked');
    return DiaryEntry(
      id: json.readString('id'),
      bookKey: json.readString('bookKey'),
      title: json.readString('title'),
      author: json.readString('author'),
      status: ReadingStatus.fromName(json.readString('status')),
      loggedOn: json.readDate('loggedOn'),
      coverId: json.readIntOrNull('coverId'),
      rating: rating is num ? rating.toDouble() : null,
      review: json.readStringOrNull('review') ?? '',
      liked: liked is bool && liked,
    );
  }

  final String id;
  final String bookKey;
  final String title;
  final String author;
  final ReadingStatus status;
  final DateTime loggedOn;
  final int? coverId;
  final double? rating;
  final String review;
  final bool liked;

  bool get isRated => rating != null;

  String get ratingLabel {
    final value = rating;
    if (value == null) return '';
    return '★ ${formatRating(value)}';
  }

  static String formatRating(double value) {
    return value == value.roundToDouble()
        ? value.toInt().toString()
        : value.toStringAsFixed(1);
  }

  Uri? get coverUrl {
    final id = coverId;
    if (id == null || id <= 0) return null;
    return Uri.https('covers.openlibrary.org', '/b/id/$id-S.jpg', {
      'default': 'false',
    });
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'bookKey': bookKey,
    'title': title,
    'author': author,
    'status': status.name,
    'loggedOn': loggedOn.toIso8601String(),
    'coverId': coverId,
    'rating': rating,
    'review': review,
    'liked': liked,
  };

  DiaryEntry copyWith({
    String? id,
    ReadingStatus? status,
    DateTime? loggedOn,
    double? rating,
    String? review,
    bool? liked,
  }) {
    return DiaryEntry(
      id: id ?? this.id,
      bookKey: bookKey,
      title: title,
      author: author,
      status: status ?? this.status,
      loggedOn: loggedOn ?? this.loggedOn,
      coverId: coverId,
      rating: rating ?? this.rating,
      review: review ?? this.review,
      liked: liked ?? this.liked,
    );
  }
}
