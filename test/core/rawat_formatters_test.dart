import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:rawat/core/constants/rawat_formatters.dart';
import 'package:rawat/core/l10n/l10n_extensions.dart';
import 'package:rawat/features/maintenance/domain/entities/item_template.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_enums.dart';
import 'package:rawat/l10n/app_localizations.dart';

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

  group('RawatFormatters & L10N plural/unit rules', () {
    test('melokalisasi unit liter dan grammar singular/plural Inggris', () {
      final idL10n = lookupAppLocalizations(const Locale('id'));
      final enL10n = lookupAppLocalizations(const Locale('en'));

      expect(
        RawatFormatters.unitForTrigger(
          triggerType: TriggerType.usage,
          rawUnitLabel: 'liter',
          l10n: idL10n,
        ),
        'liter',
      );
      expect(
        RawatFormatters.unitForTrigger(
          triggerType: TriggerType.usage,
          rawUnitLabel: 'liter',
          l10n: enL10n,
        ),
        'liters',
      );
      expect(
        RawatFormatters.unitForTrigger(
          triggerType: TriggerType.usage,
          rawUnitLabel: 'km',
          l10n: enL10n,
        ),
        'km',
      );

      final motorTemplate = ItemTemplateCatalog.popular.firstWhere(
        (t) => t.id == 'tpl_motor_oil',
      );
      expect(motorTemplate.localizedUnit(enL10n), 'km');

      const gallonTemplate = ItemTemplate(
        id: 'tpl_gallon',
        name: 'Filter Air',
        category: MaintenanceCategory.homeElectronics,
        triggerType: TriggerType.usage,
        defaultInterval: 500,
        unitLabel: 'liter',
        defaultTechSpec: '',
      );
      expect(gallonTemplate.localizedUnit(enL10n), 'liters');

      expect(
        RawatFormatters.localizedRemainingFromValues(
          triggerType: TriggerType.time,
          remainingUnits: 1,
          rawUnitLabel: 'hari',
          l10n: enL10n,
        ),
        '1 day left',
      );
      expect(
        RawatFormatters.localizedRemainingFromValues(
          triggerType: TriggerType.time,
          remainingUnits: 3,
          rawUnitLabel: 'hari',
          l10n: enL10n,
        ),
        '3 days left',
      );
      expect(
        RawatFormatters.localizedRemainingFromValues(
          triggerType: TriggerType.time,
          remainingUnits: -1,
          rawUnitLabel: 'hari',
          l10n: enL10n,
        ),
        '1 day overdue',
      );
      expect(
        RawatFormatters.localizedRemainingFromValues(
          triggerType: TriggerType.time,
          remainingUnits: -2,
          rawUnitLabel: 'hari',
          l10n: enL10n,
        ),
        '2 days overdue',
      );
      expect(enL10n.snoozedMessage(1), 'Reminder snoozed for 1 day.');
      expect(enL10n.snoozedMessage(3), 'Reminder snoozed for 3 days.');
      expect(
        enL10n.restoreSuccessToast(1, 1),
        'Restored 1 item & 1 service log!',
      );
      expect(
        enL10n.summaryCounts(1, 2),
        '1 Item • 2 Service Logs',
      );
    });
  });
}
