import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:rawat/core/database/app_database.dart';
import 'package:rawat/features/settings/domain/repositories/settings_repository.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  const SettingsRepositoryImpl(this._db);

  static const String _localeKey = 'app_locale';
  final AppDatabase _db;

  @override
  Future<String?> getSavedLocaleCode() async {
    try {
      final rows = await _db
          .customSelect(
            'SELECT value FROM app_settings WHERE key = ?',
            variables: <Variable<Object>>[Variable.withString(_localeKey)],
          )
          .get();
      if (rows.isEmpty) {
        return null;
      }
      final value = rows.first.data['value'] as String?;
      if (value == null || value.trim().isEmpty) {
        return null;
      }
      return value.trim();
    } on Object catch (e) {
      debugPrint('Gagal membaca preferensi locale: $e');
      return null;
    }
  }

  @override
  Future<void> saveLocaleCode(String? languageCode) async {
    try {
      if (languageCode == null || languageCode.trim().isEmpty) {
        await _db.customStatement(
          'DELETE FROM app_settings WHERE key = ?',
          <Object?>[_localeKey],
        );
        return;
      }
      await _db.customStatement(
        '''
        INSERT INTO app_settings (key, value)
        VALUES (?, ?)
        ON CONFLICT(key) DO UPDATE SET value = excluded.value
        ''',
        <Object?>[_localeKey, languageCode.trim()],
      );
    } on Object catch (e) {
      debugPrint('Gagal menyimpan preferensi locale: $e');
    }
  }
}
