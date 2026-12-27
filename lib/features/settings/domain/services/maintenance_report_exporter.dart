import 'dart:convert';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:rawat/core/constants/rawat_formatters.dart';
import 'package:rawat/features/maintenance/domain/entities/asset_identity.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_item.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_log.dart';

class MaintenanceReportExporter {
  const MaintenanceReportExporter._();

  static Future<Uint8List> buildCsvAsync({
    required List<MaintenanceItem> items,
    required List<MaintenanceLog> logs,
    required List<AssetIdentity> assets,
    required String localeName,
  }) =>
      Isolate.run(
        () => buildCsv(
          items: items,
          logs: logs,
          assets: assets,
          localeName: localeName,
        ),
      );

  static Future<Uint8List> buildPdfAsync({
    required List<MaintenanceItem> items,
    required List<MaintenanceLog> logs,
    required List<AssetIdentity> assets,
    required DateTime generatedAt,
    required String localeName,
  }) =>
      Isolate.run(
        () => buildPdf(
          items: items,
          logs: logs,
          assets: assets,
          generatedAt: generatedAt,
          localeName: localeName,
        ),
      );

  /// Menghasilkan file CSV (UTF-8 BOM) riwayat servis siap buka di Excel / Sheets.
  static Uint8List buildCsv({
    required List<MaintenanceItem> items,
    required List<MaintenanceLog> logs,
    required List<AssetIdentity> assets,
    required String localeName,
  }) {
    final isEn = localeName.startsWith('en');
    final itemsById = <String, MaintenanceItem>{
      for (final item in items) item.id: item,
    };
    final assetsById = <String, AssetIdentity>{
      for (final asset in assets) asset.id: asset,
    };

    final sortedLogs = List<MaintenanceLog>.of(logs)
      ..sort((a, b) => b.completedAt.compareTo(a.completedAt));

    final buffer = StringBuffer()
      ..write('\uFEFF')
      ..writeln(
        isEn
            ? 'Date,Item,Asset,Meter Reading,Cost (IDR),Compliance,Notes'
            : 'Tanggal,Barang / Jadwal,Aset Terkait,Angka Meter,Biaya (Rp),Ketepatan,Catatan',
      );

    for (final log in sortedLogs) {
      final item = itemsById[log.itemId];
      final asset =
          item?.assetId != null ? assetsById[item!.assetId!] : null;
      final dateStr = _isoDate(log.completedAt);
      final meterStr = log.meterReading != null && item != null
          ? '${log.meterReading} ${item.unitLabel}'
          : '-';
      final costStr = log.costAmount != null ? '${log.costAmount}' : '';
      final complianceStr = log.isOnTime
          ? (isEn ? 'On Time' : 'Tepat Waktu')
          : (isEn ? 'Snoozed / Late' : 'Ditunda / Terlambat');

      final row = <String>[
        _escapeCsv(dateStr),
        _escapeCsv(item?.name ?? log.itemId),
        _escapeCsv(asset?.name ?? '-'),
        _escapeCsv(meterStr),
        _escapeCsv(costStr),
        _escapeCsv(complianceStr),
        _escapeCsv(log.note),
      ].join(',');
      buffer.writeln(row);
    }

    return Uint8List.fromList(utf8.encode(buffer.toString()));
  }

