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

  Future<Map<String, Uint8List>> collectStoredPhotos();

  Future<void> restoreStoredPhotos(Map<String, Uint8List> photos);

  Future<void> deletePhotoIfUnused(
    String? storedPath, {
    Set<String> stillReferencedPaths = const <String>{},
  });
}

class NoopMediaService implements MediaService {
  const NoopMediaService();

  @override
  Future<String?> pickAndStorePhoto(MediaPickSource source) async => null;

  @override
  Future<File?> resolvePhotoFile(String? storedPath) async => null;

  @override
  Future<Directory?> getPhotosDirectory() async => null;

  @override
  Future<Map<String, Uint8List>> collectStoredPhotos() async =>
      const <String, Uint8List>{};

  @override
  Future<void> restoreStoredPhotos(Map<String, Uint8List> photos) async {}

  @override
  Future<void> deletePhotoIfUnused(
    String? storedPath, {
    Set<String> stillReferencedPaths = const <String>{},
  }) async {}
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

  @override
  Future<Map<String, Uint8List>> collectStoredPhotos() async {
    final photos = <String, Uint8List>{};
    if (kIsWeb) {
      return photos;
    }
    try {
      final dir = await getPhotosDirectory();
      if (dir == null || !await dir.exists()) {
        return photos;
      }
      await for (final entity in dir.list(followLinks: false)) {
        if (entity is File) {
          final name = p.basename(entity.path);
          final bytes = await entity.readAsBytes();
          if (bytes.isNotEmpty) {
            photos[name] = bytes;
          }
        }
      }
    } on Object catch (e) {
      debugPrint('collectStoredPhotos failed: $e');
    }
    return photos;
  }

  @override
  Future<void> restoreStoredPhotos(Map<String, Uint8List> photos) async {
    if (photos.isEmpty || kIsWeb) {
      return;
    }
    try {
      final dir = await getPhotosDirectory();
      if (dir == null) {
        return;
      }
      for (final entry in photos.entries) {
        final safeName = p.basename(entry.key);
        if (safeName.isEmpty || safeName.contains('..')) {
          continue;
        }
        final outFile = File(p.join(dir.path, safeName));
        await outFile.writeAsBytes(entry.value, flush: true);
      }
    } on Object catch (e) {
      debugPrint('restoreStoredPhotos failed: $e');
    }
  }

  @override
  Future<void> deletePhotoIfUnused(
    String? storedPath, {
    Set<String> stillReferencedPaths = const <String>{},
  }) async {
    if (storedPath == null || storedPath.trim().isEmpty || kIsWeb) {
      return;
    }
    final normalized = storedPath.trim().replaceAll('\\', '/');
    if (!normalized.startsWith('$photosFolderName/')) {
      return;
    }
    final baseName = p.basename(normalized);
    if (baseName.isEmpty || baseName.contains('..')) {
      return;
    }
    final isStillReferenced = stillReferencedPaths.any((ref) {
      final cleanRef = ref.trim().replaceAll('\\', '/');
      return cleanRef == normalized || p.basename(cleanRef) == baseName;
    });
    if (isStillReferenced) {
      return;
    }
    try {
      final dir = await getPhotosDirectory();
      if (dir == null) {
        return;
      }
      final target = File(p.join(dir.path, baseName));
      if (await target.exists()) {
        await target.delete();
      }
    } on Object catch (e) {
      debugPrint('deletePhotoIfUnused failed: $e');
    }
  }
}
