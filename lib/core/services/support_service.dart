import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Kontrak layanan dukungan eksternal (buka tautan web & draf email masukan).
abstract interface class SupportService {
  Future<bool> openUrl(String url);

  Future<bool> sendFeedbackEmail({
    required String address,
    required String subjectPrefix,
    required String prompt,
    required String deviceInfoHeader,
    required String languageTag,
  });
}

/// Implementasi tanpa efek samping untuk pengujian Widget Test & Preview.
class NoopSupportService implements SupportService {
  const NoopSupportService();

  @override
  Future<bool> openUrl(String url) async => true;

  @override
  Future<bool> sendFeedbackEmail({
    required String address,
    required String subjectPrefix,
    required String prompt,
    required String deviceInfoHeader,
    required String languageTag,
  }) async =>
      true;
}

/// Implementasi berbasis MethodChannel Android agar tanpa tambahan package berat.
class MethodChannelSupportService implements SupportService {
  const MethodChannelSupportService();

  static const MethodChannel _channel = MethodChannel(
    'com.rawat.rawat/support',
  );

  @override
  Future<bool> openUrl(String url) async {
    try {
      final launched = await _channel.invokeMethod<bool>(
        'openUrl',
        <String, Object?>{'url': url},
      );
      return launched ?? false;
    } on PlatformException catch (e) {
      debugPrint('Failed to open URL: $e');
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  @override
  Future<bool> sendFeedbackEmail({
    required String address,
    required String subjectPrefix,
    required String prompt,
    required String deviceInfoHeader,
    required String languageTag,
  }) async {
    try {
      final launched = await _channel.invokeMethod<bool>(
        'sendFeedbackEmail',
        <String, Object?>{
          'address': address,
          'subjectPrefix': subjectPrefix,
          'prompt': prompt,
          'deviceInfoHeader': deviceInfoHeader,
          'languageTag': languageTag,
        },
      );
      return launched ?? false;
    } on PlatformException catch (e) {
      debugPrint('Failed to open feedback email app: $e');
      return false;
    } on MissingPluginException {
      return false;
    }
  }
}
