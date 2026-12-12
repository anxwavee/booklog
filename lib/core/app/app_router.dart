import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/about/ui/about_screen.dart';
import '../../features/auth/ui/login_screen.dart';
import '../../features/books/state/book_detail_controller.dart';
import '../../features/books/ui/book_detail_screen.dart';
import '../../features/books/data/book_repository.dart';
import '../../features/books/models/book_summary.dart';
import '../../features/diary/models/diary_entry.dart';
import '../../features/diary/ui/entry_form_args.dart';
import '../../features/diary/ui/entry_form_screen.dart';
import 'home_shell.dart';
import 'routes.dart';

abstract final class AppRouter {
  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    return switch (settings.name) {
      Routes.login => _page(settings, const LoginScreen()),
      Routes.home => _page(settings, const HomeShell()),
      Routes.about => _page(settings, const AboutScreen()),
      Routes.bookDetail => _bookDetail(settings),
      Routes.entryForm => _entryForm(settings),
      _ => null,
    };
  }

  static Route<void> _page(RouteSettings settings, Widget screen) {
    return MaterialPageRoute<void>(settings: settings, builder: (_) => screen);
  }

  static Route<void> _bookDetail(RouteSettings settings) {
    final book = settings.arguments as BookSummary;
    return MaterialPageRoute<void>(
      settings: settings,
      builder: (context) => ChangeNotifierProvider(
        create: (context) =>
            BookDetailController(context.read<BookRepository>(), book)..load(),
        child: const BookDetailScreen(),
      ),
    );
  }

  static Route<DiaryEntry> _entryForm(RouteSettings settings) {
    final args = settings.arguments as EntryFormArgs?;
    return MaterialPageRoute<DiaryEntry>(
      settings: settings,
      builder: (_) => EntryFormScreen(args: args ?? const EntryFormArgs()),
    );
  }
}
