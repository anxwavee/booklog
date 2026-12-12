import 'dart:io';

import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/confirm_dialog.dart';
import '../data/photo_pick_status.dart';
import '../data/profile_photo_picker.dart';
import '../state/settings_controller.dart';

class ProfilePhotoTile extends StatelessWidget {
  const ProfilePhotoTile({super.key});

  @override
  Widget build(BuildContext context) {
    final path = context.select<SettingsController, String?>(
      (settings) => settings.photoPath,
    );
    return ListTile(
      leading: CircleAvatar(
        radius: 28,
        backgroundImage: path == null ? null : FileImage(File(path)),
        child: path == null ? const Icon(Icons.person_outline) : null,
      ),
      title: const Text('Profile photo'),
      subtitle: const Text('Tap to take a new one'),
      onTap: () => _takePhoto(context),
    );
  }

  Future<void> _takePhoto(BuildContext context) async {
    final settings = context.read<SettingsController>();
    final picker = context.read<ProfilePhotoPicker>();
    final (status, path) = await picker.pick();
    if (!context.mounted) return;
    switch (status) {
      case PhotoPickStatus.saved:
        if (path != null) await settings.setPhotoPath(path);
      case PhotoPickStatus.cancelled:
        return;
      case PhotoPickStatus.denied:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('The camera is needed for a photo.')),
        );
      case PhotoPickStatus.permanentlyDenied:
        await _offerSettings(context);
    }
  }

  Future<void> _offerSettings(BuildContext context) async {
    final open = await showDialog<bool>(
      context: context,
      builder: (_) => const ConfirmDialog(
        title: 'Camera is turned off',
        message: 'Allow the camera for BookLog in the system settings.',
        confirmLabel: 'Open settings',
      ),
    );
    if (open == true) await openAppSettings();
  }
}
