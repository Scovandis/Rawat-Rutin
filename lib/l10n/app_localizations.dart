import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_id.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('id'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In id, this message translates to:
  /// **'RawatRutin'**
  String get appTitle;

  /// No description provided for @localBadge.
  ///
  /// In id, this message translates to:
  /// **'✓ Lokal'**
  String get localBadge;

  /// No description provided for @scopePersonal.
  ///
  /// In id, this message translates to:
  /// **'Pribadi'**
  String get scopePersonal;

  /// No description provided for @scopeHousehold.
  ///
  /// In id, this message translates to:
  /// **'Rumah'**
  String get scopeHousehold;

  /// No description provided for @scopeHouseholdFull.
  ///
  /// In id, this message translates to:
  /// **'Berbagi Rumah'**
  String get scopeHouseholdFull;

  /// No description provided for @catAll.
  ///
  /// In id, this message translates to:
  /// **'Semua'**
  String get catAll;

  /// No description provided for @filterCategoryLabel.
  ///
  /// In id, this message translates to:
  /// **'Kategori'**
  String get filterCategoryLabel;

  /// No description provided for @filterStatusUrgent.
  ///
  /// In id, this message translates to:
  /// **'Mendesak'**
  String get filterStatusUrgent;

  /// No description provided for @filterChipCount.
  ///
  /// In id, this message translates to:
  /// **'{label} ({count})'**
  String filterChipCount(String label, int count);

  /// No description provided for @emptyFilterTitle.
  ///
  /// In id, this message translates to:
  /// **'Tidak Ada Barang yang Cocok'**
  String get emptyFilterTitle;

  /// No description provided for @emptyFilterDesc.
  ///
  /// In id, this message translates to:
  /// **'Coba ubah atau hapus filter untuk melihat barang lainnya.'**
  String get emptyFilterDesc;

  /// No description provided for @clearFilterAction.
  ///
  /// In id, this message translates to:
  /// **'Hapus Filter'**
  String get clearFilterAction;

  /// No description provided for @searchTooltip.
  ///
  /// In id, this message translates to:
  /// **'Cari barang'**
  String get searchTooltip;

  /// No description provided for @searchHint.
  ///
  /// In id, this message translates to:
  /// **'Cari nama barang atau sparepart'**
  String get searchHint;

  /// No description provided for @searchCloseTooltip.
  ///
  /// In id, this message translates to:
  /// **'Tutup pencarian'**
  String get searchCloseTooltip;

  /// No description provided for @catVehicle.
  ///
  /// In id, this message translates to:
  /// **'Kendaraan'**
  String get catVehicle;

  /// No description provided for @catHomeElectronics.
  ///
  /// In id, this message translates to:
  /// **'Elektronik Rumah'**
  String get catHomeElectronics;

  /// No description provided for @catHobby.
  ///
  /// In id, this message translates to:
  /// **'Hobi'**
  String get catHobby;

  /// No description provided for @catPersonalHealth.
  ///
  /// In id, this message translates to:
  /// **'Kesehatan Personal'**
  String get catPersonalHealth;

  /// No description provided for @catPowerTools.
  ///
  /// In id, this message translates to:
  /// **'Perkakas Listrik'**
  String get catPowerTools;

  /// No description provided for @triggerTime.
  ///
  /// In id, this message translates to:
  /// **'Berdasarkan Waktu'**
  String get triggerTime;

  /// No description provided for @triggerUsage.
  ///
  /// In id, this message translates to:
  /// **'Berdasarkan Penggunaan / Angka'**
  String get triggerUsage;

  /// No description provided for @triggerTimeShort.
  ///
  /// In id, this message translates to:
  /// **'Waktu (Hari)'**
  String get triggerTimeShort;

  /// No description provided for @triggerUsageShort.
  ///
  /// In id, this message translates to:
  /// **'Angka (Km/L)'**
  String get triggerUsageShort;

  /// No description provided for @statusOverdue.
  ///
  /// In id, this message translates to:
  /// **'Lewat'**
  String get statusOverdue;

  /// No description provided for @statusCritical.
  ///
  /// In id, this message translates to:
  /// **'Kritis'**
  String get statusCritical;

  /// No description provided for @statusSoon.
  ///
  /// In id, this message translates to:
  /// **'Segera'**
  String get statusSoon;

  /// No description provided for @statusSafe.
  ///
  /// In id, this message translates to:
  /// **'Aman'**
  String get statusSafe;

  /// No description provided for @healthSemantics.
  ///
  /// In id, this message translates to:
  /// **'Kondisi perawatan {percent} persen'**
  String healthSemantics(int percent);

  /// No description provided for @unitDays.
  ///
  /// In id, this message translates to:
  /// **'hari'**
  String get unitDays;

  /// No description provided for @unitLiters.
  ///
  /// In id, this message translates to:
  /// **'liter'**
  String get unitLiters;

  /// No description provided for @intervalEvery.
  ///
  /// In id, this message translates to:
  /// **'Tiap {value} {unit}'**
  String intervalEvery(String value, String unit);

  /// No description provided for @remainingDaysOverdue.
  ///
  /// In id, this message translates to:
  /// **'Terlambat {count} hari'**
  String remainingDaysOverdue(String count);

  /// No description provided for @remainingDaysOverdueOne.
  ///
  /// In id, this message translates to:
  /// **'Terlambat 1 hari'**
  String get remainingDaysOverdueOne;

  /// No description provided for @remainingDaysToday.
  ///
  /// In id, this message translates to:
  /// **'Jatuh tempo hari ini'**
  String get remainingDaysToday;

  /// No description provided for @remainingDaysLeft.
  ///
  /// In id, this message translates to:
  /// **'Sisa {count} hari lagi'**
  String remainingDaysLeft(String count);

  /// No description provided for @remainingDaysLeftOne.
  ///
  /// In id, this message translates to:
  /// **'Sisa 1 hari lagi'**
  String get remainingDaysLeftOne;

  /// No description provided for @remainingUsageOverdue.
  ///
  /// In id, this message translates to:
  /// **'Lewat {count} {unit}'**
  String remainingUsageOverdue(String count, String unit);

  /// No description provided for @remainingUsageDue.
  ///
  /// In id, this message translates to:
  /// **'Tepat batas servis'**
  String get remainingUsageDue;

  /// No description provided for @remainingUsageLeft.
  ///
  /// In id, this message translates to:
  /// **'Sisa {count} {unit}'**
  String remainingUsageLeft(String count, String unit);

  /// No description provided for @targetMeterLabel.
  ///
  /// In id, this message translates to:
  /// **'Target {value} {unit}'**
  String targetMeterLabel(String value, String unit);

  /// No description provided for @navHome.
  ///
  /// In id, this message translates to:
  /// **'Beranda'**
  String get navHome;

  /// No description provided for @navShopping.
  ///
  /// In id, this message translates to:
  /// **'Belanja'**
  String get navShopping;

  /// No description provided for @navBackup.
  ///
  /// In id, this message translates to:
  /// **'Pengaturan'**
  String get navBackup;

  /// No description provided for @dashboardAttention.
  ///
  /// In id, this message translates to:
  /// **'{date} • {count} perlu perhatian'**
  String dashboardAttention(String date, int count);

  /// No description provided for @dashboardSortUrgency.
  ///
  /// In id, this message translates to:
  /// **'{date} • Urut Urgensi'**
  String dashboardSortUrgency(String date);

  /// No description provided for @addItemTooltip.
  ///
  /// In id, this message translates to:
  /// **'Tambah Barang'**
  String get addItemTooltip;

  /// No description provided for @loadErrorTitle.
  ///
  /// In id, this message translates to:
  /// **'Gagal Memuat Jadwal'**
  String get loadErrorTitle;

  /// No description provided for @reloadAction.
  ///
  /// In id, this message translates to:
  /// **'Muat Ulang'**
  String get reloadAction;

  /// No description provided for @emptyCategoryTitle.
  ///
  /// In id, this message translates to:
  /// **'Belum Ada Barang di Kategori Ini'**
  String get emptyCategoryTitle;

  /// No description provided for @emptyScopeTitle.
  ///
  /// In id, this message translates to:
  /// **'Belum Ada Jadwal {scope}'**
  String emptyScopeTitle(String scope);

  /// No description provided for @emptyDashboardDesc.
  ///
  /// In id, this message translates to:
  /// **'Tambahkan barang dari template populer (AC, Motor, Filter Air, Akuarium, Vitamin) hanya dengan 3 kolom singkat.'**
  String get emptyDashboardDesc;

  /// No description provided for @addItemButton.
  ///
  /// In id, this message translates to:
  /// **'Tambah Barang'**
  String get addItemButton;

  /// No description provided for @completeTodayButton.
  ///
  /// In id, this message translates to:
  /// **'Selesai Hari Ini'**
  String get completeTodayButton;

  /// No description provided for @resetToastMessage.
  ///
  /// In id, this message translates to:
  /// **'{itemName} direset ke 100%'**
  String resetToastMessage(String itemName);

  /// No description provided for @addNoteShort.
  ///
  /// In id, this message translates to:
  /// **'+ Catatan'**
  String get addNoteShort;

  /// No description provided for @undoAction.
  ///
  /// In id, this message translates to:
  /// **'Urungkan'**
  String get undoAction;

  /// No description provided for @updateMeterTitle.
  ///
  /// In id, this message translates to:
  /// **'Perbarui Angka {unit}'**
  String updateMeterTitle(String unit);

  /// No description provided for @updateMeterSubtitle.
  ///
  /// In id, this message translates to:
  /// **'{itemName} • Target servis: {target} {unit}'**
  String updateMeterSubtitle(String itemName, String target, String unit);

  /// No description provided for @currentReadingLabel.
  ///
  /// In id, this message translates to:
  /// **'Angka saat ini ({unit})'**
  String currentReadingLabel(String unit);

  /// No description provided for @invalidNumberError.
  ///
  /// In id, this message translates to:
  /// **'Masukkan angka yang valid.'**
  String get invalidNumberError;

  /// No description provided for @minMeterError.
  ///
  /// In id, this message translates to:
  /// **'Minimal {min} {unit} (angka servis terakhir).'**
  String minMeterError(String min, String unit);

  /// No description provided for @saveCurrentReading.
  ///
  /// In id, this message translates to:
  /// **'Simpan Angka Terkini'**
  String get saveCurrentReading;

  /// No description provided for @techNoteTitle.
  ///
  /// In id, this message translates to:
  /// **'Catatan Teknis Perawatan'**
  String get techNoteTitle;

  /// No description provided for @techNoteHint.
  ///
  /// In id, this message translates to:
  /// **'Contoh: Oli Shell 10W-40, Teknisi AC Pak Budi (WA 0812...), biaya Rp 85.000'**
  String get techNoteHint;

  /// No description provided for @saveNoteButton.
  ///
  /// In id, this message translates to:
  /// **'Simpan Catatan'**
  String get saveNoteButton;

  /// No description provided for @editItemTitle.
  ///
  /// In id, this message translates to:
  /// **'Edit Barang'**
  String get editItemTitle;

  /// No description provided for @addItemTitle.
  ///
  /// In id, this message translates to:
  /// **'Tambah Barang'**
  String get addItemTitle;

  /// No description provided for @saveChangesButton.
  ///
  /// In id, this message translates to:
  /// **'Simpan Perubahan'**
  String get saveChangesButton;

  /// No description provided for @startTrackingButton.
  ///
  /// In id, this message translates to:
  /// **'Mulai Pantau Perawatan'**
  String get startTrackingButton;

  /// No description provided for @templatesHeading.
  ///
  /// In id, this message translates to:
  /// **'Template Siap Pakai (1-Ketuk Isi Otomatis)'**
  String get templatesHeading;

  /// No description provided for @requiredInfoHeading.
  ///
  /// In id, this message translates to:
  /// **'Informasi Wajib (3 Langkah)'**
  String get requiredInfoHeading;

  /// No description provided for @fieldItemNameLabel.
  ///
  /// In id, this message translates to:
  /// **'1. Nama Barang / Perawatan'**
  String get fieldItemNameLabel;

  /// No description provided for @fieldItemNameHint.
  ///
  /// In id, this message translates to:
  /// **'Misal: Cuci AC Kamar Utama'**
  String get fieldItemNameHint;

  /// No description provided for @fieldItemNameError.
  ///
  /// In id, this message translates to:
  /// **'Nama barang wajib diisi'**
  String get fieldItemNameError;

  /// No description provided for @fieldTriggerLabel.
  ///
  /// In id, this message translates to:
  /// **'2. Pemicu & Siklus Perawatan'**
  String get fieldTriggerLabel;

  /// No description provided for @fieldIntervalLabel.
  ///
  /// In id, this message translates to:
  /// **'Setiap (Interval)'**
  String get fieldIntervalLabel;

  /// No description provided for @fieldIntervalError.
  ///
  /// In id, this message translates to:
  /// **'Harus > 0'**
  String get fieldIntervalError;

  /// No description provided for @intervalSnackError.
  ///
  /// In id, this message translates to:
  /// **'Interval siklus harus berupa angka > 0.'**
  String get intervalSnackError;

  /// No description provided for @fieldUnitLabel.
  ///
  /// In id, this message translates to:
  /// **'Satuan'**
  String get fieldUnitLabel;

  /// No description provided for @fieldUnitHint.
  ///
  /// In id, this message translates to:
  /// **'km / liter'**
  String get fieldUnitHint;

  /// No description provided for @fieldLastServicedLabel.
  ///
  /// In id, this message translates to:
  /// **'3. Terakhir Dirawat Kapan?'**
  String get fieldLastServicedLabel;

  /// No description provided for @datePrefixLabel.
  ///
  /// In id, this message translates to:
  /// **'Tanggal: {date}'**
  String datePrefixLabel(String date);

  /// No description provided for @fieldLastMeterLabel.
  ///
  /// In id, this message translates to:
  /// **'Angka Servis Lalu'**
  String get fieldLastMeterLabel;

  /// No description provided for @fieldCurrentMeterLabel.
  ///
  /// In id, this message translates to:
  /// **'Angka Sekarang'**
  String get fieldCurrentMeterLabel;

  /// No description provided for @fieldCurrentMeterMinError.
  ///
  /// In id, this message translates to:
  /// **'Min {min}'**
  String fieldCurrentMeterMinError(int min);

  /// No description provided for @optionalSectionHeading.
  ///
  /// In id, this message translates to:
  /// **'Kategori, Rumah & Spesifikasi (Opsional)'**
  String get optionalSectionHeading;

  /// No description provided for @fieldCategoryLabel.
  ///
  /// In id, this message translates to:
  /// **'Kategori / Ruangan'**
  String get fieldCategoryLabel;

  /// No description provided for @fieldAssigneeLabel.
  ///
  /// In id, this message translates to:
  /// **'PIC Anggota Keluarga'**
  String get fieldAssigneeLabel;

  /// No description provided for @fieldAssigneeHint.
  ///
  /// In id, this message translates to:
  /// **'Misal: Andri / Istri'**
  String get fieldAssigneeHint;

  /// No description provided for @fieldSparePartLabel.
  ///
  /// In id, this message translates to:
  /// **'Sparepart / Bahan yang Perlu Dibeli'**
  String get fieldSparePartLabel;

  /// No description provided for @fieldSparePartHint.
  ///
  /// In id, this message translates to:
  /// **'Otomatis masuk tab Belanja saat mendekati servis'**
  String get fieldSparePartHint;

  /// No description provided for @fieldTechSpecLabel.
  ///
  /// In id, this message translates to:
  /// **'Catatan Spesifikasi / Kontak Teknisi'**
  String get fieldTechSpecLabel;

  /// No description provided for @fieldTechSpecHint.
  ///
  /// In id, this message translates to:
  /// **'Contoh: Ukuran filter 10 inch, Tipe oli 10W-40, WA Teknisi'**
  String get fieldTechSpecHint;

  /// No description provided for @detailFallbackTitle.
  ///
  /// In id, this message translates to:
  /// **'Detail Barang'**
  String get detailFallbackTitle;

  /// No description provided for @itemNotFoundTitle.
  ///
  /// In id, this message translates to:
  /// **'Barang Tidak Ditemukan'**
  String get itemNotFoundTitle;

  /// No description provided for @editItemTooltip.
  ///
  /// In id, this message translates to:
  /// **'Edit Barang'**
  String get editItemTooltip;

  /// No description provided for @deleteItemTooltip.
  ///
  /// In id, this message translates to:
  /// **'Hapus Barang'**
  String get deleteItemTooltip;

  /// No description provided for @recordServiceCta.
  ///
  /// In id, this message translates to:
  /// **'Catat Perawatan & Reset 100%'**
  String get recordServiceCta;

  /// No description provided for @deleteDialogTitle.
  ///
  /// In id, this message translates to:
  /// **'Hapus Barang?'**
  String get deleteDialogTitle;

  /// No description provided for @deleteDialogBody.
  ///
  /// In id, this message translates to:
  /// **'Seluruh jadwal dan riwayat \"{name}\" akan dihapus permanen.'**
  String deleteDialogBody(String name);

  /// No description provided for @cancelButton.
  ///
  /// In id, this message translates to:
  /// **'Batal'**
  String get cancelButton;

  /// No description provided for @deleteButton.
  ///
  /// In id, this message translates to:
  /// **'Hapus'**
  String get deleteButton;

  /// No description provided for @snoozedMessage.
  ///
  /// In id, this message translates to:
  /// **'Pengingat ditunda {days} hari ke depan.'**
  String snoozedMessage(int days);

  /// No description provided for @cycleStatusLabel.
  ///
  /// In id, this message translates to:
  /// **'Status Siklus'**
  String get cycleStatusLabel;

  /// No description provided for @lastServicedLabel.
  ///
  /// In id, this message translates to:
  /// **'Terakhir Dirawat'**
  String get lastServicedLabel;

  /// No description provided for @nextTargetLabel.
  ///
  /// In id, this message translates to:
  /// **'Target Berikutnya'**
  String get nextTargetLabel;

  /// No description provided for @snooze1Day.
  ///
  /// In id, this message translates to:
  /// **'Tunda 1 Hari'**
  String get snooze1Day;

  /// No description provided for @snooze3Days.
  ///
  /// In id, this message translates to:
  /// **'Tunda 3 Hari'**
  String get snooze3Days;

  /// No description provided for @updateReadingButton.
  ///
  /// In id, this message translates to:
  /// **'Perbarui Angka ({reading} {unit})'**
  String updateReadingButton(String reading, String unit);

  /// No description provided for @techSpecsCardTitle.
  ///
  /// In id, this message translates to:
  /// **'Spesifikasi Teknis & Kebutuhan'**
  String get techSpecsCardTitle;

  /// No description provided for @techSpecsEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada catatan spesifikasi (klik ikon pensil di kanan atas untuk mengisi tipe oli / ukuran filter / nomor WA teknisi).'**
  String get techSpecsEmpty;

  /// No description provided for @routineSparePartLabel.
  ///
  /// In id, this message translates to:
  /// **'Sparepart rutin: {part}'**
  String routineSparePartLabel(String part);

  /// No description provided for @historyHeading.
  ///
  /// In id, this message translates to:
  /// **'Riwayat Perawatan ({count})'**
  String historyHeading(int count);

  /// No description provided for @historyEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada catatan riwayat servis untuk barang ini.'**
  String get historyEmpty;

  /// No description provided for @historyAtMeter.
  ///
  /// In id, this message translates to:
  /// **'{date} • Pada {meter} {unit}'**
  String historyAtMeter(String date, String meter, String unit);

  /// No description provided for @historyTapToAddNote.
  ///
  /// In id, this message translates to:
  /// **'Ketuk pensil untuk tambah catatan servis'**
  String get historyTapToAddNote;

  /// No description provided for @editNoteTooltip.
  ///
  /// In id, this message translates to:
  /// **'Ubah Catatan'**
  String get editNoteTooltip;

  /// No description provided for @saveNoteFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal menyimpan catatan servis.'**
  String get saveNoteFailed;

  /// No description provided for @shoppingTitle.
  ///
  /// In id, this message translates to:
  /// **'Daftar Belanja Sparepart'**
  String get shoppingTitle;

  /// No description provided for @shoppingLoadError.
  ///
  /// In id, this message translates to:
  /// **'Gagal Memuat Daftar Belanja'**
  String get shoppingLoadError;

  /// No description provided for @shoppingEmptyTitle.
  ///
  /// In id, this message translates to:
  /// **'Belum Ada Sparepart yang Perlu Dibeli'**
  String get shoppingEmptyTitle;

  /// No description provided for @shoppingEmptyDesc.
  ///
  /// In id, this message translates to:
  /// **'Saat jadwal perawatan mendekati H-7 atau kondisi di bawah 25%, kebutuhan sparepart otomatis muncul di sini.'**
  String get shoppingEmptyDesc;

  /// No description provided for @shoppingBanner.
  ///
  /// In id, this message translates to:
  /// **'Otomatis dikumpulkan dari barang yang mendekati jadwal servis (H-7 / kondisi <= 25%).'**
  String get shoppingBanner;

  /// No description provided for @shoppingForItem.
  ///
  /// In id, this message translates to:
  /// **'Untuk: {itemName} • {urgency}'**
  String shoppingForItem(String itemName, String urgency);

  /// No description provided for @shoppingSpecs.
  ///
  /// In id, this message translates to:
  /// **'Spesifikasi: {spec}'**
  String shoppingSpecs(String spec);

  /// No description provided for @viewItemButton.
  ///
  /// In id, this message translates to:
  /// **'Lihat Barang'**
  String get viewItemButton;

  /// No description provided for @backupTitle.
  ///
  /// In id, this message translates to:
  /// **'Pengaturan & Backup'**
  String get backupTitle;

  /// No description provided for @languageCardTitle.
  ///
  /// In id, this message translates to:
  /// **'Bahasa Aplikasi'**
  String get languageCardTitle;

  /// No description provided for @languageCardDesc.
  ///
  /// In id, this message translates to:
  /// **'Pilih bahasa antarmuka RawatRutin secara langsung.'**
  String get languageCardDesc;

  /// No description provided for @languageSystem.
  ///
  /// In id, this message translates to:
  /// **'Ikuti Sistem'**
  String get languageSystem;

  /// No description provided for @languageIndonesian.
  ///
  /// In id, this message translates to:
  /// **'Indonesia'**
  String get languageIndonesian;

  /// No description provided for @languageEnglish.
  ///
  /// In id, this message translates to:
  /// **'Inggris'**
  String get languageEnglish;

  /// No description provided for @themeCardTitle.
  ///
  /// In id, this message translates to:
  /// **'Tema Tampilan'**
  String get themeCardTitle;

  /// No description provided for @themeCardDesc.
  ///
  /// In id, this message translates to:
  /// **'Pilih tampilan mengikuti tema sistem, terang, atau gelap.'**
  String get themeCardDesc;

  /// No description provided for @themeSystem.
  ///
  /// In id, this message translates to:
  /// **'Ikuti Sistem'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In id, this message translates to:
  /// **'Terang'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In id, this message translates to:
  /// **'Gelap'**
  String get themeDark;

  /// No description provided for @offlineCardTitle.
  ///
  /// In id, this message translates to:
  /// **'100% Offline-First & Privasi Terjaga'**
  String get offlineCardTitle;

  /// No description provided for @offlineCardDesc.
  ///
  /// In id, this message translates to:
  /// **'Seluruh jadwal perawatan dan catatan teknis tersimpan lokal di perangkat Anda sehingga tetap instan dibuka di garasi atau ruang mesin tanpa sinyal internet.'**
  String get offlineCardDesc;

  /// No description provided for @exportJsonButton.
  ///
  /// In id, this message translates to:
  /// **'Ekspor & Salin Cadangan JSON'**
  String get exportJsonButton;

  /// No description provided for @importJsonButton.
  ///
  /// In id, this message translates to:
  /// **'Impor / Pulihkan dari JSON'**
  String get importJsonButton;

  /// No description provided for @exportSuccessToast.
  ///
  /// In id, this message translates to:
  /// **'Cadangan JSON berhasil dibuat & disalin ke Clipboard!'**
  String get exportSuccessToast;

  /// No description provided for @restoreSuccessToast.
  ///
  /// In id, this message translates to:
  /// **'Berhasil memulihkan {items} barang & {logs} riwayat!'**
  String restoreSuccessToast(int items, int logs);

  /// No description provided for @summaryCounts.
  ///
  /// In id, this message translates to:
  /// **'{items} Barang • {logs} Riwayat Servis'**
  String summaryCounts(int items, int logs);

  /// No description provided for @lastProcessedLabel.
  ///
  /// In id, this message translates to:
  /// **'Terakhir diproses: {date}'**
  String lastProcessedLabel(String date);

  /// No description provided for @restoreSheetTitle.
  ///
  /// In id, this message translates to:
  /// **'Pulihkan Cadangan JSON'**
  String get restoreSheetTitle;

  /// No description provided for @restoreSheetDesc.
  ///
  /// In id, this message translates to:
  /// **'Tempel (Paste) teks cadangan JSON RawatRutin di bawah ini untuk memulihkan seluruh jadwal & riwayat.'**
  String get restoreSheetDesc;

  /// No description provided for @restoreNowButton.
  ///
  /// In id, this message translates to:
  /// **'Pulihkan Sekarang'**
  String get restoreNowButton;

  /// No description provided for @tplAcName.
  ///
  /// In id, this message translates to:
  /// **'Cuci AC Ruang Tamu'**
  String get tplAcName;

  /// No description provided for @tplAcSpec.
  ///
  /// In id, this message translates to:
  /// **'Cuci evaporator indoor/outdoor & cek tekanan freon'**
  String get tplAcSpec;

  /// No description provided for @tplMotorOilName.
  ///
  /// In id, this message translates to:
  /// **'Ganti Oli Motor'**
  String get tplMotorOilName;

  /// No description provided for @tplMotorOilSpec.
  ///
  /// In id, this message translates to:
  /// **'Tipe oli: SAE 10W-40 Sintetik • Kapasitas 0.8L'**
  String get tplMotorOilSpec;

  /// No description provided for @tplMotorOilPart.
  ///
  /// In id, this message translates to:
  /// **'Oli Mesin Motor 10W-40'**
  String get tplMotorOilPart;

  /// No description provided for @tplWaterFilterName.
  ///
  /// In id, this message translates to:
  /// **'Ganti Filter Air RO'**
  String get tplWaterFilterName;

  /// No description provided for @tplWaterFilterSpec.
  ///
  /// In id, this message translates to:
  /// **'Ukuran filter: 10 inch • Sedimen PP 5 mikron'**
  String get tplWaterFilterSpec;

  /// No description provided for @tplWaterFilterPart.
  ///
  /// In id, this message translates to:
  /// **'Cartridge Filter Air 10 inch'**
  String get tplWaterFilterPart;

  /// No description provided for @tplFridgeName.
  ///
  /// In id, this message translates to:
  /// **'Bersihkan Kondensor Kulkas'**
  String get tplFridgeName;

  /// No description provided for @tplFridgeSpec.
  ///
  /// In id, this message translates to:
  /// **'Bersihkan debu kisi belakang & cek karet seal pintu'**
  String get tplFridgeSpec;

  /// No description provided for @tplAquariumName.
  ///
  /// In id, this message translates to:
  /// **'Kuras Akuarium'**
  String get tplAquariumName;

  /// No description provided for @tplAquariumSpec.
  ///
  /// In id, this message translates to:
  /// **'Ganti 30% air + antiklorin & bilas media filter'**
  String get tplAquariumSpec;

  /// No description provided for @tplAquariumPart.
  ///
  /// In id, this message translates to:
  /// **'Cairan Antiklorin Akuarium'**
  String get tplAquariumPart;

  /// No description provided for @tplPlantName.
  ///
  /// In id, this message translates to:
  /// **'Pupuk Tanaman Hias'**
  String get tplPlantName;

  /// No description provided for @tplPlantSpec.
  ///
  /// In id, this message translates to:
  /// **'Pupuk organik/NPK cair dosis ringan pagi hari'**
  String get tplPlantSpec;

  /// No description provided for @tplPlantPart.
  ///
  /// In id, this message translates to:
  /// **'Pupuk Cair Tanaman'**
  String get tplPlantPart;

  /// No description provided for @tplToothbrushName.
  ///
  /// In id, this message translates to:
  /// **'Ganti Sikat Gigi'**
  String get tplToothbrushName;

  /// No description provided for @tplToothbrushSpec.
  ///
  /// In id, this message translates to:
  /// **'Kepala sikat bulu halus (soft)'**
  String get tplToothbrushSpec;

  /// No description provided for @tplToothbrushPart.
  ///
  /// In id, this message translates to:
  /// **'Sikat Gigi Soft Baru'**
  String get tplToothbrushPart;

  /// No description provided for @tplVitaminName.
  ///
  /// In id, this message translates to:
  /// **'Minum Vitamin Harian'**
  String get tplVitaminName;

  /// No description provided for @tplVitaminSpec.
  ///
  /// In id, this message translates to:
  /// **'1 kapsul setelah sarapan pagi'**
  String get tplVitaminSpec;

  /// No description provided for @tplVitaminPart.
  ///
  /// In id, this message translates to:
  /// **'Suplemen Vitamin Harian'**
  String get tplVitaminPart;

  /// No description provided for @notifChannelName.
  ///
  /// In id, this message translates to:
  /// **'Pengingat Perawatan Barang'**
  String get notifChannelName;

  /// No description provided for @notifChannelDesc.
  ///
  /// In id, this message translates to:
  /// **'Pengingat bertahap H-3 persiapan dan Hari-H jadwal perawatan barang.'**
  String get notifChannelDesc;

  /// No description provided for @notifPrepTitle.
  ///
  /// In id, this message translates to:
  /// **'Persiapan H-3: {itemName}'**
  String notifPrepTitle(String itemName);

  /// No description provided for @notifPrepBodyWithPart.
  ///
  /// In id, this message translates to:
  /// **'3 hari lagi jadwal perawatan. Siapkan {part}!'**
  String notifPrepBodyWithPart(String part);

  /// No description provided for @notifPrepBodyNoPart.
  ///
  /// In id, this message translates to:
  /// **'3 hari lagi waktunya perawatan. Siapkan jadwal/teknisi dari sekarang.'**
  String get notifPrepBodyNoPart;

  /// No description provided for @notifDueTitle.
  ///
  /// In id, this message translates to:
  /// **'Waktunya Rawat: {itemName}'**
  String notifDueTitle(String itemName);

  /// No description provided for @notifDueBody.
  ///
  /// In id, this message translates to:
  /// **'Hari ini jadwal perawatan {itemName}. Ketuk \"Selesai Hari Ini\" setelah dikerjakan.'**
  String notifDueBody(String itemName);

  /// No description provided for @notifWarrantyTitle.
  ///
  /// In id, this message translates to:
  /// **'Garansi H-30: {assetName}'**
  String notifWarrantyTitle(String assetName);

  /// No description provided for @notifWarrantyBody.
  ///
  /// In id, this message translates to:
  /// **'Garansi {assetName} berakhir 30 hari lagi. Cek struk atau klaim sebelum kedaluwarsa.'**
  String notifWarrantyBody(String assetName);

  /// No description provided for @errDatabaseLoadItems.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat daftar perawatan barang.'**
  String get errDatabaseLoadItems;

  /// No description provided for @errItemNotFound.
  ///
  /// In id, this message translates to:
  /// **'Data barang tidak ditemukan.'**
  String get errItemNotFound;

  /// No description provided for @errDatabaseLoadDetail.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat detail barang.'**
  String get errDatabaseLoadDetail;

  /// No description provided for @errDatabaseLoadLogs.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat riwayat servis.'**
  String get errDatabaseLoadLogs;

  /// No description provided for @errDatabaseSaveItem.
  ///
  /// In id, this message translates to:
  /// **'Gagal menyimpan data barang.'**
  String get errDatabaseSaveItem;

  /// No description provided for @errDatabaseDeleteItem.
  ///
  /// In id, this message translates to:
  /// **'Gagal menghapus barang.'**
  String get errDatabaseDeleteItem;

  /// No description provided for @errDatabaseComplete.
  ///
  /// In id, this message translates to:
  /// **'Gagal mencatat penyelesaian perawatan.'**
  String get errDatabaseComplete;

  /// No description provided for @errDatabaseUndo.
  ///
  /// In id, this message translates to:
  /// **'Gagal membatalkan pencatatan servis.'**
  String get errDatabaseUndo;

  /// No description provided for @errDatabaseUpdateNote.
  ///
  /// In id, this message translates to:
  /// **'Gagal memperbarui catatan servis.'**
  String get errDatabaseUpdateNote;

  /// No description provided for @errDatabaseUpdateMeter.
  ///
  /// In id, this message translates to:
  /// **'Gagal memperbarui angka meter.'**
  String get errDatabaseUpdateMeter;

  /// No description provided for @errDatabaseSnooze.
  ///
  /// In id, this message translates to:
  /// **'Gagal menunda pengingat perawatan.'**
  String get errDatabaseSnooze;

  /// No description provided for @errLogNotFound.
  ///
  /// In id, this message translates to:
  /// **'Riwayat tidak ditemukan.'**
  String get errLogNotFound;

  /// No description provided for @errShoppingLoad.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat status daftar belanja.'**
  String get errShoppingLoad;

  /// No description provided for @errShoppingToggle.
  ///
  /// In id, this message translates to:
  /// **'Gagal memperbarui status belanja.'**
  String get errShoppingToggle;

  /// No description provided for @errValidMeterBelowLast.
  ///
  /// In id, this message translates to:
  /// **'Angka meter tidak boleh lebih kecil dari servis terakhir ({min} {unit}).'**
  String errValidMeterBelowLast(String min, String unit);

  /// No description provided for @errValidNameRequired.
  ///
  /// In id, this message translates to:
  /// **'Nama barang wajib diisi.'**
  String get errValidNameRequired;

  /// No description provided for @errValidIntervalPositive.
  ///
  /// In id, this message translates to:
  /// **'Siklus perawatan harus lebih dari 0.'**
  String get errValidIntervalPositive;

  /// No description provided for @errValidCurrentMeterBelowLast.
  ///
  /// In id, this message translates to:
  /// **'Angka meter saat ini tidak boleh kurang dari angka saat terakhir dirawat.'**
  String get errValidCurrentMeterBelowLast;

  /// No description provided for @errValidSnoozeRange.
  ///
  /// In id, this message translates to:
  /// **'Durasi tunda harus antara 1 sampai 7 hari.'**
  String get errValidSnoozeRange;

  /// No description provided for @errBackupExport.
  ///
  /// In id, this message translates to:
  /// **'Gagal mengekspor cadangan data JSON.'**
  String get errBackupExport;

  /// No description provided for @errBackupEmpty.
  ///
  /// In id, this message translates to:
  /// **'Data JSON kosong. Tempel isi cadangan terlebih dahulu.'**
  String get errBackupEmpty;

  /// No description provided for @errBackupTooLarge.
  ///
  /// In id, this message translates to:
  /// **'Ukuran berkas cadangan melebihi batas aman 5 MB.'**
  String get errBackupTooLarge;

  /// No description provided for @errBackupInvalidObject.
  ///
  /// In id, this message translates to:
  /// **'Format JSON tidak dikenali sebagai cadangan RawatRutin.'**
  String get errBackupInvalidObject;

  /// No description provided for @errBackupWrongApp.
  ///
  /// In id, this message translates to:
  /// **'Cadangan bukan berasal dari aplikasi RawatRutin.'**
  String get errBackupWrongApp;

  /// No description provided for @errBackupUnsupportedSchema.
  ///
  /// In id, this message translates to:
  /// **'Struktur cadangan tidak lengkap atau versi skema tidak didukung.'**
  String get errBackupUnsupportedSchema;

  /// No description provided for @errBackupInvalidEntry.
  ///
  /// In id, this message translates to:
  /// **'Terdapat entri barang tidak valid di dalam JSON.'**
  String get errBackupInvalidEntry;

  /// No description provided for @errBackupCorruptColumns.
  ///
  /// In id, this message translates to:
  /// **'Kolom wajib barang (id/nama/siklus/tanggal) ada yang rusak atau hilang.'**
  String get errBackupCorruptColumns;

  /// No description provided for @errBackupMalformedJson.
  ///
  /// In id, this message translates to:
  /// **'Teks JSON tidak valid. Periksa kembali tanda kurung atau kutip.'**
  String get errBackupMalformedJson;

  /// No description provided for @errBackupRestoreFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memulihkan data. Pastikan teks JSON utuh dan benar.'**
  String get errBackupRestoreFailed;

  /// No description provided for @errUnexpected.
  ///
  /// In id, this message translates to:
  /// **'Terjadi kesalahan tak terduga. Silakan coba lagi.'**
  String get errUnexpected;

  /// No description provided for @notifCardTitle.
  ///
  /// In id, this message translates to:
  /// **'Pengingat & Notifikasi'**
  String get notifCardTitle;

  /// No description provided for @notifCardDesc.
  ///
  /// In id, this message translates to:
  /// **'Pengingat lokal dijadwalkan pukul 08:30 pada H-3 persiapan dan Hari-H.'**
  String get notifCardDesc;

  /// No description provided for @notifPendingCount.
  ///
  /// In id, this message translates to:
  /// **'{count} pengingat terjadwal aktif'**
  String notifPendingCount(int count);

  /// No description provided for @notifTestButton.
  ///
  /// In id, this message translates to:
  /// **'Kirim Notifikasi Uji'**
  String get notifTestButton;

  /// No description provided for @notifTestTitle.
  ///
  /// In id, this message translates to:
  /// **'Uji Pengingat RawatRutin'**
  String get notifTestTitle;

  /// No description provided for @notifTestBody.
  ///
  /// In id, this message translates to:
  /// **'Notifikasi lokal dan saluran pengingat berjalan lancar di perangkat ini.'**
  String get notifTestBody;

  /// No description provided for @notifTestSuccess.
  ///
  /// In id, this message translates to:
  /// **'Notifikasi uji dikirim! Periksa bilah status perangkat.'**
  String get notifTestSuccess;

  /// No description provided for @notifTestDenied.
  ///
  /// In id, this message translates to:
  /// **'Izin notifikasi belum aktif. Aktifkan di Pengaturan sistem.'**
  String get notifTestDenied;

  /// No description provided for @notifSimulateButton.
  ///
  /// In id, this message translates to:
  /// **'Simulasi Alarm Item Nyata (5 Detik)'**
  String get notifSimulateButton;

  /// No description provided for @notifSimulateScheduled.
  ///
  /// In id, this message translates to:
  /// **'Alarm dijadwalkan untuk \"{itemName}\" (muncul ±5 detik lagi).'**
  String notifSimulateScheduled(String itemName);

  /// No description provided for @notifSimulateEmpty.
  ///
  /// In id, this message translates to:
  /// **'Tambahkan minimal 1 barang berbasis waktu untuk simulasi.'**
  String get notifSimulateEmpty;

  /// No description provided for @notifBatteryHint.
  ///
  /// In id, this message translates to:
  /// **'Tips HP Samsung/Xiaomi: Atur baterai RawatRutin ke \"Tidak Dibatasi\" dan kecualikan dari mode Tidur Nyenyak agar alarm 08:30 tetap tepat waktu.'**
  String get notifBatteryHint;

  /// No description provided for @supportCardTitle.
  ///
  /// In id, this message translates to:
  /// **'Masukan & Privasi'**
  String get supportCardTitle;

  /// No description provided for @supportCardDesc.
  ///
  /// In id, this message translates to:
  /// **'Kelola laporan crash otomatis, kirim saran perbaikan ke pengembang, atau baca kebijakan privasi.'**
  String get supportCardDesc;

  /// No description provided for @crashReportingToggleTitle.
  ///
  /// In id, this message translates to:
  /// **'Laporan Crash Otomatis'**
  String get crashReportingToggleTitle;

  /// No description provided for @crashReportingToggleDesc.
  ///
  /// In id, this message translates to:
  /// **'Kirim diagnostik error teknis via Firebase Crashlytics agar bug cepat diperbaiki (tanpa catatan, jadwal, atau foto pribadi).'**
  String get crashReportingToggleDesc;

  /// No description provided for @crashTestButton.
  ///
  /// In id, this message translates to:
  /// **'Simulasi Crash Uji (Dev)'**
  String get crashTestButton;

  /// No description provided for @feedbackButton.
  ///
  /// In id, this message translates to:
  /// **'Masukan & Saran'**
  String get feedbackButton;

  /// No description provided for @feedbackEmailSubject.
  ///
  /// In id, this message translates to:
  /// **'Masukan RawatRutin'**
  String get feedbackEmailSubject;

  /// No description provided for @feedbackEmailPrompt.
  ///
  /// In id, this message translates to:
  /// **'Tulis masukan, saran, atau kendala yang Anda alami di sini:'**
  String get feedbackEmailPrompt;

  /// No description provided for @feedbackDeviceInfoHeader.
  ///
  /// In id, this message translates to:
  /// **'Info perangkat (opsional, boleh dihapus):'**
  String get feedbackDeviceInfoHeader;

  /// No description provided for @feedbackNoEmailApp.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada aplikasi email di perangkat ini. Hubungi hwaheedxy354@gmail.com.'**
  String get feedbackNoEmailApp;

  /// No description provided for @privacyPolicyButton.
  ///
  /// In id, this message translates to:
  /// **'Kebijakan Privasi'**
  String get privacyPolicyButton;

  /// No description provided for @privacyDialogTitle.
  ///
  /// In id, this message translates to:
  /// **'Kebijakan Privasi'**
  String get privacyDialogTitle;

  /// No description provided for @privacySummaryOffline.
  ///
  /// In id, this message translates to:
  /// **'Seluruh jadwal, kartu aset, foto aset/struk (rawat_photos), riwayat servis, dan snapshot widget disimpan 100% lokal di perangkat. Pemindaian struk diproses on-device oleh Google ML Kit tanpa mengirim data atau foto ke server RawatRutin.'**
  String get privacySummaryOffline;

  /// No description provided for @privacySummaryFeedback.
  ///
  /// In id, this message translates to:
  /// **'Di Android, Firebase Crashlytics aktif secara default untuk mengirim diagnostik error teknis tanpa data pribadi (bisa dimatikan di Pengaturan). Izin notifikasi & mulai ulang dipakai untuk pengingat lokal H-3, Hari-H pukul 08:30, dan H-30 garansi; Masukan & Saran mengisi draf email yang baru terkirim bila Anda menekan kirim.'**
  String get privacySummaryFeedback;

  /// No description provided for @privacyReadOnlineButton.
  ///
  /// In id, this message translates to:
  /// **'Baca Versi Lengkap (Web)'**
  String get privacyReadOnlineButton;

  /// No description provided for @privacyOpenBrowserError.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada browser untuk membuka tautan kebijakan privasi.'**
  String get privacyOpenBrowserError;

  /// No description provided for @closeAction.
  ///
  /// In id, this message translates to:
  /// **'Tutup'**
  String get closeAction;

  /// No description provided for @addFromTemplateButton.
  ///
  /// In id, this message translates to:
  /// **'Tambah dari Template Paket'**
  String get addFromTemplateButton;

  /// No description provided for @templatePacksTitle.
  ///
  /// In id, this message translates to:
  /// **'Pilih Paket Perawatan'**
  String get templatePacksTitle;

  /// No description provided for @templatePacksSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Pilih kategori dan paket untuk langsung mengaktifkan beberapa jadwal sekaligus.'**
  String get templatePacksSubtitle;

  /// No description provided for @templateAllCategories.
  ///
  /// In id, this message translates to:
  /// **'Semua Kategori'**
  String get templateAllCategories;

  /// No description provided for @templateTaskCountChip.
  ///
  /// In id, this message translates to:
  /// **'{count} tugas'**
  String templateTaskCountChip(int count);

  /// No description provided for @templateCreateAssetToggle.
  ///
  /// In id, this message translates to:
  /// **'Buat juga Kartu Identitas Aset'**
  String get templateCreateAssetToggle;

  /// No description provided for @templateAssetNameLabel.
  ///
  /// In id, this message translates to:
  /// **'Nama Aset / Paket'**
  String get templateAssetNameLabel;

  /// No description provided for @templateStartDatePrefix.
  ///
  /// In id, this message translates to:
  /// **'Mulai:'**
  String get templateStartDatePrefix;

  /// No description provided for @templateSaveSelectedButton.
  ///
  /// In id, this message translates to:
  /// **'Simpan {count} Tugas & Aktifkan Alarm'**
  String templateSaveSelectedButton(int count);

  /// No description provided for @templateSavedToast.
  ///
  /// In id, this message translates to:
  /// **'{count} jadwal perawatan berhasil ditambahkan.'**
  String templateSavedToast(int count);

  /// No description provided for @templatePickAtLeastOne.
  ///
  /// In id, this message translates to:
  /// **'Centang minimal 1 tugas untuk disimpan.'**
  String get templatePickAtLeastOne;

  /// No description provided for @saveJsonFileButton.
  ///
  /// In id, this message translates to:
  /// **'Simpan ke File JSON (.json)'**
  String get saveJsonFileButton;

  /// No description provided for @shareJsonFileButton.
  ///
  /// In id, this message translates to:
  /// **'Bagikan File Cadangan'**
  String get shareJsonFileButton;

  /// No description provided for @backupFileSavedToast.
  ///
  /// In id, this message translates to:
  /// **'File cadangan berhasil disimpan.'**
  String get backupFileSavedToast;

  /// No description provided for @backupFileSaveCancelled.
  ///
  /// In id, this message translates to:
  /// **'Penyimpanan file dibatalkan atau gagal.'**
  String get backupFileSaveCancelled;

  /// No description provided for @pickJsonFileButton.
  ///
  /// In id, this message translates to:
  /// **'Pilih File .json'**
  String get pickJsonFileButton;

  /// No description provided for @restoreModeLabel.
  ///
  /// In id, this message translates to:
  /// **'Mode Pemulihan:'**
  String get restoreModeLabel;

  /// No description provided for @restoreModeOverwrite.
  ///
  /// In id, this message translates to:
  /// **'Timpa Semua'**
  String get restoreModeOverwrite;

  /// No description provided for @restoreModeMerge.
  ///
  /// In id, this message translates to:
  /// **'Gabung (Merge)'**
  String get restoreModeMerge;

  /// No description provided for @restoreModeMergeHint.
  ///
  /// In id, this message translates to:
  /// **'Data yang sudah ada dipertahankan; barang & riwayat baru dari cadangan ditambahkan.'**
  String get restoreModeMergeHint;

  /// No description provided for @assetsScreenTitle.
  ///
  /// In id, this message translates to:
  /// **'Kartu Identitas Aset'**
  String get assetsScreenTitle;

  /// No description provided for @addAssetButton.
  ///
  /// In id, this message translates to:
  /// **'Tambah Aset'**
  String get addAssetButton;

  /// No description provided for @editAssetTitle.
  ///
  /// In id, this message translates to:
  /// **'Edit Aset'**
  String get editAssetTitle;

  /// No description provided for @emptyAssetsTitle.
  ///
  /// In id, this message translates to:
  /// **'Belum Ada Kartu Aset'**
  String get emptyAssetsTitle;

  /// No description provided for @emptyAssetsDesc.
  ///
  /// In id, this message translates to:
  /// **'Simpan merek, lokasi, foto, spesifikasi sparepart custom, serta info garansi H-30 agar tidak lupa di toko atau bengkel.'**
  String get emptyAssetsDesc;

  /// No description provided for @copySpecsButton.
  ///
  /// In id, this message translates to:
  /// **'Salin Spesifikasi'**
  String get copySpecsButton;

  /// No description provided for @specsCopiedToast.
  ///
  /// In id, this message translates to:
  /// **'Spesifikasi disalin & siap ditempel ke WhatsApp/catatan.'**
  String get specsCopiedToast;

  /// No description provided for @assetBrandLabel.
  ///
  /// In id, this message translates to:
  /// **'Merek / Tipe'**
  String get assetBrandLabel;

  /// No description provided for @assetLocationLabel.
  ///
  /// In id, this message translates to:
  /// **'Lokasi Penyimpanan'**
  String get assetLocationLabel;

  /// No description provided for @assetSpecsCardTitle.
  ///
  /// In id, this message translates to:
  /// **'Spesifikasi Cepat (Custom)'**
  String get assetSpecsCardTitle;

  /// No description provided for @assetAddSpecButton.
  ///
  /// In id, this message translates to:
  /// **'Tambah Spesifikasi'**
  String get assetAddSpecButton;

  /// No description provided for @assetSpecKeyLabel.
  ///
  /// In id, this message translates to:
  /// **'Label (mis. Ukuran Ban)'**
  String get assetSpecKeyLabel;

  /// No description provided for @assetSpecValueLabel.
  ///
  /// In id, this message translates to:
  /// **'Nilai (mis. 195/65 R15)'**
  String get assetSpecValueLabel;

  /// No description provided for @assetWarrantyCardTitle.
  ///
  /// In id, this message translates to:
  /// **'Info Pembelian & Garansi'**
  String get assetWarrantyCardTitle;

  /// No description provided for @assetPurchaseDateLabel.
  ///
  /// In id, this message translates to:
  /// **'Tanggal Beli'**
  String get assetPurchaseDateLabel;

  /// No description provided for @assetPurchasePriceLabel.
  ///
  /// In id, this message translates to:
  /// **'Harga Beli (Rp)'**
  String get assetPurchasePriceLabel;

  /// No description provided for @assetVendorLabel.
  ///
  /// In id, this message translates to:
  /// **'Toko / Penjual'**
  String get assetVendorLabel;

  /// No description provided for @assetSerialLabel.
  ///
  /// In id, this message translates to:
  /// **'Nomor Seri'**
  String get assetSerialLabel;

  /// No description provided for @assetWarrantyDateLabel.
  ///
  /// In id, this message translates to:
  /// **'Tanggal Habis Garansi'**
  String get assetWarrantyDateLabel;

  /// No description provided for @assetPhotoLabel.
  ///
  /// In id, this message translates to:
  /// **'Foto Aset'**
  String get assetPhotoLabel;

  /// No description provided for @assetReceiptPhotoLabel.
  ///
  /// In id, this message translates to:
  /// **'Foto Struk Pembelian'**
  String get assetReceiptPhotoLabel;

  /// No description provided for @assetPickGallery.
  ///
  /// In id, this message translates to:
  /// **'Pilih Foto / Galeri'**
  String get assetPickGallery;

  /// No description provided for @assetTakePhoto.
  ///
  /// In id, this message translates to:
  /// **'Ambil Kamera'**
  String get assetTakePhoto;

  /// No description provided for @assetClearDate.
  ///
  /// In id, this message translates to:
  /// **'Hapus Tanggal'**
  String get assetClearDate;

  /// No description provided for @assetWarrantyExpiringSoon.
  ///
  /// In id, this message translates to:
  /// **'Garansi H-{days}'**
  String assetWarrantyExpiringSoon(int days);

  /// No description provided for @assetWarrantyExpired.
  ///
  /// In id, this message translates to:
  /// **'Garansi Habis'**
  String get assetWarrantyExpired;

  /// No description provided for @assetWarrantyActive.
  ///
  /// In id, this message translates to:
  /// **'Garansi Aktif'**
  String get assetWarrantyActive;

  /// No description provided for @assetLinkedTasksTitle.
  ///
  /// In id, this message translates to:
  /// **'Jadwal Perawatan Terkait ({count})'**
  String assetLinkedTasksTitle(int count);

  /// No description provided for @assetDeleteTitle.
  ///
  /// In id, this message translates to:
  /// **'Hapus Kartu Aset?'**
  String get assetDeleteTitle;

  /// No description provided for @assetDeleteBody.
  ///
  /// In id, this message translates to:
  /// **'Hapus identitas \"{name}\"? Jadwal perawatannya tetap aman tersimpan.'**
  String assetDeleteBody(String name);

  /// No description provided for @assetLinkedFieldLabel.
  ///
  /// In id, this message translates to:
  /// **'Kartu Aset Terkait (Opsional)'**
  String get assetLinkedFieldLabel;

  /// No description provided for @assetLinkedNone.
  ///
  /// In id, this message translates to:
  /// **'Tanpa Kartu Aset'**
  String get assetLinkedNone;

  /// No description provided for @navStats.
  ///
  /// In id, this message translates to:
  /// **'Statistik'**
  String get navStats;

  /// No description provided for @serviceCostLabel.
  ///
  /// In id, this message translates to:
  /// **'Biaya Servis (Rp, Opsional)'**
  String get serviceCostLabel;

  /// No description provided for @serviceCostHint.
  ///
  /// In id, this message translates to:
  /// **'Misal 150000'**
  String get serviceCostHint;

  /// No description provided for @statsTitle.
  ///
  /// In id, this message translates to:
  /// **'Statistik Perawatan'**
  String get statsTitle;

  /// No description provided for @statsSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Ringkasan biaya, kepatuhan jadwal, dan estimasi bulan depan'**
  String get statsSubtitle;

  /// No description provided for @statsMonthlyExpense.
  ///
  /// In id, this message translates to:
  /// **'Biaya Bulan Ini'**
  String get statsMonthlyExpense;

  /// No description provided for @statsYearlyExpense.
  ///
  /// In id, this message translates to:
  /// **'Biaya Tahun Ini'**
  String get statsYearlyExpense;

  /// No description provided for @statsCompletedVsPending.
  ///
  /// In id, this message translates to:
  /// **'Selesai vs Tertunda'**
  String get statsCompletedVsPending;

  /// No description provided for @statsCompletedPendingSummary.
  ///
  /// In id, this message translates to:
  /// **'{done} selesai • {pending} perlu rawat'**
  String statsCompletedPendingSummary(int done, int pending);

  /// No description provided for @statsComplianceTitle.
  ///
  /// In id, this message translates to:
  /// **'Rasio Kepatuhan Jadwal'**
  String get statsComplianceTitle;

  /// No description provided for @statsComplianceEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada riwayat penyelesaian servis untuk menghitung rasio kepatuhan.'**
  String get statsComplianceEmpty;

  /// No description provided for @statsComplianceBreakdown.
  ///
  /// In id, this message translates to:
  /// **'{onTime} tepat waktu • {delayed} ditunda/terlambat'**
  String statsComplianceBreakdown(int onTime, int delayed);

  /// No description provided for @statsRankingTitle.
  ///
  /// In id, this message translates to:
  /// **'Pengeluaran per Aset / Barang'**
  String get statsRankingTitle;

  /// No description provided for @statsRankingEmpty.
  ///
  /// In id, this message translates to:
  /// **'Catat biaya servis pada riwayat agar grafik ranking pengeluaran tahun ini muncul.'**
  String get statsRankingEmpty;

  /// No description provided for @statsForecastTitle.
  ///
  /// In id, this message translates to:
  /// **'Perkiraan Biaya 30 Hari ke Depan'**
  String get statsForecastTitle;

  /// No description provided for @statsForecastHint.
  ///
  /// In id, this message translates to:
  /// **'Berdasarkan rata-rata riwayat biaya dari {count} tugas yang jatuh tempo dalam 30 hari ke depan.'**
  String statsForecastHint(int count);

  /// No description provided for @intervalSuggestionHeading.
  ///
  /// In id, this message translates to:
  /// **'Saran interval otomatis (ketuk untuk terapkan):'**
  String get intervalSuggestionHeading;

  /// No description provided for @saveZipFileButton.
  ///
  /// In id, this message translates to:
  /// **'Simpan Cadangan Lengkap (.zip)'**
  String get saveZipFileButton;

  /// No description provided for @shareZipFileButton.
  ///
  /// In id, this message translates to:
  /// **'Bagikan Cadangan (.zip)'**
  String get shareZipFileButton;

  /// No description provided for @pickBackupFileButton.
  ///
  /// In id, this message translates to:
  /// **'Pilih File (.zip / .json)'**
  String get pickBackupFileButton;

  /// No description provided for @zipPhotosIncludedLabel.
  ///
  /// In id, this message translates to:
  /// **'Mencakup database jadwal, aset, riwayat, & foto lokal.'**
  String get zipPhotosIncludedLabel;

  /// No description provided for @zipDecodeErrorToast.
  ///
  /// In id, this message translates to:
  /// **'Gagal membaca arsip ZIP: {reason}'**
  String zipDecodeErrorToast(String reason);

  /// No description provided for @reportCardTitle.
  ///
  /// In id, this message translates to:
  /// **'Buku Riwayat Perawatan'**
  String get reportCardTitle;

  /// No description provided for @reportCardDesc.
  ///
  /// In id, this message translates to:
  /// **'Ekspor catatan servis beserta biaya ke PDF siap cetak/kirim atau CSV untuk spreadsheet.'**
  String get reportCardDesc;

  /// No description provided for @exportPdfButton.
  ///
  /// In id, this message translates to:
  /// **'Ekspor Buku Riwayat (.pdf)'**
  String get exportPdfButton;

  /// No description provided for @exportCsvButton.
  ///
  /// In id, this message translates to:
  /// **'Ekspor Tabel Riwayat (.csv)'**
  String get exportCsvButton;

  /// No description provided for @widgetDueTodayLabel.
  ///
  /// In id, this message translates to:
  /// **'Perlu Dirawat Hari Ini'**
  String get widgetDueTodayLabel;

  /// No description provided for @widgetAllClearLabel.
  ///
  /// In id, this message translates to:
  /// **'Semua Terjadwal Aman'**
  String get widgetAllClearLabel;

  /// No description provided for @widgetTaskOverdue.
  ///
  /// In id, this message translates to:
  /// **'Terlambat!'**
  String get widgetTaskOverdue;

  /// No description provided for @widgetTaskDueToday.
  ///
  /// In id, this message translates to:
  /// **'Jatuh tempo hari ini'**
  String get widgetTaskDueToday;

  /// No description provided for @widgetTaskDaysLeft.
  ///
  /// In id, this message translates to:
  /// **'{days} hari lagi'**
  String widgetTaskDaysLeft(int days);

  /// No description provided for @scanReceiptButton.
  ///
  /// In id, this message translates to:
  /// **'Scan Struk (OCR)'**
  String get scanReceiptButton;

  /// No description provided for @scanReceiptTitle.
  ///
  /// In id, this message translates to:
  /// **'Scan Struk Servis / Pembelian'**
  String get scanReceiptTitle;

  /// No description provided for @scanReceiptDesc.
  ///
  /// In id, this message translates to:
  /// **'Foto atau pilih gambar struk untuk mengekstrak tanggal, nominal total, dan catatan secara offline on-device.'**
  String get scanReceiptDesc;

  /// No description provided for @scanReceiptPasteOption.
  ///
  /// In id, this message translates to:
  /// **'Tempel Teks Struk Manual'**
  String get scanReceiptPasteOption;

  /// No description provided for @scanReceiptNoTextToast.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada teks terbaca pada gambar struk.'**
  String get scanReceiptNoTextToast;

  /// No description provided for @scanReceiptPasteTitle.
  ///
  /// In id, this message translates to:
  /// **'Ekstrak Data Struk'**
  String get scanReceiptPasteTitle;

  /// No description provided for @scanReceiptPasteHintDesc.
  ///
  /// In id, this message translates to:
  /// **'Tempel atau ketik isi nota/struk untuk otomatis mengisi biaya & ringkasan:'**
  String get scanReceiptPasteHintDesc;

  /// No description provided for @scanReceiptPasteFieldHint.
  ///
  /// In id, this message translates to:
  /// **'BENGKEL MAJU JAYA\n25/11/2026\nGanti Oli + Filter\nTOTAL Rp 275.000'**
  String get scanReceiptPasteFieldHint;

  /// No description provided for @scanReceiptExtractButton.
  ///
  /// In id, this message translates to:
  /// **'Ekstrak Nominal'**
  String get scanReceiptExtractButton;

  /// No description provided for @tourSkipButton.
  ///
  /// In id, this message translates to:
  /// **'Lewati'**
  String get tourSkipButton;

  /// No description provided for @tourNextButton.
  ///
  /// In id, this message translates to:
  /// **'Lanjut'**
  String get tourNextButton;

  /// No description provided for @tourDoneButton.
  ///
  /// In id, this message translates to:
  /// **'Selesai'**
  String get tourDoneButton;

  /// No description provided for @tourAssetsTitle.
  ///
  /// In id, this message translates to:
  /// **'Kartu Identitas Aset & Garansi'**
  String get tourAssetsTitle;

  /// No description provided for @tourAssetsDesc.
  ///
  /// In id, this message translates to:
  /// **'Simpan merek, lokasi, foto aset, salin spesifikasi sekali tekan, dan aktifkan pengingat garansi H-30.'**
  String get tourAssetsDesc;

  /// No description provided for @tourTemplateFabTitle.
  ///
  /// In id, this message translates to:
  /// **'Tambah Cepat & Paket Template'**
  String get tourTemplateFabTitle;

  /// No description provided for @tourTemplateFabDesc.
  ///
  /// In id, this message translates to:
  /// **'Gunakan paket siap pakai (Mobil, AC, Akuarium, Perkakas) atau ketik nama barang untuk saran interval otomatis.'**
  String get tourTemplateFabDesc;

  /// No description provided for @tourStatsTitle.
  ///
  /// In id, this message translates to:
  /// **'Statistik & Perkiraan Biaya'**
  String get tourStatsTitle;

  /// No description provided for @tourStatsDesc.
  ///
  /// In id, this message translates to:
  /// **'Pantau biaya bulanan dan tahunan, rasio kepatuhan jadwal, ranking aset, serta estimasi biaya 30 hari ke depan.'**
  String get tourStatsDesc;

  /// No description provided for @tourBackupTitle.
  ///
  /// In id, this message translates to:
  /// **'Cadangan ZIP, PDF/CSV & Widget'**
  String get tourBackupTitle;

  /// No description provided for @tourBackupDesc.
  ///
  /// In id, this message translates to:
  /// **'Ekspor cadangan lengkap beserta foto ke ZIP, cetak buku riwayat PDF/CSV, dan pasang Widget Layar Utama 2x2 atau 4x2.'**
  String get tourBackupDesc;

  /// No description provided for @replayFeatureTourButton.
  ///
  /// In id, this message translates to:
  /// **'Panduan Fitur Baru'**
  String get replayFeatureTourButton;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'id'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'id':
      return AppLocalizationsId();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
