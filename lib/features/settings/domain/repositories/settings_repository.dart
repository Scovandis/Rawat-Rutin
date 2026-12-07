/// Kontrak penyimpanan preferensi aplikasi lokal (Pure Dart Domain).
abstract interface class SettingsRepository {
  Future<String?> getSavedLocaleCode();

  Future<void> saveLocaleCode(String? languageCode);

  /// Membaca preferensi bebas berbasis key (null bila belum pernah disimpan).
  Future<String?> getValue(String key);

  /// Menyimpan preferensi berbasis key; null/kosong menghapus key tersebut.
  Future<void> saveValue(String key, String? value);
}
