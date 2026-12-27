import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rawat/core/providers/domain_providers.dart';
import 'package:rawat/core/providers/feature_tour_provider.dart';
import 'package:rawat/core/providers/preview_fakes.dart';

void main() {
  group('FeatureTourNotifier', () {
    test(
      'memicu tur otomatis saat diaktifkan dan belum pernah dilihat, lalu menyimpan status selesai',
      () async {
        final settingsRepo = InMemorySettingsRepository();
        final container = ProviderContainer(
          overrides: [
            settingsRepositoryProvider.overrideWithValue(settingsRepo),
            featureTourEnabledProvider.overrideWithValue(true),
          ],
        );
        addTearDown(container.dispose);

        container.read(featureTourProvider);
        await Future<void>.delayed(Duration.zero);

        final initialState = container.read(featureTourProvider);
        expect(initialState.shouldShowTour, isTrue);
        expect(initialState.hasSeenTour, isFalse);

        container.read(featureTourProvider.notifier).consumePendingRequest();
        expect(container.read(featureTourProvider).shouldShowTour, isFalse);

        await container.read(featureTourProvider.notifier).markTourCompleted();
        expect(container.read(featureTourProvider).hasSeenTour, isTrue);
        expect(
          await settingsRepo.getValue('feature_tour_v1_1_seen'),
          'true',
        );
      },
    );

    test(
      'tidak memicu tur otomatis bila sudah pernah dilihat, namun bisa diputar ulang lewat requestReplay',
      () async {
        final settingsRepo = InMemorySettingsRepository();
        await settingsRepo.saveValue('feature_tour_v1_1_seen', 'true');

        final container = ProviderContainer(
          overrides: [
            settingsRepositoryProvider.overrideWithValue(settingsRepo),
            featureTourEnabledProvider.overrideWithValue(true),
          ],
        );
        addTearDown(container.dispose);

        container.read(featureTourProvider);
        await Future<void>.delayed(Duration.zero);

        expect(container.read(featureTourProvider).shouldShowTour, isFalse);
        expect(container.read(featureTourProvider).hasSeenTour, isTrue);

        container.read(featureTourProvider.notifier).requestReplay();
        expect(container.read(featureTourProvider).shouldShowTour, isTrue);
      },
    );

    test(
      'tidak memicu tur otomatis saat featureTourEnabledProvider false',
      () async {
        final settingsRepo = InMemorySettingsRepository();
        final container = ProviderContainer(
          overrides: [
            settingsRepositoryProvider.overrideWithValue(settingsRepo),
            featureTourEnabledProvider.overrideWithValue(false),
          ],
        );
        addTearDown(container.dispose);

        container.read(featureTourProvider);
        await Future<void>.delayed(Duration.zero);

        expect(container.read(featureTourProvider).shouldShowTour, isFalse);
      },
    );
  });
}