  /// Menghasilkan PDF "Buku Riwayat Perawatan" untuk arsip atau bukti jual aset.
  static Future<Uint8List> buildPdf({
    required List<MaintenanceItem> items,
    required List<MaintenanceLog> logs,
    required List<AssetIdentity> assets,
    required DateTime generatedAt,
    required String localeName,
  }) async {
    final isEn = localeName.startsWith('en');
    final itemsById = <String, MaintenanceItem>{
      for (final item in items) item.id: item,
    };
    final assetsById = <String, AssetIdentity>{
      for (final asset in assets) asset.id: asset,
    };

    final sortedLogs = List<MaintenanceLog>.of(logs)
      ..sort((a, b) => b.completedAt.compareTo(a.completedAt));

    final totalCost = sortedLogs.fold<int>(
      0,
      (sum, log) => sum + (log.costAmount ?? 0),
    );
    final onTimeCount = sortedLogs.where((l) => l.isOnTime).length;
    final complianceText = sortedLogs.isEmpty
        ? '-'
        : '${((onTimeCount / sortedLogs.length) * 100).round()}%';

    final doc = pw.Document(
      title: isEn
          ? 'RawatRutin Maintenance Logbook'
          : 'Buku Riwayat Perawatan RawatRutin',
      author: 'RawatRutin',
    );

    final tableData = <List<String>>[
      <String>[
        isEn ? 'Date' : 'Tanggal',
        isEn ? 'Task / Asset' : 'Tugas / Aset',
        isEn ? 'Cost' : 'Biaya',
        isEn ? 'Status' : 'Status',
        isEn ? 'Notes' : 'Catatan',
      ],
      ...sortedLogs.map((log) {
        final item = itemsById[log.itemId];
        final asset =
            item?.assetId != null ? assetsById[item!.assetId!] : null;
        final title = asset != null
            ? '${item?.name ?? log.itemId} [${asset.name}]'
            : (item?.name ?? log.itemId);
        final cost = log.costAmount != null && log.costAmount! > 0
            ? RawatFormatters.currencyIdr(
                log.costAmount!,
                localeName: localeName,
              )
            : '-';
        final status = log.isOnTime
            ? (isEn ? 'On Time' : 'Tepat Waktu')
            : (isEn ? 'Delayed' : 'Ditunda');

        return <String>[
          _latin1(_isoDate(log.completedAt)),
          _latin1(title),
          _latin1(cost),
          _latin1(status),
          _latin1(log.note.isEmpty ? '-' : log.note),
        ];
      }),
    ];

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        build: (pw.Context context) => <pw.Widget>[
          pw.Text(
            _latin1(
              isEn
                  ? 'RawatRutin - Maintenance History Book'
                  : 'RawatRutin - Buku Riwayat Perawatan',
            ),
            style: const pw.TextStyle(
              fontSize: 18,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 6),
          pw.Text(
            _latin1(
              isEn
                  ? 'Generated: ${_isoDate(generatedAt)} | Total Logs: ${sortedLogs.length} | Total Cost: ${RawatFormatters.currencyIdr(totalCost, localeName: localeName)} | Compliance: $complianceText'
                  : 'Dicetak: ${_isoDate(generatedAt)} | Total Servis: ${sortedLogs.length} | Total Biaya: ${RawatFormatters.currencyIdr(totalCost, localeName: localeName)} | Kepatuhan: $complianceText',
            ),
            style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
          ),
          pw.SizedBox(height: 14),
          if (sortedLogs.isEmpty)
            pw.Text(
              _latin1(
                isEn
                    ? 'No maintenance history recorded yet.'
                    : 'Belum ada riwayat perawatan tercatat.',
              ),
            )
          else
            pw.TableHelper.fromTextArray(
              headers: tableData.first,
              data: tableData.sublist(1),
              headerStyle: const pw.TextStyle(
                fontSize: 9,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.white,
              ),
              headerDecoration: const pw.BoxDecoration(
                color: PdfColors.blueGrey800,
              ),
              cellStyle: const pw.TextStyle(fontSize: 8.5),
              cellPadding: const pw.EdgeInsets.symmetric(
                horizontal: 6,
                vertical: 5,
              ),
              columnWidths: <int, pw.TableColumnWidth>{
                0: const pw.FlexColumnWidth(1.3),
                1: const pw.FlexColumnWidth(2.4),
                2: const pw.FlexColumnWidth(1.4),
                3: const pw.FlexColumnWidth(1.3),
                4: const pw.FlexColumnWidth(2.6),
              },
            ),
        ],
      ),
    );

    return doc.save();
  }

  static String _isoDate(DateTime d) {
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '${d.year}-$m-$day';
  }

  /// Mencegah CSV formula injection (=, +, -, @) dan meloloskan koma/kutip.
  static String _escapeCsv(String raw) {
    var safe = raw.replaceAll('\r\n', ' ').replaceAll('\n', ' ').trim();
    if (safe.isNotEmpty &&
        (safe.startsWith('=') ||
            safe.startsWith('+') ||
            safe.startsWith('-') ||
            safe.startsWith('@'))) {
      safe = "'$safe";
    }
    final escaped = safe.replaceAll('"', '""');
    return '"$escaped"';
  }

  /// Font Type1 Helvetica bawaan PDF hanya mendukung karakter ASCII standar tanpa warning.
  static String _latin1(String raw) {
    final normalized = raw
        .replaceAll('\u2022', '-')
        .replaceAll('\u2014', '-')
        .replaceAll('\u2013', '-')
        .replaceAll('\u2018', "'")
        .replaceAll('\u2019', "'")
        .replaceAll('\u201C', '"')
        .replaceAll('\u201D', '"');
    final out = StringBuffer();
    for (final rune in normalized.runes) {
      if (rune >= 0x20 && rune <= 0x7E) {
        out.writeCharCode(rune);
      } else {
        out.write(' ');
      }
    }
    return out.toString();
  }
}
