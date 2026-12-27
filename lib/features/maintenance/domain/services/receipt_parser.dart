import 'package:equatable/equatable.dart';

/// Hasil ekstraksi terstruktur dari teks mentah struk bengkel/toko (Pure Dart).
class ParsedReceiptData extends Equatable {
  const ParsedReceiptData({
    required this.summaryNote,
    this.totalAmount,
    this.receiptDate,
    this.merchantName,
  });

  final int? totalAmount;
  final DateTime? receiptDate;
  final String? merchantName;
  final String summaryNote;

  @override
  List<Object?> get props => <Object?>[
        totalAmount,
        receiptDate,
        merchantName,
        summaryNote,
      ];
}

class ReceiptParser {
  const ReceiptParser._();

  static final RegExp _totalKeywordRegex = RegExp(
    r'\b(grand\s*total|total\s*bayar|total\s*tagihan|total\s*harga|total|jumlah|amount|tagihan|bayar)\b',
    caseSensitive: false,
  );

  static final RegExp _currencyAmountRegex = RegExp(
    r'(?:rp\.?|idr)?\s*(\d{1,3}(?:[.,]\d{3})+|\d{4,9})(?:[.,]\d{2})?',
    caseSensitive: false,
  );

  static final RegExp _isoDateRegex = RegExp(
    r'\b(20\d{2})[-/](\d{1,2})[-/](\d{1,2})\b',
  );

  static final RegExp _dmyDateRegex = RegExp(
    r'\b(\d{1,2})[-/](\d{1,2})[-/]((?:20)?\d{2})\b',
  );

  static final RegExp _namedMonthDateRegex = RegExp(
    r'\b(\d{1,2})\s+([a-zA-Z]{3,9})\s+(20\d{2})\b',
  );

  static const Map<String, int> _monthMap = <String, int>{
    'jan': 1,
    'januari': 1,
    'january': 1,
    'feb': 2,
    'februari': 2,
    'february': 2,
    'mar': 3,
    'maret': 3,
    'march': 3,
    'apr': 4,
    'april': 4,
    'mei': 5,
    'may': 5,
    'jun': 6,
    'juni': 6,
    'june': 6,
    'jul': 7,
    'juli': 7,
    'july': 7,
    'agu': 8,
    'agustus': 8,
    'aug': 8,
    'august': 8,
    'sep': 9,
    'sept': 9,
    'september': 9,
    'okt': 10,
    'oktober': 10,
    'oct': 10,
    'october': 10,
    'nov': 11,
    'november': 11,
    'des': 12,
    'desember': 12,
    'dec': 12,
    'december': 12,
  };

  static ParsedReceiptData parse(String rawText) {
    final lines = rawText
        .split(RegExp(r'\r?\n'))
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList(growable: false);

    if (lines.isEmpty) {
      return const ParsedReceiptData(summaryNote: '');
    }

    final merchantName = _extractMerchant(lines);
    final receiptDate = _extractDate(lines);
    final totalAmount = _extractTotalAmount(lines);
    final summaryNote = _buildSummaryNote(
      lines: lines,
      merchantName: merchantName,
    );

    return ParsedReceiptData(
      totalAmount: totalAmount,
      receiptDate: receiptDate,
      merchantName: merchantName,
      summaryNote: summaryNote,
    );
  }

  static String? _extractMerchant(List<String> lines) {
    for (final line in lines.take(4)) {
      final lower = line.toLowerCase();
      if (lower.startsWith('struk') ||
          lower.startsWith('nota') ||
          lower.startsWith('receipt') ||
          lower.startsWith('invoice') ||
          lower.startsWith('tgl') ||
          lower.startsWith('tanggal') ||
          lower.startsWith('date')) {
        continue;
      }
      if (RegExp(r'^[\d\s\-/:.+]+$').hasMatch(line)) {
        continue;
      }
      if (line.length >= 3) {
        return line;
      }
    }
    return null;
  }

