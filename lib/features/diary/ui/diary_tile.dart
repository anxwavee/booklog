import 'package:flutter/material.dart';

import '../../../core/widgets/date_text.dart';
import '../../books/ui/book_cover.dart';
import '../models/diary_entry.dart';

class DiaryTile extends StatelessWidget {
  const DiaryTile({
    super.key,
    required this.entry,
    required this.isDeleting,
    required this.onTap,
  });

  final DiaryEntry entry;
  final bool isDeleting;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final rating = entry.ratingLabel;
    return ListTile(
      leading: BookCover(url: entry.coverUrl, width: 36),
      title: Text(entry.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        '${entry.author} · ${entry.status.label} · ${shortDate(entry.loggedOn)}'
        '${rating.isEmpty ? '' : '\n$rating'}',
      ),
      isThreeLine: rating.isNotEmpty,
      trailing: _trailing(context),
      onTap: isDeleting ? null : onTap,
    );
  }

  Widget? _trailing(BuildContext context) {
    if (isDeleting) {
      return const SizedBox(
        width: 18,
        height: 18,
        child: CircularProgressIndicator(strokeWidth: 2),
      );
    }
    if (entry.liked) {
      return Icon(Icons.favorite, color: Theme.of(context).colorScheme.error);
    }
    return null;
  }
}
