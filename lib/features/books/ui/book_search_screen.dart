import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/async_list_view.dart';
import '../../../core/widgets/empty_view.dart';
import '../../../core/widgets/stale_banner.dart';
import 'book_grid.dart';
import '../state/book_search_controller.dart';

class BookSearchScreen extends StatefulWidget {
  const BookSearchScreen({super.key});

  @override
  State<BookSearchScreen> createState() => _BookSearchScreenState();
}

class _BookSearchScreenState extends State<BookSearchScreen> {
  final TextEditingController _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<BookSearchController>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Find a book'),
        bottom: _searchField(controller),
      ),
      body: Column(
        children: [
          if (controller.isStale) StaleBanner(savedAt: controller.savedAt),
          if (controller.isLoading && controller.books.isNotEmpty)
            const LinearProgressIndicator(),
          Expanded(
            child: RefreshIndicator(
              onRefresh: controller.refresh,
              child: AsyncListView(
                isLoading: controller.isLoading,
                error: controller.error,
                isEmpty: controller.books.isEmpty,
                onRetry: controller.refresh,
                empty: _emptyView(controller),
                data: BookGrid(books: controller.books),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyView(BookSearchController controller) {
    if (controller.query.isEmpty) {
      return EmptyView(
        message: 'Search for a book by its title or author.',
        actionLabel: 'Try "Dune"',
        onAction: () => _searchFor('Dune'),
      );
    }
    return EmptyView(
      message: 'No books match "${controller.query}".',
      actionLabel: 'Clear the search',
      onAction: () => _searchFor(''),
    );
  }

  PreferredSizeWidget _searchField(BookSearchController controller) {
    return PreferredSize(
      preferredSize: const Size.fromHeight(64),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
        child: TextField(
          controller: _search,
          onChanged: controller.onQueryChanged,
          onSubmitted: controller.search,
          textInputAction: TextInputAction.search,
          onTapOutside: (_) => FocusScope.of(context).unfocus(),
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.search),
            hintText: 'Title or author',
            border: OutlineInputBorder(),
            isDense: true,
          ),
        ),
      ),
    );
  }

  void _searchFor(String text) {
    _search.text = text;
    unawaited(context.read<BookSearchController>().search(text));
  }
}
