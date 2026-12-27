import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:rawat/features/maintenance/domain/services/receipt_parser.dart';

abstract interface class ReceiptOcrService {
  bool get isOnDeviceOcrSupported;

  Future<ParsedReceiptData?> scanImagePath(String imagePath);
}

class NoopReceiptOcrService implements ReceiptOcrService {
  const NoopReceiptOcrService();

  @override
  bool get isOnDeviceOcrSupported => false;

  @override
  Future<ParsedReceiptData?> scanImagePath(String imagePath) async => null;
}

class MlKitReceiptOcrService implements ReceiptOcrService {
  const MlKitReceiptOcrService();

  @override
  bool get isOnDeviceOcrSupported =>
      !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  @override
  Future<ParsedReceiptData?> scanImagePath(String imagePath) async {
    if (!isOnDeviceOcrSupported || imagePath.trim().isEmpty) {
      return null;
    }
    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final inputImage = InputImage.fromFilePath(imagePath);
      final recognized = await recognizer.processImage(inputImage);
      final rawText = recognized.text.trim();
      if (rawText.isEmpty) {
        return null;
      }
      return ReceiptParser.parse(rawText);
    } on Object catch (e) {
      debugPrint('ML Kit OCR failed: $e');
      return null;
    } finally {
      await recognizer.close();
    }
  }
}
