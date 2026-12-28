import 'dart:io';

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
    if (!kIsWeb && Platform.isWindows) {
      return _launchExternalWindowsUri(url);
    }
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
    if (!kIsWeb && Platform.isWindows) {
      final subject = subjectPrefix.trim();
      final body =
          '$prompt\n\n\n\n----------\n$deviceInfoHeader\nOS: Windows (${Platform.operatingSystemVersion})\nLanguage: $languageTag\n';
      final mailto = Uri(
        scheme: 'mailto',
        path: address,
        queryParameters: <String, String>{
          'subject': subject,
          'body': body,
        },
      );
      return _launchExternalWindowsUri(mailto.toString());
    }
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

  Future<bool> _launchExternalWindowsUri(String rawUri) async {
    final parsed = Uri.tryParse(rawUri);
    if (parsed == null ||
        (parsed.scheme != 'https' && parsed.scheme != 'mailto')) {
      return false;
    }
    try {
      await Process.start(
        'rundll32',
        <String>['url.dll,FileProtocolHandler', parsed.toString()],
        mode: ProcessStartMode.detached,
      );
      return true;
    } on Object catch (e) {
      debugPrint('Failed to open Windows external URI: $e');
      return false;
    }
  }
}
