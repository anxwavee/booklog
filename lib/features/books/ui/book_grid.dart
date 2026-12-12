import 'package:flutter/material.dart';

import '../models/book_summary.dart';
import 'book_tile.dart';

class BookGrid extends StatelessWidget {
  const BookGrid({super.key, required this.books});

  final List<BookSummary> books;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 600) {
          return GridView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 360,
              mainAxisExtent: 88,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: books.length,
            itemBuilder: (context, index) =>
                Card(child: BookTile(book: books[index])),
          );
        }
        return ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          itemCount: books.length,
          separatorBuilder: (context, index) => const Divider(height: 1),
          itemBuilder: (context, index) => BookTile(book: books[index]),
        );
      },
    );
  }
}
