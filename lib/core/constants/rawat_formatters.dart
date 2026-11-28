import 'package:intl/intl.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_enums.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_item.dart';
import 'package:rawat/l10n/app_localizations.dart';

/// Helper pemformatan tampilan murni (tanpa logika bisnis, mendukung locale id & en).
abstract final class RawatFormatters {
  static final NumberFormat _idFormat = NumberFormat.decimalPattern('id_ID');
  static final NumberFormat _enFormat = NumberFormat.decimalPattern('en_US');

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

  static const List<String> _shortMonthsEn = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static String number(int value, {String localeName = 'id'}) {
    return localeName.startsWith('en')
        ? _enFormat.format(value)
        : _idFormat.format(value);
  }

  static String shortDate(DateTime date, {String localeName = 'id'}) {
    final months = localeName.startsWith('en')
        ? _shortMonthsEn
        : _shortMonthsId;
    final month = months[date.month - 1];
    return '${date.day} $month ${date.year}';
  }

  static String unitForItem(MaintenanceItem item, AppLocalizations l10n) {
    if (item.triggerType == TriggerType.time && item.unitLabel == 'hari') {
      return l10n.unitDays;
    }
    return item.unitLabel;
  }

  static String localizedIntervalChip(
    MaintenanceItem item,
    AppLocalizations l10n,
  ) {
    return l10n.intervalEvery(
      number(item.intervalValue, localeName: l10n.localeName),
      unitForItem(item, l10n),
    );
  }

  static String localizedRemainingPrimary(
    MaintenanceItem item,
    DateTime now,
    AppLocalizations l10n,
  ) {
    final rem = item.remainingUnits(now);
    final absFormatted = number(rem.abs(), localeName: l10n.localeName);
    final remFormatted = number(rem, localeName: l10n.localeName);
    final unit = unitForItem(item, l10n);

    return switch (item.triggerType) {
      TriggerType.time => switch (rem) {
          < 0 => l10n.remainingDaysOverdue(absFormatted),
          0 => l10n.remainingDaysToday,
          _ => l10n.remainingDaysLeft(remFormatted),
        },
      TriggerType.usage => switch (rem) {
          < 0 => l10n.remainingUsageOverdue(absFormatted, unit),
          0 => l10n.remainingUsageDue,
          _ => l10n.remainingUsageLeft(remFormatted, unit),
        },
    };
  }

  static String localizedTargetSecondary(
    MaintenanceItem item,
    AppLocalizations l10n,
  ) {
    return switch (item.triggerType) {
      TriggerType.time =>
        shortDate(item.effectiveDueDate, localeName: l10n.localeName),
      TriggerType.usage => l10n.targetMeterLabel(
          number(item.targetMeter, localeName: l10n.localeName),
          unitForItem(item, l10n),
        ),
    };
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

  static String intervalChipLabel(MaintenanceItem item) {
    return 'Tiap ${number(item.intervalValue)} ${item.unitLabel}';
  }

  static String targetSecondaryLabel(MaintenanceItem item) {
    return switch (item.triggerType) {
      TriggerType.time => shortDate(item.effectiveDueDate),
      TriggerType.usage =>
        'Target ${number(item.targetMeter)} ${item.unitLabel}',
    };
  }
}
