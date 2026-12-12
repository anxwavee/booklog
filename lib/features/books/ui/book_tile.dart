import 'package:flutter/material.dart';

import '../../../core/app/routes.dart';
import 'book_cover.dart';
import '../models/book_summary.dart';

class BookTile extends StatelessWidget {
  const BookTile({super.key, required this.book});

  final BookSummary book;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: BookCover(url: book.coverUrl(size: 'S'), width: 36),
      title: Text(book.title, maxLines: 2, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        book.subtitle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      onTap: () =>
          Navigator.of(context).pushNamed(Routes.bookDetail, arguments: book),
    );
  }
}
