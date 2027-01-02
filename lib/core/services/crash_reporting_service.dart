import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

/// Kontrak pelaporan crash teknis aplikasi agar presentation dan test
/// terisolasi penuh dari plugin Firebase native.
abstract interface class CrashReportingService {
  bool get isSupported;

  Future<void> initialize({
    required bool enabled,
    required String flavorName,
    required bool isProd,
  });

  Future<void> setEnabled(bool enabled);

  Future<void> recordFlutterError(
    FlutterErrorDetails details, {
    bool fatal = false,
  });

  Future<void> recordError(
    Object error,
    StackTrace stack, {
    String? reason,
    bool fatal = false,
  });

  Future<void> log(String message);

  Future<void> triggerTestCrash();
}

/// Implementasi aman tanpa efek jaringan untuk unit/widget test dan platform desktop.
class NoopCrashReportingService implements CrashReportingService {
  const NoopCrashReportingService({this.isSupported = false});

  @override
  final bool isSupported;

  @override
  Future<void> initialize({
    required bool enabled,
    required String flavorName,
    required bool isProd,
  }) async {}

  @override
  Future<void> setEnabled(bool enabled) async {}

  @override
  Future<void> recordFlutterError(
    FlutterErrorDetails details, {
    bool fatal = false,
  }) async {}

  @override
  Future<void> recordError(
    Object error,
    StackTrace stack, {
    String? reason,
    bool fatal = false,
  }) async {}

  @override
  Future<void> log(String message) async {}

  @override
  Future<void> triggerTestCrash() async {}
}

/// Wrapper Firebase Crashlytics untuk Android, iOS, dan macOS.
/// Pada Windows/Linux/Web, seluruh operasi menjadi no-op aman.
class FirebaseCrashReportingService implements CrashReportingService {
  FirebaseCrashReportingService({bool? platformSupportedOverride})
      : this._(platformSupportedOverride);

  FirebaseCrashReportingService._(this._platformSupportedOverride);

  final bool? _platformSupportedOverride;
  bool _initialized = false;

  @override
  bool get isSupported =>
      _platformSupportedOverride ??
      (!kIsWeb && (Platform.isAndroid || Platform.isIOS || Platform.isMacOS));

  @override
  Future<void> initialize({
    required bool enabled,
    required String flavorName,
    required bool isProd,
  }) async {
    if (!isSupported || _initialized) {
      return;
    }
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }
      final crashlytics = FirebaseCrashlytics.instance;
      await crashlytics.setCrashlyticsCollectionEnabled(enabled);
      await crashlytics.setCustomKey('app_flavor', flavorName);
      await crashlytics.setCustomKey('app_env', isProd ? 'prod' : 'non_prod');
      _initialized = true;
    } on Object catch (e) {
      debugPrint('CrashReporting initialize gagal: $e');
    }
  }

  @override
  Future<void> setEnabled(bool enabled) async {
    if (!isSupported || !_initialized) {
      return;
    }
    try {
      await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(
        enabled,
      );
      if (!enabled) {
        await FirebaseCrashlytics.instance.deleteUnsentReports();
      }
    } on Object catch (e) {
      debugPrint('CrashReporting setEnabled gagal: $e');
    }
  }

  @override
  Future<void> recordFlutterError(
    FlutterErrorDetails details, {
    bool fatal = false,
  }) async {
    if (!isSupported || !_initialized) {
      return;
    }
    try {
      await FirebaseCrashlytics.instance.recordFlutterError(
        details,
        fatal: fatal,
      );
    } on Object catch (e) {
      debugPrint('CrashReporting recordFlutterError gagal: $e');
    }
  }

  @override
  Future<void> recordError(
    Object error,
    StackTrace stack, {
    String? reason,
    bool fatal = false,
  }) async {
    if (!isSupported || !_initialized) {
      return;
    }
    try {
      await FirebaseCrashlytics.instance.recordError(
        error,
        stack,
        reason: reason,
        fatal: fatal,
      );
    } on Object catch (e) {
      debugPrint('CrashReporting recordError gagal: $e');
    }
  }

  @override
  Future<void> log(String message) async {
    if (!isSupported || !_initialized) {
      return;
    }
    try {
      await FirebaseCrashlytics.instance.log(message);
    } on Object catch (e) {
      debugPrint('CrashReporting log gagal: $e');
    }
  }

  @override
  Future<void> triggerTestCrash() async {
    if (!isSupported || !_initialized) {
      return;
    }
    FirebaseCrashlytics.instance.crash();
  }
}
