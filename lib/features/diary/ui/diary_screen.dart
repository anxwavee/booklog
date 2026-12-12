import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/app/home_shell.dart';
import '../../../core/app/routes.dart';
import '../../../core/widgets/async_list_view.dart';
import '../../../core/widgets/empty_view.dart';
import '../state/diary_controller.dart';
import '../models/diary_entry.dart';
import 'diary_list.dart';
import 'entry_form_args.dart';
import 'status_filter_chips.dart';

class DiaryScreen extends StatelessWidget {
  const DiaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<DiaryController>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('My diary'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(child: Text('${controller.booksRead} read')),
          ),
        ],
      ),
      body: Column(
        children: [
          StatusFilterChips(
            selected: controller.filter,
            onSelected: controller.setFilter,
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: controller.load,
              child: AsyncListView(
                isLoading: controller.isLoading,
                error: controller.error,
                isEmpty: controller.visibleItems.isEmpty,
                onRetry: controller.load,
                empty: _emptyView(context, controller),
                data: DiaryList(
                  items: controller.visibleItems,
                  onOpen: (entry) => _edit(context, entry),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyView(BuildContext context, DiaryController controller) {
    final filter = controller.filter;
    if (filter != null && controller.items.isNotEmpty) {
      return EmptyView(
        message: 'No books marked "${filter.label}".',
        actionLabel: 'Show all',
        onAction: () => controller.setFilter(null),
      );
    }
    return EmptyView(
      message: 'Your diary is empty. Find a book and log it.',
      actionLabel: 'Find a book',
      onAction: () => HomeShell.showBooks(context),
    );
  }

  Future<void> _edit(BuildContext context, DiaryEntry entry) async {
    final saved = await Navigator.of(context).pushNamed<DiaryEntry>(
      Routes.entryForm,
      arguments: EntryFormArgs(existing: entry),
    );
    if (saved == null || !context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Updated ${saved.title}')));
  }
}
