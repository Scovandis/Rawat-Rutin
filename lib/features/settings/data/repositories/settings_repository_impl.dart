import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:rawat/core/database/app_database.dart';
import 'package:rawat/features/settings/domain/repositories/settings_repository.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  const SettingsRepositoryImpl(this._db);

  static const String _localeKey = 'app_locale';
  final AppDatabase _db;

  @override
  Future<String?> getSavedLocaleCode() => getValue(_localeKey);

  @override
  Future<void> saveLocaleCode(String? languageCode) =>
      saveValue(_localeKey, languageCode);

  @override
  Future<String?> getValue(String key) async {
    try {
      final rows = await _db
          .customSelect(
            'SELECT value FROM app_settings WHERE key = ?',
            variables: <Variable<Object>>[Variable.withString(key)],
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
      debugPrint('Gagal membaca preferensi "$key": $e');
      return null;
    }
  }

  @override
  Future<void> saveValue(String key, String? value) async {
    try {
      if (value == null || value.trim().isEmpty) {
        await _db.customStatement(
          'DELETE FROM app_settings WHERE key = ?',
          <Object?>[key],
        );
        return;
      }
      await _db.customStatement(
        '''
        INSERT INTO app_settings (key, value)
        VALUES (?, ?)
        ON CONFLICT(key) DO UPDATE SET value = excluded.value
        ''',
        <Object?>[key, value.trim()],
      );
    } on Object catch (e) {
      debugPrint('Gagal menyimpan preferensi "$key": $e');
    }
  }
}
