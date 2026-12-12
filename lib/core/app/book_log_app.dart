import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/auth/ui/login_screen.dart';
import '../../features/settings/state/settings_controller.dart';
import 'app_router.dart';
import 'home_shell.dart';

class BookLogApp extends StatelessWidget {
  const BookLogApp({super.key, required this.signedIn});

  final bool signedIn;

  static const Color _seed = Color(0xFF8D5A3B);

  @override
  Widget build(BuildContext context) {
    final themeMode = context.select<SettingsController, ThemeMode>(
      (settings) => settings.themeMode,
    );
    return MaterialApp(
      title: 'BookLog',
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      theme: ThemeData(colorSchemeSeed: _seed),
      darkTheme: ThemeData(colorSchemeSeed: _seed, brightness: Brightness.dark),
      home: signedIn ? const HomeShell() : const LoginScreen(),
      onGenerateRoute: AppRouter.onGenerateRoute,
    );
  }
}
