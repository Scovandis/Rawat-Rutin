import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rawat/features/maintenance/domain/entities/asset_identity.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_enums.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_item.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_log.dart';
import 'package:rawat/features/settings/domain/services/backup_zip_codec.dart';
import 'package:rawat/features/settings/domain/services/maintenance_report_exporter.dart';

void main() {
  group('BackupZipCodec & MaintenanceReportExporter', () {
    test(
      'encode & decode ZIP mempertahankan JSON UTF-8, foto aman, dan menolak path berbahaya',
      () {
        final photoBytes = Uint8List.fromList(<int>[137, 80, 78, 71, 13, 10]);
        final jsonStr = jsonEncode(<String, dynamic>{
          'app': 'RawatRutin',
          'schema_version': 3,
          'note': 'Servis rutin — biaya Rp 150.000 ✅',
        });

        final encoded = BackupZipCodec.encode(
          backupJson: jsonStr,
          photos: <String, Uint8List>{
            'ac_unit.png': photoBytes,
            'malicious.exe': Uint8List.fromList(<int>[1, 2, 3]),
          },
        );

        expect(BackupZipCodec.looksLikeZip(encoded), isTrue);

        final decoded = BackupZipCodec.decode(encoded);
        expect(decoded.backupJson, jsonStr);
        expect(decoded.photos.keys, <String>['ac_unit.png']);
        expect(decoded.photos['ac_unit.png'], photoBytes);

        // Uji perlindungan zip-slip: file dengan path traversal ../ ditolak keras.
        final evilArchive = Archive()
          ..addFile(ArchiveFile.bytes('backup.json', utf8.encode(jsonStr)))
          ..addFile(
            ArchiveFile.bytes('../../etc/passwd.png', <int>[1, 2, 3]),
          );
        final evilBytes = ZipEncoder().encodeBytes(evilArchive);
        expect(
          () => BackupZipCodec.decode(evilBytes),
          throwsA(isA<BackupArchiveException>()),
        );
      },
    );

    test(
      'buildCsv melindungi dari formula injection & buildPdf menghasilkan PDF valid',
      () async {
        const asset = AssetIdentity(
          id: 'asset_1',
          name: 'AC Ruang Tamu',
          category: MaintenanceCategory.homeElectronics,
        );
        final items = <MaintenanceItem>[
          MaintenanceItem(
            id: 'item_1',
            name: 'Cuci AC "Split"',
            category: MaintenanceCategory.homeElectronics,
            scope: MaintenanceScope.personal,
            triggerType: TriggerType.time,
            intervalValue: 90,
            unitLabel: 'hari',
            lastCompletedAt: DateTime(2026, 11, 20),
            assetId: asset.id,
          ),
        ];
        final logs = <MaintenanceLog>[
          MaintenanceLog(
            id: 'log_1',
            itemId: 'item_1',
            completedAt: DateTime(2026, 11, 20),
            previousLastCompletedAt: DateTime(2026, 8, 20),
            note: '=CMD("calc") • cek freon — aman ✅',
            costAmount: 175000,
            dueAtCompletion: DateTime(2026, 11, 21),
          ),
        ];

        final csvBytes = MaintenanceReportExporter.buildCsv(
          items: items,
          logs: logs,
          assets: const <AssetIdentity>[asset],
          localeName: 'id',
        );
        final csvText = utf8.decode(csvBytes);
        expect(csvText, contains('Tanggal,Barang / Jadwal,Aset Terkait'));
        expect(csvText, contains('""Split""'));
        expect(csvText, contains("'=CMD("));
        expect(csvText, contains('175000'));

        final pdfBytes = await MaintenanceReportExporter.buildPdf(
          items: items,
          logs: logs,
          assets: const <AssetIdentity>[asset],
          generatedAt: DateTime(2026, 11, 25),
          localeName: 'id',
        );
        expect(pdfBytes.length, greaterThan(500));
        expect(ascii.decode(pdfBytes.sublist(0, 4), allowInvalid: true), '%PDF');
      },
    );
  });
}
