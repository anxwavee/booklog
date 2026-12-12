import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/app/routes.dart';
import '../../diary/models/diary_entry.dart';
import '../../diary/ui/entry_form_args.dart';
import 'book_cover.dart';
import '../models/book_summary.dart';
import '../models/book_work.dart';

class BookDetails extends StatelessWidget {
  const BookDetails({super.key, required this.book, required this.work});

  final BookSummary book;
  final BookWork work;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BookCover(url: book.coverUrl(), width: 110),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(work.title, style: text.titleLarge),
                  const SizedBox(height: 4),
                  Text(book.subtitle),
                  if (book.editionCount != null)
                    Text(
                      '${book.editionCount} editions',
                      style: text.bodySmall,
                    ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(work.description ?? 'No description on Open Library.'),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final subject in work.topSubjects) Chip(label: Text(subject)),
          ],
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => _openPage(context),
          icon: const Icon(Icons.open_in_new),
          label: const Text('Open on Open Library'),
        ),
        const SizedBox(height: 8),
        FilledButton.icon(
          onPressed: () => _log(context),
          icon: const Icon(Icons.edit_note),
          label: const Text('Log this book'),
        ),
      ],
    );
  }

  Future<void> _openPage(BuildContext context) async {
    final uri = book.openLibraryPage;
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (opened || !context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Could not open $uri')));
  }

  Future<void> _log(BuildContext context) async {
    final saved = await Navigator.of(context).pushNamed<DiaryEntry>(
      Routes.entryForm,
      arguments: EntryFormArgs(book: book),
    );
    if (saved == null || !context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Logged ${saved.title}')));
  }
}
