import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

typedef PickedRawFile = ({String name, Uint8List bytes});

abstract interface class FileTransferService {
  Future<bool> saveFile({
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
    required List<String> extensions,
  });

  Future<bool> shareFile({
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
    String? subject,
  });

  Future<PickedRawFile?> pickFile({
    required String label,
    required List<String> extensions,
  });
}

class NoopFileTransferService implements FileTransferService {
  const NoopFileTransferService();

  @override
  Future<bool> saveFile({
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
    required List<String> extensions,
  }) async =>
      true;

  @override
  Future<bool> shareFile({
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
    String? subject,
  }) async =>
      true;

  @override
  Future<PickedRawFile?> pickFile({
    required String label,
    required List<String> extensions,
  }) async =>
      null;
}

class PlatformFileTransferService implements FileTransferService {
  const PlatformFileTransferService();

  static const MethodChannel _channel = MethodChannel('com.rawat.rawat/support');

  @override
  Future<bool> saveFile({
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
    required List<String> extensions,
  }) async {
    try {
      if (!kIsWeb && Platform.isAndroid) {
        final ok = await _channel.invokeMethod<bool>(
          'saveBytesToDocument',
          <String, Object?>{
            'fileName': fileName,
            'mimeType': mimeType,
            'bytes': bytes,
          },
        );
        return ok ?? false;
      }

      final location = await getSaveLocation(
        suggestedName: fileName,
        acceptedTypeGroups: <XTypeGroup>[
          XTypeGroup(label: fileName, extensions: extensions),
        ],
      );
      if (location == null) {
        return false;
      }
      final file = File(location.path);
      await file.writeAsBytes(bytes, flush: true);
      return true;
    } on Object catch (e) {
      debugPrint('saveFile failed: $e');
      return false;
    }
  }

  @override
  Future<bool> shareFile({
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
    String? subject,
  }) async {
    try {
      if (!kIsWeb && Platform.isAndroid) {
        final ok = await _channel.invokeMethod<bool>(
          'shareTempFile',
          <String, Object?>{
            'fileName': fileName,
            'mimeType': mimeType,
            'subject': subject ?? '',
            'bytes': bytes,
          },
        );
        return ok ?? false;
      }
      // Pada Windows/Desktop tidak ada system share sheet lintas app seperti Android; fallback ke save dialog.
      return await saveFile(
        fileName: fileName,
        bytes: bytes,
        mimeType: mimeType,
        extensions: <String>[
          fileName.contains('.') ? fileName.split('.').last : 'dat',
        ],
      );
    } on Object catch (e) {
      debugPrint('shareFile failed: $e');
      return false;
    }
  }

  @override
  Future<PickedRawFile?> pickFile({
    required String label,
    required List<String> extensions,
  }) async {
    try {
      final typeGroup = XTypeGroup(
        label: label,
        extensions: extensions,
      );
      final file = await openFile(
        acceptedTypeGroups: <XTypeGroup>[typeGroup],
      );
      if (file == null) {
        return null;
      }
      final bytes = await file.readAsBytes();
      return (name: file.name, bytes: bytes);
    } on Object catch (e) {
      debugPrint('pickFile failed: $e');
      return null;
    }
  }
}
