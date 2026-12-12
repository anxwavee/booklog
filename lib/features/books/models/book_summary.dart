import '../../../core/api/json_read.dart';

class BookSummary {
  const BookSummary({
    required this.key,
    required this.title,
    this.authors = const [],
    this.firstPublishYear,
    this.coverId,
    this.editionCount,
  });

  factory BookSummary.fromJson(Map<String, dynamic> json) {
    return BookSummary(
      key: json.readString('key'),
      title: json.readString('title'),
      authors: json.readStringListOrEmpty('author_name'),
      firstPublishYear: json.readIntOrNull('first_publish_year'),
      coverId: json.readIntOrNull('cover_i'),
      editionCount: json.readIntOrNull('edition_count'),
    );
  }

  final String key;
  final String title;
  final List<String> authors;
  final int? firstPublishYear;
  final int? coverId;
  final int? editionCount;

  String get authorLabel =>
      authors.isEmpty ? 'Unknown author' : authors.join(', ');

  String get subtitle {
    final year = firstPublishYear;
    return year == null ? authorLabel : '$authorLabel · $year';
  }

  Uri? coverUrl({String size = 'M'}) {
    final id = coverId;
    if (id == null || id <= 0) return null;
    return Uri.https('covers.openlibrary.org', '/b/id/$id-$size.jpg', {
      'default': 'false',
    });
  }

  Uri get openLibraryPage => Uri.https('openlibrary.org', key);

  Map<String, dynamic> toJson() => {
    'key': key,
    'title': title,
    'author_name': authors,
    if (firstPublishYear != null) 'first_publish_year': firstPublishYear,
    if (coverId != null) 'cover_i': coverId,
    if (editionCount != null) 'edition_count': editionCount,
  };

  BookSummary copyWith({String? title, List<String>? authors, int? coverId}) {
    return BookSummary(
      key: key,
      title: title ?? this.title,
      authors: authors ?? this.authors,
      firstPublishYear: firstPublishYear,
      coverId: coverId ?? this.coverId,
      editionCount: editionCount,
    );
  }
}
