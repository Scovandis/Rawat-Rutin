import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rawat/core/providers/domain_providers.dart';
import 'package:rawat/core/providers/preview_fakes.dart';
import 'package:rawat/core/services/crash_reporting_service.dart';

class _SpyCrashReportingService implements CrashReportingService {
  final List<bool> toggledStates = <bool>[];

  @override
  bool get isSupported => true;

  @override
  Future<void> initialize({
    required bool enabled,
    required String flavorName,
    required bool isProd,
  }) async {}

  @override
  Future<void> log(String message) async {}

  @override
  Future<void> recordError(
    Object error,
    StackTrace stack, {
    String? reason,
    bool fatal = false,
  }) async {}

  @override
  Future<void> recordFlutterError(
    FlutterErrorDetails details, {
    bool fatal = false,
  }) async {}

  @override
  Future<void> setEnabled(bool enabled) async {
    toggledStates.add(enabled);
  }

  @override
  Future<void> triggerTestCrash() async {}
}

void main() {
  test(
    'parseCrashReportingEnabled default true dan mengenali nilai false/off',
    () {
      expect(parseCrashReportingEnabled(null), isTrue);
      expect(parseCrashReportingEnabled('true'), isTrue);
      expect(parseCrashReportingEnabled('false'), isFalse);
      expect(parseCrashReportingEnabled('0'), isFalse);
      expect(parseCrashReportingEnabled('off'), isFalse);
    },
  );

  test(
    'FirebaseCrashReportingService no-op aman ketika platform tidak didukung',
    () async {
      final service = FirebaseCrashReportingService(
        platformSupportedOverride: false,
      );
      expect(service.isSupported, isFalse);
      await service.initialize(
        enabled: true,
        flavorName: 'dev',
        isProd: false,
      );
      await service.setEnabled(false);
      await service.recordError(Exception('test'), StackTrace.current);
      await service.recordFlutterError(
        FlutterErrorDetails(exception: StateError('flutter test')),
      );
      await service.log('msg');
    },
  );

  test(
    'AppCrashReportingNotifier menyimpan preferensi SQLite dan sinkron ke service',
    () async {
      final settingsRepo = InMemorySettingsRepository();
      final spyCrash = _SpyCrashReportingService();
      final container = ProviderContainer(
        overrides: [
          settingsRepositoryProvider.overrideWithValue(settingsRepo),
          crashReportingServiceProvider.overrideWithValue(spyCrash),
          initialCrashReportingEnabledProvider.overrideWithValue(true),
        ],
      );
      addTearDown(container.dispose);

      expect(container.read(appCrashReportingProvider), isTrue);

      await container.read(appCrashReportingProvider.notifier).setEnabled(false);
      expect(container.read(appCrashReportingProvider), isFalse);
      expect(
        await settingsRepo.getValue(appCrashReportingSettingKey),
        'false',
      );
      expect(spyCrash.toggledStates, <bool>[false]);

      await container.read(appCrashReportingProvider.notifier).setEnabled(true);
      expect(container.read(appCrashReportingProvider), isTrue);
      expect(
        await settingsRepo.getValue(appCrashReportingSettingKey),
        'true',
      );
      expect(spyCrash.toggledStates, <bool>[false, true]);
    },
  );
}
