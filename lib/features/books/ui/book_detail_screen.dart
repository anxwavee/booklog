import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../state/book_detail_controller.dart';
import 'book_details.dart';

class BookDetailScreen extends StatelessWidget {
  const BookDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<BookDetailController>();
    return Scaffold(
      appBar: AppBar(title: Text(controller.book.title)),
      body: _body(controller),
    );
  }

  Widget _body(BookDetailController controller) {
    final work = controller.work;
    final error = controller.error;
    if (work != null) return BookDetails(book: controller.book, work: work);
    if (error != null) return ErrorView(error: error, onRetry: controller.load);
    return const LoadingView();
  }
}
