import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/widgets/api_error_message.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../state/diary_controller.dart';
import '../models/diary_entry.dart';
import 'diary_tile.dart';

class DiaryList extends StatelessWidget {
  const DiaryList({super.key, required this.items, required this.onOpen});

  final List<DiaryEntry> items;
  final ValueChanged<DiaryEntry> onOpen;

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<DiaryController>();
    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final entry = items[index];
        return Dismissible(
          key: ValueKey(entry.id),
          direction: DismissDirection.endToStart,
          confirmDismiss: (_) => _delete(context, entry),
          background: Container(
            color: Theme.of(context).colorScheme.errorContainer,
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 24),
            child: const Icon(Icons.delete_outline),
          ),
          child: DiaryTile(
            entry: entry,
            isDeleting: controller.isDeleting(entry.id),
            onTap: () => onOpen(entry),
          ),
        );
      },
    );
  }

  Future<bool> _delete(BuildContext context, DiaryEntry entry) async {
    final controller = context.read<DiaryController>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => ConfirmDialog(
        title: 'Delete this entry?',
        message: '${entry.title} will be removed from your diary.',
        confirmLabel: 'Delete',
      ),
    );
    if (confirmed != true) return false;
    try {
      await controller.delete(entry.id);
    } on ApiException catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(apiErrorMessage(e))));
      }
    }
    return false;
  }
}
