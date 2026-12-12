import '../../../core/api/json_read.dart';
import 'author_ref.dart';

class BookWork {
  const BookWork({
    required this.key,
    required this.title,
    this.description,
    this.subjects = const [],
    this.covers = const [],
    this.authors = const [],
  });

  factory BookWork.fromJson(Map<String, dynamic> json) {
    final authors = <AuthorRef>[];
    for (final item in json.readListOrEmpty('authors')) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException('authors[]');
      }
      authors.add(AuthorRef.fromJson(item));
    }
    final covers = <int>[];
    for (final item in json.readListOrEmpty('covers')) {
      if (item is! num) throw const FormatException('covers[]');
      if (item > 0) covers.add(item.toInt());
    }
    return BookWork(
      key: json.readString('key'),
      title: json.readString('title'),
      description: _description(json['description']),
      subjects: json.readStringListOrEmpty('subjects'),
      covers: covers,
      authors: authors,
    );
  }

  final String key;
  final String title;
  final String? description;
  final List<String> subjects;
  final List<int> covers;
  final List<AuthorRef> authors;

  List<String> get topSubjects => subjects.take(8).toList();

  Map<String, dynamic> toJson() => {
    'key': key,
    'title': title,
    if (description != null) 'description': description,
    'subjects': subjects,
    'covers': covers,
    'authors': [for (final author in authors) author.toJson()],
  };

  BookWork copyWith({String? title, String? description}) {
    return BookWork(
      key: key,
      title: title ?? this.title,
      description: description ?? this.description,
      subjects: subjects,
      covers: covers,
      authors: authors,
    );
  }

  static String? _description(Object? value) {
    if (value == null) return null;
    if (value is String) return value;
    if (value is Map<String, dynamic>) return value.readString('value');
    throw const FormatException('description');
  }
}
