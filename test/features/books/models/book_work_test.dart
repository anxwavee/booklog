import 'package:booklog/features/books/models/book_work.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> workJson() => {
  'key': '/works/OL893414W',
  'title': 'Dune',
  'description': 'Set on the desert planet Arrakis.',
  'subjects': ['Science fiction', 'Hugo Award Winner'],
  'covers': [11481354, -1],
  'authors': [
    {
      'author': {'key': '/authors/OL79034A'},
      'type': {'key': '/type/author_role'},
    },
  ],
};

void main() {
  test('fromJson reads the nested author objects and drops -1 covers', () {
    final work = BookWork.fromJson(workJson());
    expect(work.authors.single.key, '/authors/OL79034A');
    expect(work.covers, [11481354]);
    expect(work.subjects, hasLength(2));
  });

  test('description can be a string or a {type, value} object', () {
    final json = workJson()
      ..['description'] = {'type': '/type/text', 'value': 'From an object.'};
    expect(BookWork.fromJson(json).description, 'From an object.');
    expect(
      BookWork.fromJson(workJson()..remove('description')).description,
      isNull,
    );
  });

  test('a wrong type throws FormatException naming the field', () {
    final json = workJson()..['description'] = 7;
    expect(
      () => BookWork.fromJson(json),
      throwsA(
        isA<FormatException>().having((e) => e.message, 'field', 'description'),
      ),
    );
  });
}
