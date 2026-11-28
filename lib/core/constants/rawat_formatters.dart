import 'package:intl/intl.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_enums.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_item.dart';

/// Helper pemformatan tampilan murni (tanpa logika bisnis, hanya string UI).
abstract final class RawatFormatters {
  static final NumberFormat _intFormat = NumberFormat.decimalPattern('id_ID');

  static const List<String> _shortMonthsId = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  static String number(int value) => _intFormat.format(value);

  static String shortDate(DateTime date) {
    final month = _shortMonthsId[date.month - 1];
    return '${date.day} $month ${date.year}';
  }

  static String intervalChipLabel(MaintenanceItem item) {
    return 'Tiap ${number(item.intervalValue)} ${item.unitLabel}';
  }

  static String remainingPrimaryLabel(MaintenanceItem item, DateTime now) {
    final rem = item.remainingUnits(now);
    return switch (item.triggerType) {
      TriggerType.time => switch (rem) {
          < 0 => 'Terlambat ${number(rem.abs())} hari',
          0 => 'Jatuh tempo hari ini',
          _ => 'Sisa ${number(rem)} hari lagi',
        },
      TriggerType.usage => switch (rem) {
          < 0 => 'Lewat ${number(rem.abs())} ${item.unitLabel}',
          0 => 'Tepat batas servis',
          _ => 'Sisa ${number(rem)} ${item.unitLabel}',
        },
    };
  }

  static String targetSecondaryLabel(MaintenanceItem item) {
    return switch (item.triggerType) {
      TriggerType.time => shortDate(item.effectiveDueDate),
      TriggerType.usage =>
        'Target ${number(item.targetMeter)} ${item.unitLabel}',
    };
  }
}