  static DateTime? _extractDate(List<String> lines) {
    for (final line in lines) {
      final iso = _isoDateRegex.firstMatch(line);
      if (iso != null) {
        final y = int.tryParse(iso.group(1)!);
        final m = int.tryParse(iso.group(2)!);
        final d = int.tryParse(iso.group(3)!);
        final parsed = _safeDate(y, m, d);
        if (parsed != null) return parsed;
      }

      final named = _namedMonthDateRegex.firstMatch(line);
      if (named != null) {
        final d = int.tryParse(named.group(1)!);
        final m = _monthMap[named.group(2)!.toLowerCase()];
        final y = int.tryParse(named.group(3)!);
        final parsed = _safeDate(y, m, d);
        if (parsed != null) return parsed;
      }

      final dmy = _dmyDateRegex.firstMatch(line);
      if (dmy != null) {
        final d = int.tryParse(dmy.group(1)!);
        final m = int.tryParse(dmy.group(2)!);
        var y = int.tryParse(dmy.group(3)!);
        if (y != null && y < 100) {
          y += 2000;
        }
        final parsed = _safeDate(y, m, d);
        if (parsed != null) return parsed;
      }
    }
    return null;
  }

  static DateTime? _safeDate(int? y, int? m, int? d) {
    if (y == null || m == null || d == null) return null;
    if (y < 2000 || y > 2100 || m < 1 || m > 12 || d < 1 || d > 31) {
      return null;
    }
    final dt = DateTime(y, m, d);
    if (dt.year != y || dt.month != m || dt.day != d) {
      return null;
    }
    return dt;
  }

  static int? _extractTotalAmount(List<String> lines) {
    // 1. Cari baris yang memuat kata kunci TOTAL/JUMLAH (scan dari bawah ke atas, grand total menang).
    int? keywordCandidate;
    for (var i = lines.length - 1; i >= 0; i--) {
      final line = lines[i];
      if (!_totalKeywordRegex.hasMatch(line)) {
        continue;
      }
      final lower = line.toLowerCase();
      if (lower.contains('kembali') || lower.contains('change')) {
        continue;
      }
      final amounts = _amountsInLine(line);
      if (amounts.isNotEmpty) {
        keywordCandidate = amounts.last;
        if (lower.contains('grand') || lower.contains('total')) {
          return keywordCandidate;
        }
      } else if (i + 1 < lines.length) {
        final nextAmounts = _amountsInLine(lines[i + 1]);
        if (nextAmounts.isNotEmpty) {
          return nextAmounts.last;
        }
      }
    }
    if (keywordCandidate != null) {
      return keywordCandidate;
    }

    // 2. Fallback: nominal terbesar bertanda Rp/IDR atau angka ribuan valid di struk.
    var maxExplicitRp = 0;
    var maxPlausible = 0;
    for (final line in lines) {
      final lower = line.toLowerCase();
      if (lower.contains('telp') ||
          lower.contains('wa') ||
          lower.contains('hp') ||
          lower.contains('npwp')) {
        continue;
      }
      final hasRp = lower.contains('rp') || lower.contains('idr');
      for (final val in _amountsInLine(line)) {
        if (hasRp && val > maxExplicitRp) {
          maxExplicitRp = val;
        } else if (val >= 1000 && val <= 500000000 && val > maxPlausible) {
          maxPlausible = val;
        }
      }
    }

    if (maxExplicitRp > 0) return maxExplicitRp;
    return maxPlausible > 0 ? maxPlausible : null;
  }

  static List<int> _amountsInLine(String line) {
    final results = <int>[];
    // Abaikan baris yang mirip nomor telepon panjang berawalan 08/+62.
    if (RegExp(r'\b08\d{7,}\b').hasMatch(line) || line.contains('+62')) {
      return results;
    }
    for (final match in _currencyAmountRegex.allMatches(line)) {
      final rawDigits = match.group(1);
      if (rawDigits == null) continue;
      final normalized = rawDigits.replaceAll('.', '').replaceAll(',', '');
      final value = int.tryParse(normalized);
      if (value != null && value >= 500 && value <= 500000000) {
        results.add(value);
      }
    }
    return results;
  }

  static String _buildSummaryNote({
    required List<String> lines,
    required String? merchantName,
  }) {
    final filtered = <String>[];
    for (final line in lines) {
      final lower = line.toLowerCase();
      if (lower.startsWith('terima kasih') ||
          lower.startsWith('thank you') ||
          RegExp(r'^[-=*_]{3,}$').hasMatch(line)) {
        continue;
      }
      filtered.add(line);
      if (filtered.length >= 6) {
        break;
      }
    }
    if (filtered.isEmpty && merchantName != null) {
      return merchantName;
    }
    return filtered.join('\n');
  }
}
