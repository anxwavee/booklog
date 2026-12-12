import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/app/routes.dart';
import '../../auth/state/auth_controller.dart';
import '../../diary/state/diary_controller.dart';
import '../../diary/models/reading_status.dart';
import 'profile_photo_tile.dart';
import '../state/settings_controller.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          const ProfilePhotoTile(),
          SwitchListTile(
            title: const Text('Dark mode'),
            value: settings.darkMode,
            onChanged: settings.setDarkMode,
          ),
          ListTile(
            title: const Text('Show first'),
            subtitle: const Text('Default filter for My diary'),
            trailing: DropdownButton<ReadingStatus?>(
              value: settings.defaultFilter,
              onChanged: (value) => _setFilter(context, value),
              items: [
                const DropdownMenuItem(value: null, child: Text('All')),
                for (final status in ReadingStatus.values)
                  DropdownMenuItem(value: status, child: Text(status.label)),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About'),
            onTap: () => Navigator.of(context).pushNamed(Routes.about),
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Sign out'),
            onTap: () => _signOut(context),
          ),
        ],
      ),
    );
  }

  void _setFilter(BuildContext context, ReadingStatus? value) {
    unawaited(context.read<SettingsController>().setDefaultFilter(value));
    context.read<DiaryController>().setFilter(value);
  }

  Future<void> _signOut(BuildContext context) async {
    await context.read<AuthController>().signOut();
    if (!context.mounted) return;
    unawaited(
      Navigator.of(context)
          .pushNamedAndRemoveUntil(Routes.login, (route) => false),
    );
  }
}
