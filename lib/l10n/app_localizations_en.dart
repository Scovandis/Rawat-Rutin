// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'RawatRutin';

  @override
  String get localBadge => '✓ Local';

  @override
  String get scopePersonal => 'Personal';

  @override
  String get scopeHousehold => 'Home';

  @override
  String get scopeHouseholdFull => 'Shared Home';

  @override
  String get catAll => 'All';

  @override
  String get filterCategoryLabel => 'Category';

  @override
  String get filterStatusUrgent => 'Urgent';

  @override
  String filterChipCount(String label, int count) {
    return '$label ($count)';
  }

  @override
  String get emptyFilterTitle => 'No Matching Items';

  @override
  String get emptyFilterDesc =>
      'Try changing or clearing the filter to see other items.';

  @override
  String get clearFilterAction => 'Clear Filter';

  @override
  String get searchTooltip => 'Search items';

  @override
  String get searchHint => 'Search item or spare part name';

  @override
  String get searchCloseTooltip => 'Close search';

  @override
  String get catVehicle => 'Vehicle';

  @override
  String get catHomeElectronics => 'Home Electronics';

  @override
  String get catHobby => 'Hobby';

  @override
  String get catPersonalHealth => 'Personal Health';

  @override
  String get catPowerTools => 'Power Tools';

  @override
  String get triggerTime => 'Time-Based';

  @override
  String get triggerUsage => 'Usage / Meter-Based';

  @override
  String get triggerTimeShort => 'Time (Days)';

  @override
  String get triggerUsageShort => 'Meter (Km/L)';

  @override
  String get statusOverdue => 'Overdue';

  @override
  String get statusCritical => 'Critical';

  @override
  String get statusSoon => 'Soon';

  @override
  String get statusSafe => 'Safe';

  @override
  String healthSemantics(int percent) {
    return 'Maintenance condition $percent percent';
  }

  @override
  String get unitDays => 'days';

  @override
  String get unitLiters => 'liters';

  @override
  String intervalEvery(String value, String unit) {
    return 'Every $value $unit';
  }

  @override
  String remainingDaysOverdue(String count) {
    return '$count days overdue';
  }

  @override
  String get remainingDaysOverdueOne => '1 day overdue';

  @override
  String get remainingDaysToday => 'Due today';

  @override
  String remainingDaysLeft(String count) {
    return '$count days left';
  }

  @override
  String get remainingDaysLeftOne => '1 day left';

  @override
  String remainingUsageOverdue(String count, String unit) {
    return '$count $unit overdue';
  }

  @override
  String get remainingUsageDue => 'Service limit reached';

  @override
  String remainingUsageLeft(String count, String unit) {
    return '$count $unit left';
  }

  @override
  String targetMeterLabel(String value, String unit) {
    return 'Target $value $unit';
  }

  @override
  String get navHome => 'Home';

  @override
  String get navShopping => 'Shopping';

  @override
  String get navBackup => 'Settings';

  @override
  String dashboardAttention(String date, int count) {
    return '$date • $count need attention';
  }

  @override
  String dashboardSortUrgency(String date) {
    return '$date • By Urgency';
  }

  @override
  String get addItemTooltip => 'Add Item';

  @override
  String get loadErrorTitle => 'Failed to Load Schedule';

  @override
  String get reloadAction => 'Reload';

  @override
  String get emptyCategoryTitle => 'No Items in This Category';

  @override
  String emptyScopeTitle(String scope) {
    return 'No $scope Schedules Yet';
  }

  @override
  String get emptyDashboardDesc =>
      'Add items from popular templates (AC, Motorbike, Water Filter, Aquarium, Vitamins) in just 3 quick fields.';

  @override
  String get addItemButton => 'Add Item';

  @override
  String get completeTodayButton => 'Done Today';

  @override
  String resetToastMessage(String itemName) {
    return '$itemName reset to 100%';
  }

  @override
  String get addNoteShort => '+ Note';

  @override
  String get undoAction => 'Undo';

  @override
  String updateMeterTitle(String unit) {
    return 'Update $unit Reading';
  }

  @override
  String updateMeterSubtitle(String itemName, String target, String unit) {
    return '$itemName • Service target: $target $unit';
  }

  @override
  String currentReadingLabel(String unit) {
    return 'Current reading ($unit)';
  }

  @override
  String get invalidNumberError => 'Enter a valid number.';

  @override
  String minMeterError(String min, String unit) {
    return 'Minimum $min $unit (last service reading).';
  }

  @override
  String get saveCurrentReading => 'Save Current Reading';

  @override
  String get techNoteTitle => 'Technical Service Note';

  @override
  String get techNoteHint =>
      'Example: Shell 10W-40 oil, AC technician phone, service cost';

  @override
  String get saveNoteButton => 'Save Note';

  @override
  String get editItemTitle => 'Edit Item';

  @override
  String get addItemTitle => 'Add Item';

  @override
  String get saveChangesButton => 'Save Changes';

  @override
  String get startTrackingButton => 'Start Tracking';

  @override
  String get templatesHeading => 'Ready Templates (1-Tap Auto-Fill)';

  @override
  String get requiredInfoHeading => 'Required Info (3 Steps)';

  @override
  String get fieldItemNameLabel => '1. Item / Maintenance Name';

  @override
  String get fieldItemNameHint => 'e.g. Bedroom AC Cleaning';

  @override
  String get fieldItemNameError => 'Item name is required';

  @override
  String get fieldTriggerLabel => '2. Trigger & Maintenance Cycle';

  @override
  String get fieldIntervalLabel => 'Every (Interval)';

  @override
  String get fieldIntervalError => 'Must be > 0';

  @override
  String get intervalSnackError => 'Cycle interval must be a number > 0.';

  @override
  String get fieldUnitLabel => 'Unit';

  @override
  String get fieldUnitHint => 'km / liters';

  @override
  String get fieldLastServicedLabel => '3. When Was It Last Serviced?';

  @override
  String datePrefixLabel(String date) {
    return 'Date: $date';
  }

  @override
  String get fieldLastMeterLabel => 'Last Service Meter';

  @override
  String get fieldCurrentMeterLabel => 'Current Meter';

  @override
  String fieldCurrentMeterMinError(int min) {
    return 'Min $min';
  }

  @override
  String get optionalSectionHeading => 'Category, Home & Specs (Optional)';

  @override
  String get fieldCategoryLabel => 'Category / Room';

  @override
  String get fieldAssigneeLabel => 'Household Assignee';

  @override
  String get fieldAssigneeHint => 'e.g. Alex / Spouse';

  @override
  String get fieldSparePartLabel => 'Spare Parts / Supplies to Buy';

  @override
  String get fieldSparePartHint => 'Auto-added to Shopping tab before service';

  @override
  String get fieldTechSpecLabel => 'Specs / Technician Contact Note';

  @override
  String get fieldTechSpecHint =>
      'e.g. 10-inch filter, 10W-40 oil, technician phone';

  @override
  String get detailFallbackTitle => 'Item Details';

  @override
  String get itemNotFoundTitle => 'Item Not Found';

  @override
  String get editItemTooltip => 'Edit Item';

  @override
  String get deleteItemTooltip => 'Delete Item';

  @override
  String get recordServiceCta => 'Log Service & Reset 100%';

  @override
  String get deleteDialogTitle => 'Delete Item?';

  @override
  String deleteDialogBody(String name) {
    return 'All schedules and history for \"$name\" will be permanently deleted.';
  }

  @override
  String get cancelButton => 'Cancel';

  @override
  String get deleteButton => 'Delete';

  @override
  String snoozedMessage(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return 'Reminder snoozed for $_temp0.';
  }

  @override
  String get cycleStatusLabel => 'Cycle Status';

  @override
  String get lastServicedLabel => 'Last Serviced';

  @override
  String get nextTargetLabel => 'Next Target';

  @override
  String get snooze1Day => 'Snooze 1 Day';

  @override
  String get snooze3Days => 'Snooze 3 Days';

  @override
  String updateReadingButton(String reading, String unit) {
    return 'Update Reading ($reading $unit)';
  }

  @override
  String get techSpecsCardTitle => 'Technical Specs & Supplies';

  @override
  String get techSpecsEmpty =>
      'No technical specs yet (tap the edit icon above to add oil type, filter size, or technician contact).';

  @override
  String routineSparePartLabel(String part) {
    return 'Routine spare part: $part';
  }

  @override
  String historyHeading(int count) {
    return 'Service History ($count)';
  }

  @override
  String get historyEmpty =>
      'No service history logs recorded for this item yet.';

  @override
  String historyAtMeter(String date, String meter, String unit) {
    return '$date • At $meter $unit';
  }

  @override
  String get historyTapToAddNote => 'Tap edit icon to add service note';

  @override
  String get editNoteTooltip => 'Edit Note';

  @override
  String get saveNoteFailed => 'Failed to save service note.';

  @override
  String get shoppingTitle => 'Spare Parts Shopping List';

  @override
  String get shoppingLoadError => 'Failed to Load Shopping List';

  @override
  String get shoppingEmptyTitle => 'No Spare Parts Needed Right Now';

  @override
  String get shoppingEmptyDesc =>
      'When maintenance is within 7 days or below 25% health, required spare parts appear here automatically.';

  @override
  String get shoppingBanner =>
      'Automatically gathered from items nearing service (within 7 days / <= 25% health).';

  @override
  String shoppingForItem(String itemName, String urgency) {
    return 'For: $itemName • $urgency';
  }

  @override
  String shoppingSpecs(String spec) {
    return 'Specs: $spec';
  }

  @override
  String get viewItemButton => 'View Item';

  @override
  String get backupTitle => 'Settings & Backup';

  @override
  String get languageCardTitle => 'App Language';

  @override
  String get languageCardDesc =>
      'Switch RawatRutin interface language immediately.';

  @override
  String get languageSystem => 'System Default';

  @override
  String get languageIndonesian => 'Indonesian';

  @override
  String get languageEnglish => 'English';

  @override
  String get themeCardTitle => 'Appearance Theme';

  @override
  String get themeCardDesc =>
      'Choose system default, light mode, or dark mode.';

  @override
  String get themeSystem => 'System Default';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get offlineCardTitle => '100% Offline-First & Private';

  @override
  String get offlineCardDesc =>
      'All schedules and service logs are stored locally on your device so it opens instantly in a garage or basement without internet.';

  @override
  String get exportJsonButton => 'Export & Copy JSON Backup';

  @override
  String get importJsonButton => 'Import / Restore from JSON';

  @override
  String get exportSuccessToast => 'JSON backup created & copied to Clipboard!';

  @override
  String restoreSuccessToast(int items, int logs) {
    String _temp0 = intl.Intl.pluralLogic(
      items,
      locale: localeName,
      other: '$items items',
      one: '1 item',
    );
    String _temp1 = intl.Intl.pluralLogic(
      logs,
      locale: localeName,
      other: '$logs service logs',
      one: '1 service log',
    );
    return 'Restored $_temp0 & $_temp1!';
  }

  @override
  String summaryCounts(int items, int logs) {
    String _temp0 = intl.Intl.pluralLogic(
      items,
      locale: localeName,
      other: '$items Items',
      one: '1 Item',
    );
    String _temp1 = intl.Intl.pluralLogic(
      logs,
      locale: localeName,
      other: '$logs Service Logs',
      one: '1 Service Log',
    );
    return '$_temp0 • $_temp1';
  }

  @override
  String lastProcessedLabel(String date) {
    return 'Last processed: $date';
  }

  @override
  String get restoreSheetTitle => 'Restore JSON Backup';

  @override
  String get restoreSheetDesc =>
      'Paste your RawatRutin JSON backup text below to restore all schedules and history.';

  @override
  String get restoreNowButton => 'Restore Now';

  @override
  String get tplAcName => 'Living Room AC Wash';

  @override
  String get tplAcSpec =>
      'Clean indoor/outdoor evaporator & check refrigerant pressure';

  @override
  String get tplMotorOilName => 'Motorbike Oil Change';

  @override
  String get tplMotorOilSpec =>
      'Oil type: SAE 10W-40 Synthetic • 0.8L capacity';

  @override
  String get tplMotorOilPart => 'Motorbike Engine Oil 10W-40';

  @override
  String get tplWaterFilterName => 'RO Water Filter Change';

  @override
  String get tplWaterFilterSpec =>
      'Filter size: 10 inch • 5-micron PP sediment';

  @override
  String get tplWaterFilterPart => '10-inch Water Filter Cartridge';

  @override
  String get tplFridgeName => 'Clean Fridge Condenser';

  @override
  String get tplFridgeSpec =>
      'Clean rear condenser dust & inspect door gasket seal';

  @override
  String get tplAquariumName => 'Aquarium Water Change';

  @override
  String get tplAquariumSpec =>
      'Change 30% water + dechlorinator & rinse filter media';

  @override
  String get tplAquariumPart => 'Aquarium Dechlorinator Liquid';

  @override
  String get tplPlantName => 'Fertilize Houseplants';

  @override
  String get tplPlantSpec =>
      'Light organic/NPK liquid fertilizer in the morning';

  @override
  String get tplPlantPart => 'Liquid Plant Fertilizer';

  @override
  String get tplToothbrushName => 'Replace Toothbrush';

  @override
  String get tplToothbrushSpec => 'Soft bristle brush head';

  @override
  String get tplToothbrushPart => 'New Soft Toothbrush';

  @override
  String get tplVitaminName => 'Daily Vitamins';

  @override
  String get tplVitaminSpec => '1 capsule after breakfast';

  @override
  String get tplVitaminPart => 'Daily Vitamin Supplement';

  @override
  String get notifChannelName => 'Maintenance Reminders';

  @override
  String get notifChannelDesc =>
      'Staged 3-day preparation and due-day maintenance reminders.';

  @override
  String notifPrepTitle(String itemName) {
    return '3-Day Prep: $itemName';
  }

  @override
  String notifPrepBodyWithPart(String part) {
    return 'Maintenance in 3 days. Prepare $part!';
  }

  @override
  String get notifPrepBodyNoPart =>
      'Maintenance is due in 3 days. Prepare your schedule or technician now.';

  @override
  String notifDueTitle(String itemName) {
    return 'Time for Maintenance: $itemName';
  }

  @override
  String notifDueBody(String itemName) {
    return 'Today is maintenance day for $itemName. Tap \"Done Today\" once completed.';
  }

  @override
  String notifWarrantyTitle(String assetName) {
    return 'Warranty 30-Day Notice: $assetName';
  }

  @override
  String notifWarrantyBody(String assetName) {
    return 'Warranty for $assetName expires in 30 days. Check your receipt before it expires.';
  }

  @override
  String get errDatabaseLoadItems => 'Failed to load maintenance items.';

  @override
  String get errItemNotFound => 'Item not found.';

  @override
  String get errDatabaseLoadDetail => 'Failed to load item details.';

  @override
  String get errDatabaseLoadLogs => 'Failed to load service history.';

  @override
  String get errDatabaseSaveItem => 'Failed to save item data.';

  @override
  String get errDatabaseDeleteItem => 'Failed to delete item.';

  @override
  String get errDatabaseComplete => 'Failed to record completion.';

  @override
  String get errDatabaseUndo => 'Failed to undo service record.';

  @override
  String get errDatabaseUpdateNote => 'Failed to update service note.';

  @override
  String get errDatabaseUpdateMeter => 'Failed to update meter reading.';

  @override
  String get errDatabaseSnooze => 'Failed to snooze reminder.';

  @override
  String get errLogNotFound => 'Service history not found.';

  @override
  String get errShoppingLoad => 'Failed to load shopping list status.';

  @override
  String get errShoppingToggle => 'Failed to update shopping item status.';

  @override
  String errValidMeterBelowLast(String min, String unit) {
    return 'Meter reading cannot be lower than the last service ($min $unit).';
  }

  @override
  String get errValidNameRequired => 'Item name is required.';

  @override
  String get errValidIntervalPositive =>
      'Maintenance cycle must be greater than 0.';

  @override
  String get errValidCurrentMeterBelowLast =>
      'Current meter cannot be lower than the last serviced reading.';

  @override
  String get errValidSnoozeRange =>
      'Snooze duration must be between 1 and 7 days.';

  @override
  String get errBackupExport => 'Failed to export JSON backup.';

  @override
  String get errBackupEmpty =>
      'JSON payload is empty. Please paste your backup text first.';

  @override
  String get errBackupTooLarge => 'Backup payload exceeds the safe 5 MB limit.';

  @override
  String get errBackupInvalidObject =>
      'JSON format is not recognized as a RawatRutin backup.';

  @override
  String get errBackupWrongApp => 'Backup does not belong to RawatRutin.';

  @override
  String get errBackupUnsupportedSchema =>
      'Incomplete backup structure or unsupported schema version.';

  @override
  String get errBackupInvalidEntry =>
      'Invalid item entry found inside JSON backup.';

  @override
  String get errBackupCorruptColumns =>
      'Required item fields (id/name/cycle/date) are missing or corrupted.';

  @override
  String get errBackupMalformedJson =>
      'Malformed JSON text. Please check brackets or quotes.';

  @override
  String get errBackupRestoreFailed =>
      'Failed to restore data. Ensure the JSON payload is complete and valid.';

  @override
  String get errUnexpected => 'Something went wrong. Please try again.';

  @override
  String get notifCardTitle => 'Reminders & Notifications';

  @override
  String get notifCardDesc =>
      'Local reminders are scheduled at 08:30 AM on 3-day prep and due day.';

  @override
  String notifPendingCount(int count) {
    return '$count active scheduled reminders';
  }

  @override
  String get notifTestButton => 'Send Test Notification';

  @override
  String get notifTestTitle => 'RawatRutin Reminder Test';

  @override
  String get notifTestBody =>
      'Local notifications and reminder channels are working properly on this device.';

  @override
  String get notifTestSuccess =>
      'Test notification sent! Check your device status bar.';

  @override
  String get notifTestDenied =>
      'Notification permission is disabled. Enable it in system Settings.';

  @override
  String get notifSimulateButton => 'Simulate Real Item Alarm (5s)';

  @override
  String notifSimulateScheduled(String itemName) {
    return 'Real alarm scheduled for \"$itemName\" (fires in ~5s).';
  }

  @override
  String get notifSimulateEmpty =>
      'Add at least 1 time-based item to simulate.';

  @override
  String get notifBatteryHint =>
      'Samsung/Xiaomi tip: Set RawatRutin battery usage to \"Unrestricted\" and exclude it from Deep Sleeping apps so 08:30 AM alarms arrive on time.';

  @override
  String get supportCardTitle => 'Feedback & Privacy';

  @override
  String get supportCardDesc =>
      'Manage automatic crash reports, send suggestions to the developer, or read the privacy policy.';

  @override
  String get crashReportingToggleTitle => 'Automatic Crash Reports';

  @override
  String get crashReportingToggleDesc =>
      'Send technical crash diagnostics via Firebase Crashlytics to help fix bugs (never includes personal logs, schedules, or photos).';

  @override
  String get crashTestButton => 'Simulate Test Crash (Dev)';

  @override
  String get feedbackButton => 'Feedback & Suggestions';

  @override
  String get feedbackEmailSubject => 'RawatRutin Feedback';

  @override
  String get feedbackEmailPrompt =>
      'Write your feedback, suggestions, or issue here:';

  @override
  String get feedbackDeviceInfoHeader =>
      'Device info (optional, feel free to remove):';

  @override
  String get feedbackNoEmailApp =>
      'No email app found on this device. Contact hwaheedxy354@gmail.com.';

  @override
  String get privacyPolicyButton => 'Privacy Policy';

  @override
  String get privacyDialogTitle => 'Privacy Policy';

  @override
  String get privacySummaryOffline =>
      'All schedules, asset cards, asset/receipt photos (rawat_photos), service logs, and widget snapshots stay 100% local on your device. Receipt scanning runs on-device via Google ML Kit without sending data or photos to RawatRutin servers.';

  @override
  String get privacySummaryFeedback =>
      'On Android, Firebase Crashlytics is enabled by default solely for technical crash diagnostics without personal records (toggleable anytime in Settings). Notification and startup permissions power local 08:30 AM H-3, due-day, and 30-day warranty reminders; Feedback pre-fills an email draft sent only if you tap send.';

  @override
  String get privacyReadOnlineButton => 'Read Full Policy (Web)';

  @override
  String get privacyOpenBrowserError =>
      'No browser app found to open the privacy policy link.';

  @override
  String get closeAction => 'Close';

  @override
  String get addFromTemplateButton => 'Add from Template Pack';

  @override
  String get templatePacksTitle => 'Choose Maintenance Pack';

  @override
  String get templatePacksSubtitle =>
      'Pick a category and bundle to activate multiple schedules and alarms at once.';

  @override
  String get templateAllCategories => 'All Categories';

  @override
  String templateTaskCountChip(int count) {
    return '$count tasks';
  }

  @override
  String get templateCreateAssetToggle => 'Also create Asset Identity Card';

  @override
  String get templateAssetNameLabel => 'Asset / Bundle Name';

  @override
  String get templateStartDatePrefix => 'Start:';

  @override
  String templateSaveSelectedButton(int count) {
    return 'Save $count Tasks & Activate Alarms';
  }

  @override
  String templateSavedToast(int count) {
    return '$count maintenance schedules added.';
  }

  @override
  String get templatePickAtLeastOne => 'Select at least 1 task to save.';

  @override
  String get saveJsonFileButton => 'Save as JSON File (.json)';

  @override
  String get shareJsonFileButton => 'Share Backup File';

  @override
  String get backupFileSavedToast => 'Backup file saved.';

  @override
  String get backupFileSaveCancelled => 'File save was cancelled or failed.';

  @override
  String get pickJsonFileButton => 'Choose .json File';

  @override
  String get restoreModeLabel => 'Restore Mode:';

  @override
  String get restoreModeOverwrite => 'Overwrite';

  @override
  String get restoreModeMerge => 'Merge';

  @override
  String get restoreModeMergeHint =>
      'Existing items stay intact; new items and logs from the backup are added.';

  @override
  String get assetsScreenTitle => 'Asset Identity Cards';

  @override
  String get addAssetButton => 'Add Asset';

  @override
  String get editAssetTitle => 'Edit Asset';

  @override
  String get emptyAssetsTitle => 'No Asset Cards Yet';

  @override
  String get emptyAssetsDesc =>
      'Store brand, location, photos, custom spare-part specs, and H-30 warranty info in one offline card.';

  @override
  String get copySpecsButton => 'Copy Specs';

  @override
  String get specsCopiedToast =>
      'Specs copied and ready to paste into WhatsApp or notes.';

  @override
  String get assetBrandLabel => 'Brand / Model';

  @override
  String get assetLocationLabel => 'Storage Location';

  @override
  String get assetSpecsCardTitle => 'Quick Specs (Custom Key-Value)';

  @override
  String get assetAddSpecButton => 'Add Spec Field';

  @override
  String get assetSpecKeyLabel => 'Label (e.g. Tire Size)';

  @override
  String get assetSpecValueLabel => 'Value (e.g. 195/65 R15)';

  @override
  String get assetWarrantyCardTitle => 'Purchase & Warranty Info';

  @override
  String get assetPurchaseDateLabel => 'Purchase Date';

  @override
  String get assetPurchasePriceLabel => 'Purchase Price (Rp)';

  @override
  String get assetVendorLabel => 'Store / Seller';

  @override
  String get assetSerialLabel => 'Serial Number';

  @override
  String get assetWarrantyDateLabel => 'Warranty Expiry Date';

  @override
  String get assetPhotoLabel => 'Asset Photo';

  @override
  String get assetReceiptPhotoLabel => 'Receipt Photo';

  @override
  String get assetPickGallery => 'Choose Photo / Files';

  @override
  String get assetTakePhoto => 'Take Photo';

  @override
  String get assetClearDate => 'Clear Date';

  @override
  String assetWarrantyExpiringSoon(int days) {
    return 'Warranty ${days}d left';
  }

  @override
  String get assetWarrantyExpired => 'Warranty Expired';

  @override
  String get assetWarrantyActive => 'Warranty Active';

  @override
  String assetLinkedTasksTitle(int count) {
    return 'Linked Maintenance Tasks ($count)';
  }

  @override
  String get assetDeleteTitle => 'Delete Asset Card?';

  @override
  String assetDeleteBody(String name) {
    return 'Delete asset \"$name\"? Its maintenance schedules will remain intact.';
  }

  @override
  String get assetLinkedFieldLabel => 'Linked Asset Card (Optional)';

  @override
  String get assetLinkedNone => 'No Linked Asset';

  @override
  String get navStats => 'Stats';

  @override
  String get serviceCostLabel => 'Service Cost (Rp, Optional)';

  @override
  String get serviceCostHint => 'e.g. 150000';

  @override
  String get statsTitle => 'Maintenance Statistics';

  @override
  String get statsSubtitle =>
      'Cost summary, schedule compliance, and 30-day forecast';

  @override
  String get statsMonthlyExpense => 'This Month';

  @override
  String get statsYearlyExpense => 'This Year';

  @override
  String get statsCompletedVsPending => 'Done vs Due';

  @override
  String statsCompletedPendingSummary(int done, int pending) {
    return '$done done • $pending due';
  }

  @override
  String get statsComplianceTitle => 'Schedule Compliance Ratio';

  @override
  String get statsComplianceEmpty =>
      'No completed service logs yet to compute schedule compliance.';

  @override
  String statsComplianceBreakdown(int onTime, int delayed) {
    return '$onTime on time • $delayed snoozed/late';
  }

  @override
  String get statsRankingTitle => 'Spending by Asset / Item';

  @override
  String get statsRankingEmpty =>
      'Add service costs in your logs to see this year\'s expense ranking.';

  @override
  String get statsForecastTitle => 'Estimated Cost (Next 30 Days)';

  @override
  String statsForecastHint(int count) {
    return 'Estimated from historical average costs across $count upcoming or due tasks in the next 30 days.';
  }

  @override
  String get intervalSuggestionHeading => 'Suggested schedule (tap to apply):';

  @override
  String get saveZipFileButton => 'Save Full Archive (.zip)';

  @override
  String get shareZipFileButton => 'Share Full Archive (.zip)';

  @override
  String get pickBackupFileButton => 'Choose File (.zip / .json)';

  @override
  String get zipPhotosIncludedLabel =>
      'Includes schedules, assets, logs, & saved photos.';

  @override
  String zipDecodeErrorToast(String reason) {
    return 'Could not read ZIP archive: $reason';
  }

  @override
  String get reportCardTitle => 'Maintenance History Book';

  @override
  String get reportCardDesc =>
      'Export service logs and expenses as a formatted PDF logbook or CSV spreadsheet.';

  @override
  String get exportPdfButton => 'Export History Book (.pdf)';

  @override
  String get exportCsvButton => 'Export Log Table (.csv)';

  @override
  String get widgetDueTodayLabel => 'Due Today';

  @override
  String get widgetAllClearLabel => 'All Schedules Healthy';

  @override
  String get widgetTaskOverdue => 'Overdue!';

  @override
  String get widgetTaskDueToday => 'Due today';

  @override
  String widgetTaskDaysLeft(int days) {
    return '${days}d left';
  }

  @override
  String get scanReceiptButton => 'Scan Receipt (OCR)';

  @override
  String get scanReceiptTitle => 'Scan Service / Purchase Receipt';

  @override
  String get scanReceiptDesc =>
      'Capture or pick a receipt photo to extract total cost, date, and line summary offline on-device.';

  @override
  String get scanReceiptPasteOption => 'Paste Receipt Text Manually';

  @override
  String get scanReceiptNoTextToast =>
      'No readable text found in the receipt image.';

  @override
  String get scanReceiptPasteTitle => 'Extract Receipt Details';

  @override
  String get scanReceiptPasteHintDesc =>
      'Paste or type receipt text to auto-fill cost & summary:';

  @override
  String get scanReceiptPasteFieldHint =>
      'AUTO SERVICE SHOP\n25/11/2026\nEngine Oil + Filter\nTOTAL Rp 275.000';

  @override
  String get scanReceiptExtractButton => 'Extract Details';

  @override
  String get tourSkipButton => 'Skip';

  @override
  String get tourNextButton => 'Next';

  @override
  String get tourDoneButton => 'Done';

  @override
  String get tourAssetsTitle => 'Asset Identity Cards & Warranty';

  @override
  String get tourAssetsDesc =>
      'Save brands, locations, photos, copy specs in one tap, and enable 30-day warranty expiry alerts.';

  @override
  String get tourTemplateFabTitle => 'Quick Add & Preset Packs';

  @override
  String get tourTemplateFabDesc =>
      'Start with ready-made care packs (Car, AC, Aquarium, Power Tools) or get automatic interval suggestions as you type.';

  @override
  String get tourStatsTitle => 'Statistics & Cost Forecast';

  @override
  String get tourStatsDesc =>
      'Track monthly and yearly maintenance spending, schedule compliance rate, asset cost ranking, and 30-day forecasts.';

  @override
  String get tourBackupTitle => 'ZIP Backups, PDF/CSV & Widgets';

  @override
  String get tourBackupDesc =>
      'Export full backups with photos to ZIP, create PDF/CSV history books, and pin 2x2 or 4x2 Home Screen Widgets.';

  @override
  String get replayFeatureTourButton => 'Replay New Features Tour';
}
