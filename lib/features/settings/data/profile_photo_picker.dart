import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

import 'photo_pick_status.dart';

class ProfilePhotoPicker {
  ProfilePhotoPicker({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  Future<(PhotoPickStatus, String?)> pick() async {
    final permission = await Permission.camera.request();
    if (permission.isPermanentlyDenied) {
      return (PhotoPickStatus.permanentlyDenied, null);
    }
    if (!permission.isGranted && !permission.isLimited) {
      return (PhotoPickStatus.denied, null);
    }
    final photo = await _picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 800,
    );
    if (photo == null) return (PhotoPickStatus.cancelled, null);
    final directory = await getApplicationDocumentsDirectory();
    final stamp = DateTime.now().millisecondsSinceEpoch;
    final saved = await File(photo.path)
        .copy('${directory.path}/profile_$stamp.jpg');
    return (PhotoPickStatus.saved, saved.path);
  }
}
