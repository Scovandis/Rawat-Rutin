import 'dart:convert';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:path/path.dart' as p;

class DecodedBackupArchive {
  const DecodedBackupArchive({
    required this.backupJson,
    required this.photos,
  });

  final String backupJson;
  final Map<String, Uint8List> photos;
}

class BackupArchiveException implements Exception {
  const BackupArchiveException(this.message);

  final String message;

  @override
  String toString() => message;
}

class BackupZipCodec {
  const BackupZipCodec._();

  static const int maxArchiveBytes = 25 * 1024 * 1024;
  static const int maxUncompressedBytes = 35 * 1024 * 1024;
  static const Set<String> _allowedPhotoExts = <String>{
    '.jpg',
    '.jpeg',
    '.png',
    '.webp',
  };

  static bool looksLikeZip(Uint8List bytes) {
    return bytes.length >= 4 &&
        bytes[0] == 0x50 &&
        bytes[1] == 0x4B &&
        (bytes[2] == 0x03 || bytes[2] == 0x05 || bytes[2] == 0x07);
  }

  static Future<Uint8List> encodeAsync({
    required String backupJson,
    Map<String, Uint8List> photos = const <String, Uint8List>{},
  }) =>
      Isolate.run(() => encode(backupJson: backupJson, photos: photos));

  static Future<DecodedBackupArchive> decodeAsync(Uint8List zipBytes) =>
      Isolate.run(() => decode(zipBytes));

  /// Membungkus JSON database dan map foto relatif (`filename -> bytes`) ke ZIP tunggal.
  static Uint8List encode({
    required String backupJson,
    Map<String, Uint8List> photos = const <String, Uint8List>{},
  }) {
    final archive = Archive();
    final jsonBytes = Uint8List.fromList(utf8.encode(backupJson));
    archive.addFile(ArchiveFile.bytes('backup.json', jsonBytes));

    for (final entry in photos.entries) {
      final safeName = p.basename(entry.key);
      if (safeName.isEmpty || safeName.contains('..')) {
        continue;
      }
      final ext = p.extension(safeName).toLowerCase();
      if (!_allowedPhotoExts.contains(ext)) {
        continue;
      }
      archive.addFile(
        ArchiveFile.bytes('rawat_photos/$safeName', entry.value),
      );
    }

    return ZipEncoder().encodeBytes(archive);
  }

  /// Membongkar ZIP secara aman (anti zip-slip, anti zip-bomb) menjadi JSON + foto.
  static DecodedBackupArchive decode(Uint8List zipBytes) {
    if (zipBytes.isEmpty) {
      throw const BackupArchiveException('Arsip ZIP kosong.');
    }
    if (zipBytes.length > maxArchiveBytes) {
      throw const BackupArchiveException(
        'Ukuran arsip ZIP melebihi batas aman 25 MB.',
      );
    }

    final Archive archive;
    try {
      archive = ZipDecoder().decodeBytes(zipBytes);
    } on Object catch (_) {
      throw const BackupArchiveException('File ZIP rusak atau tidak valid.');
    }

    String? backupJson;
    final photos = <String, Uint8List>{};
    var totalUncompressed = 0;

    for (final file in archive) {
      if (!file.isFile) {
        continue;
      }
      final rawName = file.name.replaceAll('\\', '/');
      if (rawName.startsWith('/') ||
          rawName.contains('..') ||
          rawName.contains(':')) {
        throw const BackupArchiveException(
          'Path arsip ZIP tidak valid atau tidak aman.',
        );
      }

      final content = file.content;
      totalUncompressed += content.length;
      if (totalUncompressed > maxUncompressedBytes) {
        throw const BackupArchiveException(
          'Total isi arsip melebihi batas aman 35 MB.',
        );
      }

      if (rawName == 'backup.json') {
        try {
          backupJson = utf8.decode(content);
        } on Object catch (_) {
          throw const BackupArchiveException(
            'Isi backup.json di dalam ZIP tidak valid UTF-8.',
          );
        }
      } else if (rawName.startsWith('rawat_photos/')) {
        final base = p.basename(rawName);
        final ext = p.extension(base).toLowerCase();
        if (base.isNotEmpty && _allowedPhotoExts.contains(ext)) {
          photos[base] = Uint8List.fromList(content);
        }
      }
    }

    if (backupJson == null || backupJson.trim().isEmpty) {
      throw const BackupArchiveException(
        'File backup.json tidak ditemukan di dalam arsip ZIP.',
      );
    }

    return DecodedBackupArchive(backupJson: backupJson, photos: photos);
  }
}
