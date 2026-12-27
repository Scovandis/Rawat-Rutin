import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

enum MediaPickSource { gallery, camera }

abstract interface class MediaService {
  Future<String?> pickAndStorePhoto(MediaPickSource source);

  Future<File?> resolvePhotoFile(String? storedPath);

  Future<Directory?> getPhotosDirectory();
}

class NoopMediaService implements MediaService {
  const NoopMediaService();

  @override
  Future<String?> pickAndStorePhoto(MediaPickSource source) async => null;

  @override
  Future<File?> resolvePhotoFile(String? storedPath) async => null;

  @override
  Future<Directory?> getPhotosDirectory() async => null;
}

class PlatformMediaService implements MediaService {
  PlatformMediaService([ImagePicker? picker])
      : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;
  static const String photosFolderName = 'rawat_photos';

  @override
  Future<Directory?> getPhotosDirectory() async {
    if (kIsWeb) {
      return null;
    }
    final appDocDir = await getApplicationDocumentsDirectory();
    final photosDir = Directory(p.join(appDocDir.path, photosFolderName));
    if (!await photosDir.exists()) {
      await photosDir.create(recursive: true);
    }
    return photosDir;
  }

  @override
  Future<String?> pickAndStorePhoto(MediaPickSource source) async {
    try {
      // Pada Windows desktop, ImageSource.camera tidak didukung image_picker; fallback ke file picker.
      final resolvedSource = (!kIsWeb &&
              (Platform.isWindows || Platform.isLinux || Platform.isMacOS))
          ? ImageSource.gallery
          : (source == MediaPickSource.camera
              ? ImageSource.camera
              : ImageSource.gallery);

      final picked = await _picker.pickImage(
        source: resolvedSource,
        maxWidth: 1280,
        maxHeight: 1280,
        imageQuality: 82,
      );
      if (picked == null) {
        return null;
      }

      final photosDir = await getPhotosDirectory();
      if (photosDir == null) {
        return null;
      }
      final ext = p.extension(picked.path).toLowerCase();
      final safeExt = (ext == '.png' || ext == '.webp' || ext == '.jpeg' || ext == '.jpg')
          ? ext
          : '.jpg';
      final fileName = '${const Uuid().v4()}$safeExt';
      final destFile = File(p.join(photosDir.path, fileName));
      await destFile.writeAsBytes(await picked.readAsBytes(), flush: true);
      return '$photosFolderName/$fileName';
    } on Object catch (e) {
      debugPrint('pickAndStorePhoto failed: $e');
      return null;
    }
  }

  @override
  Future<File?> resolvePhotoFile(String? storedPath) async {
    if (storedPath == null || storedPath.trim().isEmpty || kIsWeb) {
      return null;
    }
    try {
      final raw = storedPath.trim();
      final direct = File(raw);
      if (p.isAbsolute(raw)) {
        return await direct.exists() ? direct : null;
      }
      final appDocDir = await getApplicationDocumentsDirectory();
      final cleanRelative = raw.replaceAll('\\', '/');
      final resolved = File(
        p.joinAll(<String>[appDocDir.path, ...cleanRelative.split('/')]),
      );
      return await resolved.exists() ? resolved : null;
    } on Object catch (e) {
      debugPrint('resolvePhotoFile failed: $e');
      return null;
    }
  }
}
