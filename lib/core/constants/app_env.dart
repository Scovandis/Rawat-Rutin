enum AppFlavor { dev, staging, prod }

abstract final class AppEnv {
  static const String _flavorName = String.fromEnvironment(
    'FLAVOR',
    defaultValue: 'dev',
  );

  static const String appTitle = String.fromEnvironment(
    'APP_TITLE',
    defaultValue: 'RawatRutin',
  );

  static AppFlavor get flavor => switch (_flavorName) {
        'prod' => AppFlavor.prod,
        'staging' => AppFlavor.staging,
        _ => AppFlavor.dev,
      };

  static bool get isProd => flavor == AppFlavor.prod;

  /// Seed 5 contoh barang pada build dev/staging; mode prod dimulai bersih.
  static bool get shouldSeedSampleData => !isProd;

  static String get dbName => switch (flavor) {
        AppFlavor.prod => 'rawat_rutin',
        AppFlavor.staging => 'rawat_rutin_staging',
        AppFlavor.dev => 'rawat_rutin_dev',
      };
}
