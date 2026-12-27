import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:rawat/core/constants/app_env.dart';

class AppDatabase extends GeneratedDatabase {
  AppDatabase([QueryExecutor? executor, bool? seedSampleData])
      : seedSampleData = seedSampleData ?? AppEnv.shouldSeedSampleData,
        super(executor ?? driftDatabase(name: AppEnv.dbName));

  final bool seedSampleData;

  @override
  int get schemaVersion => 3;

  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      const <TableInfo<Table, Object?>>[];

  @override
  MigrationStrategy get migration => MigrationStrategy(
        beforeOpen: (OpeningDetails details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
        onCreate: (Migrator m) async {
          await customStatement('''
            CREATE TABLE IF NOT EXISTS maintenance_items (
              id TEXT PRIMARY KEY NOT NULL,
              name TEXT NOT NULL,
              category TEXT NOT NULL,
              scope TEXT NOT NULL,
              assignee_name TEXT,
              trigger_type TEXT NOT NULL,
              interval_value INTEGER NOT NULL,
              unit_label TEXT NOT NULL,
              last_completed_at_ms INTEGER NOT NULL,
              last_completed_meter INTEGER NOT NULL DEFAULT 0,
              current_meter INTEGER NOT NULL DEFAULT 0,
              tech_spec_note TEXT NOT NULL DEFAULT '',
              spare_part_name TEXT,
              snoozed_until_ms INTEGER,
              asset_id TEXT
            )
          ''');

          await customStatement('''
            CREATE TABLE IF NOT EXISTS maintenance_logs (
              id TEXT PRIMARY KEY NOT NULL,
              item_id TEXT NOT NULL,
              completed_at_ms INTEGER NOT NULL,
              meter_reading INTEGER,
              note TEXT NOT NULL DEFAULT '',
              previous_last_completed_at_ms INTEGER NOT NULL,
              previous_last_completed_meter INTEGER NOT NULL DEFAULT 0,
              cost_amount INTEGER,
              due_at_completion_ms INTEGER,
              was_snoozed INTEGER NOT NULL DEFAULT 0,
              FOREIGN KEY (item_id) REFERENCES maintenance_items(id) ON DELETE CASCADE
            )
          ''');

          await customStatement('''
            CREATE TABLE IF NOT EXISTS shopping_checks (
              item_id TEXT PRIMARY KEY NOT NULL,
              is_purchased INTEGER NOT NULL DEFAULT 0
            )
          ''');

          await _createAssetsTable();
          await _createSettingsTable();
          if (seedSampleData) {
            await _seedInitialData();
          }
        },
        onUpgrade: (Migrator m, int from, int to) async {
          if (from < 2) {
            await _createSettingsTable();
          }
          if (from < 3) {
            await _upgradeToV3();
          }
        },
      );

  Future<void> _createAssetsTable() async {
    await customStatement('''
      CREATE TABLE IF NOT EXISTS assets (
        id TEXT PRIMARY KEY NOT NULL,
        name TEXT NOT NULL,
        category TEXT NOT NULL,
        brand_model TEXT NOT NULL DEFAULT '',
        storage_location TEXT NOT NULL DEFAULT '',
        photo_path TEXT,
        custom_specs_json TEXT NOT NULL DEFAULT '[]',
        purchase_date_ms INTEGER,
        purchase_price INTEGER,
        vendor_name TEXT NOT NULL DEFAULT '',
        serial_number TEXT NOT NULL DEFAULT '',
        warranty_expires_at_ms INTEGER,
        receipt_photo_path TEXT
      )
    ''');
  }

  Future<void> _upgradeToV3() async {
    await _createAssetsTable();
    await _addColumnIfMissing('maintenance_items', 'asset_id', 'TEXT');
    await _addColumnIfMissing('maintenance_logs', 'cost_amount', 'INTEGER');
    await _addColumnIfMissing(
      'maintenance_logs',
      'due_at_completion_ms',
      'INTEGER',
    );
    await _addColumnIfMissing(
      'maintenance_logs',
      'was_snoozed',
      'INTEGER NOT NULL DEFAULT 0',
    );
  }

  Future<void> _addColumnIfMissing(
    String tableName,
    String columnName,
    String columnDefinition,
  ) async {
    final cols = await customSelect('PRAGMA table_info($tableName)').get();
    final exists = cols.any((row) => row.read<String>('name') == columnName);
    if (!exists) {
      await customStatement(
        'ALTER TABLE $tableName ADD COLUMN $columnName $columnDefinition',
      );
    }
  }

  Future<void> _createSettingsTable() async {
    await customStatement('''
      CREATE TABLE IF NOT EXISTS app_settings (
        key TEXT PRIMARY KEY NOT NULL,
        value TEXT
      )
    ''');
  }

  /// Memuat 5 item contoh awal secara eksplisit bila database masih kosong.
  Future<bool> seedSampleDataIfEmpty() async {
    return transaction(() async {
      final rows = await customSelect(
        'SELECT COUNT(*) AS cnt FROM maintenance_items',
      ).get();
      final count = rows.firstOrNull?.read<int>('cnt') ?? 0;
      if (count > 0) {
        return false;
      }
      await _seedInitialData();
      return true;
    });
  }

  Future<void> _seedInitialData() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // 1. Ganti Oli Motor (Pribadi, Usage-based, ~15% tersisa -> Kritis + masuk Belanja)
    await customStatement(
      '''
      INSERT INTO maintenance_items (
        id, name, category, scope, assignee_name, trigger_type,
        interval_value, unit_label, last_completed_at_ms,
        last_completed_meter, current_meter, tech_spec_note, spare_part_name
      ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
      ''',
      <Object?>[
        'seed_oli_motor',
        'Ganti Oli Motor Harian',
        'vehicle',
        'personal',
        null,
        'usage',
        2000,
        'km',
        today.subtract(const Duration(days: 45)).millisecondsSinceEpoch,
        12000,
        13700,
        'Tipe oli: SAE 10W-40 Sintetik • Takaran 0.8 Liter',
        'Oli Mesin SAE 10W-40 (0.8L)',
      ],
    );

    // 2. Cuci AC Ruang Tamu (Pribadi & Rumah, Time-based, sisa 28 dari 90 hari -> 31% Segera)
    await customStatement(
      '''
      INSERT INTO maintenance_items (
        id, name, category, scope, assignee_name, trigger_type,
        interval_value, unit_label, last_completed_at_ms,
        last_completed_meter, current_meter, tech_spec_note, spare_part_name
      ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
      ''',
      <Object?>[
        'seed_cuci_ac',
        'Cuci AC Ruang Tamu',
        'homeElectronics',
        'personal',
        null,
        'time',
        90,
        'hari',
        today.subtract(const Duration(days: 62)).millisecondsSinceEpoch,
        0,
        0,
        'AC 1 PK Inverter • Teknisi Pak Budi (WA: 0812-3456-7890)',
        null,
      ],
    );

    // 3. Ganti Filter Air RO Dapur (Rumah, Usage-based, sisa 380 dari 1.000 liter -> 38% Segera)
    await customStatement(
      '''
      INSERT INTO maintenance_items (
        id, name, category, scope, assignee_name, trigger_type,
        interval_value, unit_label, last_completed_at_ms,
        last_completed_meter, current_meter, tech_spec_note, spare_part_name
      ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
      ''',
      <Object?>[
        'seed_filter_ro',
        'Ganti Filter Air RO Dapur',
        'homeElectronics',
        'household',
        'Istri',
        'usage',
        1000,
        'liter',
        today.subtract(const Duration(days: 35)).millisecondsSinceEpoch,
        4000,
        4620,
        'Ukuran filter: 10 inch • Sedimen PP 5 mikron',
        'Cartridge Filter Air 10 inch',
      ],
    );

    // 4. Kuras Akuarium (Pribadi, Time-based, sisa 2 dari 7 hari -> H-2 masuk Belanja)
    await customStatement(
      '''
      INSERT INTO maintenance_items (
        id, name, category, scope, assignee_name, trigger_type,
        interval_value, unit_label, last_completed_at_ms,
        last_completed_meter, current_meter, tech_spec_note, spare_part_name
      ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
      ''',
      <Object?>[
        'seed_akuarium',
        'Kuras Air Akuarium',
        'hobby',
        'personal',
        null,
        'time',
        7,
        'hari',
        today.subtract(const Duration(days: 5)).millisecondsSinceEpoch,
        0,
        0,
        'Kuras 30% volume air + 2 tutup botol antiklorin',
        'Cairan Antiklorin & Bakteri Starter',
      ],
    );

    // 5. Isi Token Listrik Utama (Rumah, Time-based, sisa 23 dari 30 hari -> 77% Aman)
    await customStatement(
      '''
      INSERT INTO maintenance_items (
        id, name, category, scope, assignee_name, trigger_type,
        interval_value, unit_label, last_completed_at_ms,
        last_completed_meter, current_meter, tech_spec_note, spare_part_name
      ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
      ''',
      <Object?>[
        'seed_token_listrik',
        'Isi Token Listrik Utama',
        'homeElectronics',
        'household',
        'Andri',
        'time',
        30,
        'hari',
        today.subtract(const Duration(days: 7)).millisecondsSinceEpoch,
        0,
        0,
        'ID Pelanggan PLN: 54120099881 • Nominal rutin Rp 500.000',
        null,
      ],
    );

    // Seed satu riwayat awal untuk Cuci AC
    await customStatement(
      '''
      INSERT INTO maintenance_logs (
        id, item_id, completed_at_ms, meter_reading, note,
        previous_last_completed_at_ms, previous_last_completed_meter
      ) VALUES (?, ?, ?, ?, ?, ?, ?)
      ''',
      <Object?>[
        'seed_log_ac_1',
        'seed_cuci_ac',
        today.subtract(const Duration(days: 62)).millisecondsSinceEpoch,
        null,
        'Cuci steam indoor + outdoor oleh Pak Budi, tekanan freon normal 140 psi.',
        today.subtract(const Duration(days: 152)).millisecondsSinceEpoch,
        0,
      ],
    );
  }
}
