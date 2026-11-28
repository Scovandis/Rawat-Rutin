/// Kontrak penyimpanan preferensi aplikasi lokal (Pure Dart Domain).
abstract interface class SettingsRepository {
  Future<String?> getSavedLocaleCode();

  Future<void> saveLocaleCode(String? languageCode);
}
