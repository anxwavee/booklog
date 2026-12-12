import 'package:booklog/core/api/api_exception.dart';
import 'package:booklog/features/diary/state/diary_controller.dart';
import 'package:booklog/features/diary/data/fake_diary_repository.dart';
import 'package:booklog/features/diary/models/reading_status.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  FakeDiaryRepository repository() =>
      FakeDiaryRepository(seed: FakeDiaryRepository.sample);

  test('load shows the entries from the repository', () async {
    final controller = DiaryController(repository());
    await controller.load();
    expect(controller.count, 2);
    expect(controller.booksRead, 1);
    expect(controller.error, isNull);
  });

  test('NoConnection becomes the error state', () async {
    final controller = DiaryController(
      FakeDiaryRepository(failWith: const NoConnectionException()),
    );
    await controller.load();
    expect(controller.error, isA<NoConnectionException>());
    expect(controller.items, isEmpty);
  });

  test('create adds the entry the server returned, with its id', () async {
    final controller = DiaryController(repository());
    await controller.load();
    final draft = FakeDiaryRepository.sample.first.copyWith(id: '');
    final saved = await controller.create(draft);
    expect(saved.id, '3');
    expect(controller.items.last.id, '3');
  });

  test('a failed delete keeps the entry on the list', () async {
    final fake = repository();
    final controller = DiaryController(fake);
    await controller.load();
    fake.failWith = const ServerException(500);
    await expectLater(controller.delete('1'), throwsA(isA<ServerException>()));
    expect(controller.count, 2);
    expect(controller.isDeleting('1'), isFalse);
  });

  test('the filter is a view; the server data is not changed', () async {
    final controller = DiaryController(repository());
    await controller.load();
    controller.setFilter(ReadingStatus.reading);
    expect(controller.visibleItems.single.title, 'Crime and Punishment');
    expect(controller.items, hasLength(2));
  });
}
