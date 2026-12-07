import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:rawat/core/constants/rawat_formatters.dart';

void main() {
  setUpAll(() => initializeDateFormatting());

  group('RawatFormatters.shortDate', () {
    test('memakai nama bulan Indonesia untuk locale id', () {
      expect(
        RawatFormatters.shortDate(DateTime(2026, 8, 17)),
        '17 Agu 2026',
      );
      expect(
        RawatFormatters.shortDate(DateTime(2026, 12, 7), localeName: 'id'),
        '7 Des 2026',
      );
    });

    test('memakai nama bulan Inggris untuk locale en', () {
      expect(
        RawatFormatters.shortDate(DateTime(2026, 5, 1), localeName: 'en'),
        '1 May 2026',
      );
      expect(
        RawatFormatters.shortDate(DateTime(2026, 10, 31), localeName: 'en_US'),
        '31 Oct 2026',
      );
    });
  });
}
