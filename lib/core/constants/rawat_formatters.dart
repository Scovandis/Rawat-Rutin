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

  static String unitForTrigger({
    required TriggerType triggerType,
    required String rawUnitLabel,
    required AppLocalizations l10n,
  }) {
    if (triggerType == TriggerType.time && rawUnitLabel == 'hari') {
      return l10n.unitDays;
    }
    return rawUnitLabel;
  }

  static String unitForItem(MaintenanceItem item, AppLocalizations l10n) {
    return unitForTrigger(
      triggerType: item.triggerType,
      rawUnitLabel: item.unitLabel,
      l10n: l10n,
    );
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

  static String localizedRemainingFromValues({
    required TriggerType triggerType,
    required int remainingUnits,
    required String rawUnitLabel,
    required AppLocalizations l10n,
  }) {
    final absFormatted = number(
      remainingUnits.abs(),
      localeName: l10n.localeName,
    );
    final remFormatted = number(remainingUnits, localeName: l10n.localeName);
    final unit = unitForTrigger(
      triggerType: triggerType,
      rawUnitLabel: rawUnitLabel,
      l10n: l10n,
    );

    return switch (triggerType) {
      TriggerType.time => switch (remainingUnits) {
          < 0 => l10n.remainingDaysOverdue(absFormatted),
          0 => l10n.remainingDaysToday,
          _ => l10n.remainingDaysLeft(remFormatted),
        },
      TriggerType.usage => switch (remainingUnits) {
          < 0 => l10n.remainingUsageOverdue(absFormatted, unit),
          0 => l10n.remainingUsageDue,
          _ => l10n.remainingUsageLeft(remFormatted, unit),
        },
    };
  }

  static String localizedRemainingPrimary(
    MaintenanceItem item,
    DateTime now,
    AppLocalizations l10n,
  ) {
    return localizedRemainingFromValues(
      triggerType: item.triggerType,
      remainingUnits: item.remainingUnits(now),
      rawUnitLabel: item.unitLabel,
      l10n: l10n,
    );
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
}
