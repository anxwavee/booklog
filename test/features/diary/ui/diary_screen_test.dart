import 'package:booklog/core/api/api_exception.dart';
import 'package:booklog/features/diary/state/diary_controller.dart';
import 'package:booklog/features/diary/ui/diary_screen.dart';
import 'package:booklog/features/diary/data/fake_diary_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('offline shows the error with Retry, and Retry loads the diary', (
    tester,
  ) async {
    final repository = FakeDiaryRepository(
      seed: FakeDiaryRepository.sample,
      failWith: const NoConnectionException(),
    );
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => DiaryController(repository)..load(),
        child: const MaterialApp(home: DiaryScreen()),
      ),
    );
    await tester.pump();

    expect(find.text('No internet connection.'), findsOneWidget);

    repository.failWith = null;
    await tester.tap(find.text('Retry'));
    await tester.pump();
    await tester.pump();

    expect(find.text('Pride and Prejudice'), findsOneWidget);
    expect(find.text('Crime and Punishment'), findsOneWidget);
  });
}
