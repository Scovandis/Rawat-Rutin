// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appTitle => 'RawatRutin';

  @override
  String get localBadge => '✓ Lokal';

  @override
  String get scopePersonal => 'Pribadi';

  @override
  String get scopeHousehold => 'Rumah';

  @override
  String get scopeHouseholdFull => 'Berbagi Rumah';

  @override
  String get catAll => 'Semua';

  @override
  String get filterCategoryLabel => 'Kategori';

  @override
  String get filterStatusUrgent => 'Mendesak';

  @override
  String filterChipCount(String label, int count) {
    return '$label ($count)';
  }

  @override
  String get emptyFilterTitle => 'Tidak Ada Barang yang Cocok';

  @override
  String get emptyFilterDesc =>
      'Coba ubah atau hapus filter untuk melihat barang lainnya.';

  @override
  String get clearFilterAction => 'Hapus Filter';

  @override
  String get searchTooltip => 'Cari barang';

  @override
  String get searchHint => 'Cari nama barang atau sparepart';

  @override
  String get searchCloseTooltip => 'Tutup pencarian';

  @override
  String get catVehicle => 'Kendaraan';

  @override
  String get catHomeElectronics => 'Elektronik Rumah';

  @override
  String get catHobby => 'Hobi';

  @override
  String get catPersonalHealth => 'Kesehatan Personal';

  @override
  String get catPowerTools => 'Perkakas Listrik';

  @override
  String get triggerTime => 'Berdasarkan Waktu';

  @override
  String get triggerUsage => 'Berdasarkan Penggunaan / Angka';

  @override
  String get triggerTimeShort => 'Waktu (Hari)';

  @override
  String get triggerUsageShort => 'Angka (Km/L)';

  @override
  String get statusOverdue => 'Lewat';

  @override
  String get statusCritical => 'Kritis';

  @override
  String get statusSoon => 'Segera';

  @override
  String get statusSafe => 'Aman';

  @override
  String healthSemantics(int percent) {
    return 'Kondisi perawatan $percent persen';
  }

  @override
  String get unitDays => 'hari';

  @override
  String get unitLiters => 'liter';

  @override
  String intervalEvery(String value, String unit) {
    return 'Tiap $value $unit';
  }

  @override
  String remainingDaysOverdue(String count) {
    return 'Terlambat $count hari';
  }

  @override
  String get remainingDaysOverdueOne => 'Terlambat 1 hari';

  @override
  String get remainingDaysToday => 'Jatuh tempo hari ini';

  @override
  String remainingDaysLeft(String count) {
    return 'Sisa $count hari lagi';
  }

  @override
  String get remainingDaysLeftOne => 'Sisa 1 hari lagi';

  @override
  String remainingUsageOverdue(String count, String unit) {
    return 'Lewat $count $unit';
  }

  @override
  String get remainingUsageDue => 'Tepat batas servis';

  @override
  String remainingUsageLeft(String count, String unit) {
    return 'Sisa $count $unit';
  }

  @override
  String targetMeterLabel(String value, String unit) {
    return 'Target $value $unit';
  }

  @override
  String get navHome => 'Beranda';

  @override
  String get navShopping => 'Belanja';

  @override
  String get navBackup => 'Pengaturan';

  @override
  String dashboardAttention(String date, int count) {
    return '$date • $count perlu perhatian';
  }

  @override
  String dashboardSortUrgency(String date) {
    return '$date • Urut Urgensi';
  }

  @override
  String get addItemTooltip => 'Tambah Barang';

  @override
  String get loadErrorTitle => 'Gagal Memuat Jadwal';

  @override
  String get reloadAction => 'Muat Ulang';

  @override
  String get emptyCategoryTitle => 'Belum Ada Barang di Kategori Ini';

  @override
  String emptyScopeTitle(String scope) {
    return 'Belum Ada Jadwal $scope';
  }

  @override
  String get emptyDashboardDesc =>
      'Tambahkan barang dari template populer (AC, Motor, Filter Air, Akuarium, Vitamin) hanya dengan 3 kolom singkat.';

  @override
  String get addItemButton => 'Tambah Barang';

  @override
  String get completeTodayButton => 'Selesai Hari Ini';

  @override
  String resetToastMessage(String itemName) {
    return '$itemName direset ke 100%';
  }

  @override
  String get addNoteShort => '+ Catatan';

  @override
  String get undoAction => 'Urungkan';

  @override
  String updateMeterTitle(String unit) {
    return 'Perbarui Angka $unit';
  }

  @override
  String updateMeterSubtitle(String itemName, String target, String unit) {
    return '$itemName • Target servis: $target $unit';
  }

  @override
  String currentReadingLabel(String unit) {
    return 'Angka saat ini ($unit)';
  }

  @override
  String get invalidNumberError => 'Masukkan angka yang valid.';

  @override
  String minMeterError(String min, String unit) {
    return 'Minimal $min $unit (angka servis terakhir).';
  }

  @override
  String get saveCurrentReading => 'Simpan Angka Terkini';

  @override
  String get techNoteTitle => 'Catatan Teknis Perawatan';

  @override
  String get techNoteHint =>
      'Contoh: Oli Shell 10W-40, Teknisi AC Pak Budi (WA 0812...), biaya Rp 85.000';

  @override
  String get saveNoteButton => 'Simpan Catatan';

  @override
  String get editItemTitle => 'Edit Barang';

  @override
  String get addItemTitle => 'Tambah Barang';

  @override
  String get saveChangesButton => 'Simpan Perubahan';

  @override
  String get startTrackingButton => 'Mulai Pantau Perawatan';

  @override
  String get templatesHeading => 'Template Siap Pakai (1-Ketuk Isi Otomatis)';

  @override
  String get requiredInfoHeading => 'Informasi Wajib (3 Langkah)';

  @override
  String get fieldItemNameLabel => '1. Nama Barang / Perawatan';

  @override
  String get fieldItemNameHint => 'Misal: Cuci AC Kamar Utama';

  @override
  String get fieldItemNameError => 'Nama barang wajib diisi';

  @override
  String get fieldTriggerLabel => '2. Pemicu & Siklus Perawatan';

  @override
  String get fieldIntervalLabel => 'Setiap (Interval)';

  @override
  String get fieldIntervalError => 'Harus > 0';

  @override
  String get intervalSnackError => 'Interval siklus harus berupa angka > 0.';

  @override
  String get fieldUnitLabel => 'Satuan';

  @override
  String get fieldUnitHint => 'km / liter';

  @override
  String get fieldLastServicedLabel => '3. Terakhir Dirawat Kapan?';

  @override
  String datePrefixLabel(String date) {
    return 'Tanggal: $date';
  }

  @override
  String get fieldLastMeterLabel => 'Angka Servis Lalu';

  @override
  String get fieldCurrentMeterLabel => 'Angka Sekarang';

  @override
  String fieldCurrentMeterMinError(int min) {
    return 'Min $min';
  }

  @override
  String get optionalSectionHeading =>
      'Kategori, Rumah & Spesifikasi (Opsional)';

  @override
  String get fieldCategoryLabel => 'Kategori / Ruangan';

  @override
  String get fieldAssigneeLabel => 'PIC Anggota Keluarga';

  @override
  String get fieldAssigneeHint => 'Misal: Andri / Istri';

  @override
  String get fieldSparePartLabel => 'Sparepart / Bahan yang Perlu Dibeli';

  @override
  String get fieldSparePartHint =>
      'Otomatis masuk tab Belanja saat mendekati servis';

  @override
  String get fieldTechSpecLabel => 'Catatan Spesifikasi / Kontak Teknisi';

  @override
  String get fieldTechSpecHint =>
      'Contoh: Ukuran filter 10 inch, Tipe oli 10W-40, WA Teknisi';

  @override
  String get detailFallbackTitle => 'Detail Barang';

  @override
  String get itemNotFoundTitle => 'Barang Tidak Ditemukan';

  @override
  String get editItemTooltip => 'Edit Barang';

  @override
  String get deleteItemTooltip => 'Hapus Barang';

  @override
  String get recordServiceCta => 'Catat Perawatan & Reset 100%';

  @override
  String get deleteDialogTitle => 'Hapus Barang?';

  @override
  String deleteDialogBody(String name) {
    return 'Seluruh jadwal dan riwayat \"$name\" akan dihapus permanen.';
  }

  @override
  String get cancelButton => 'Batal';

  @override
  String get deleteButton => 'Hapus';

  @override
  String snoozedMessage(int days) {
    return 'Pengingat ditunda $days hari ke depan.';
  }

  @override
  String get cycleStatusLabel => 'Status Siklus';

  @override
  String get lastServicedLabel => 'Terakhir Dirawat';

  @override
  String get nextTargetLabel => 'Target Berikutnya';

  @override
  String get snooze1Day => 'Tunda 1 Hari';

  @override
  String get snooze3Days => 'Tunda 3 Hari';

  @override
  String updateReadingButton(String reading, String unit) {
    return 'Perbarui Angka ($reading $unit)';
  }

  @override
  String get techSpecsCardTitle => 'Spesifikasi Teknis & Kebutuhan';

  @override
  String get techSpecsEmpty =>
      'Belum ada catatan spesifikasi (klik ikon pensil di kanan atas untuk mengisi tipe oli / ukuran filter / nomor WA teknisi).';

  @override
  String routineSparePartLabel(String part) {
    return 'Sparepart rutin: $part';
  }

  @override
  String historyHeading(int count) {
    return 'Riwayat Perawatan ($count)';
  }

  @override
  String get historyEmpty =>
      'Belum ada catatan riwayat servis untuk barang ini.';

  @override
  String historyAtMeter(String date, String meter, String unit) {
    return '$date • Pada $meter $unit';
  }

  @override
  String get historyTapToAddNote => 'Ketuk pensil untuk tambah catatan servis';

  @override
  String get editNoteTooltip => 'Ubah Catatan';

  @override
  String get saveNoteFailed => 'Gagal menyimpan catatan servis.';

  @override
  String get shoppingTitle => 'Daftar Belanja Sparepart';

  @override
  String get shoppingLoadError => 'Gagal Memuat Daftar Belanja';

  @override
  String get shoppingEmptyTitle => 'Belum Ada Sparepart yang Perlu Dibeli';

  @override
  String get shoppingEmptyDesc =>
      'Saat jadwal perawatan mendekati H-7 atau kondisi di bawah 25%, kebutuhan sparepart otomatis muncul di sini.';

  @override
  String get shoppingBanner =>
      'Otomatis dikumpulkan dari barang yang mendekati jadwal servis (H-7 / kondisi <= 25%).';

  @override
  String shoppingForItem(String itemName, String urgency) {
    return 'Untuk: $itemName • $urgency';
  }

  @override
  String shoppingSpecs(String spec) {
    return 'Spesifikasi: $spec';
  }

  @override
  String get viewItemButton => 'Lihat Barang';

  @override
  String get backupTitle => 'Pengaturan & Backup';

  @override
  String get languageCardTitle => 'Bahasa Aplikasi';

  @override
  String get languageCardDesc =>
      'Pilih bahasa antarmuka RawatRutin secara langsung.';

  @override
  String get languageSystem => 'Ikuti Sistem';

  @override
  String get languageIndonesian => 'Indonesia';

  @override
  String get languageEnglish => 'Inggris';

  @override
  String get themeCardTitle => 'Tema Tampilan';

  @override
  String get themeCardDesc =>
      'Pilih tampilan mengikuti tema sistem, terang, atau gelap.';

  @override
  String get themeSystem => 'Ikuti Sistem';

  @override
  String get themeLight => 'Terang';

  @override
  String get themeDark => 'Gelap';

  @override
  String get offlineCardTitle => '100% Offline-First & Privasi Terjaga';

  @override
  String get offlineCardDesc =>
      'Seluruh jadwal perawatan dan catatan teknis tersimpan lokal di perangkat Anda sehingga tetap instan dibuka di garasi atau ruang mesin tanpa sinyal internet.';

  @override
  String get exportJsonButton => 'Ekspor & Salin Cadangan JSON';

  @override
  String get importJsonButton => 'Impor / Pulihkan dari JSON';

  @override
  String get exportSuccessToast =>
      'Cadangan JSON berhasil dibuat & disalin ke Clipboard!';

  @override
  String restoreSuccessToast(int items, int logs) {
    return 'Berhasil memulihkan $items barang & $logs riwayat!';
  }

  @override
  String summaryCounts(int items, int logs) {
    return '$items Barang • $logs Riwayat Servis';
  }

  @override
  String lastProcessedLabel(String date) {
    return 'Terakhir diproses: $date';
  }

  @override
  String get restoreSheetTitle => 'Pulihkan Cadangan JSON';

  @override
  String get restoreSheetDesc =>
      'Tempel (Paste) teks cadangan JSON RawatRutin di bawah ini untuk memulihkan seluruh jadwal & riwayat.';

  @override
  String get restoreNowButton => 'Pulihkan Sekarang';

  @override
  String get tplAcName => 'Cuci AC Ruang Tamu';

  @override
  String get tplAcSpec => 'Cuci evaporator indoor/outdoor & cek tekanan freon';

  @override
  String get tplMotorOilName => 'Ganti Oli Motor';

  @override
  String get tplMotorOilSpec =>
      'Tipe oli: SAE 10W-40 Sintetik • Kapasitas 0.8L';

  @override
  String get tplMotorOilPart => 'Oli Mesin Motor 10W-40';

  @override
  String get tplWaterFilterName => 'Ganti Filter Air RO';

  @override
  String get tplWaterFilterSpec =>
      'Ukuran filter: 10 inch • Sedimen PP 5 mikron';

  @override
  String get tplWaterFilterPart => 'Cartridge Filter Air 10 inch';

  @override
  String get tplFridgeName => 'Bersihkan Kondensor Kulkas';

  @override
  String get tplFridgeSpec =>
      'Bersihkan debu kisi belakang & cek karet seal pintu';

  @override
  String get tplAquariumName => 'Kuras Akuarium';

  @override
  String get tplAquariumSpec =>
      'Ganti 30% air + antiklorin & bilas media filter';

  @override
  String get tplAquariumPart => 'Cairan Antiklorin Akuarium';

  @override
  String get tplPlantName => 'Pupuk Tanaman Hias';

  @override
  String get tplPlantSpec => 'Pupuk organik/NPK cair dosis ringan pagi hari';

  @override
  String get tplPlantPart => 'Pupuk Cair Tanaman';

  @override
  String get tplToothbrushName => 'Ganti Sikat Gigi';

  @override
  String get tplToothbrushSpec => 'Kepala sikat bulu halus (soft)';

  @override
  String get tplToothbrushPart => 'Sikat Gigi Soft Baru';

  @override
  String get tplVitaminName => 'Minum Vitamin Harian';

  @override
  String get tplVitaminSpec => '1 kapsul setelah sarapan pagi';

  @override
  String get tplVitaminPart => 'Suplemen Vitamin Harian';

  @override
  String get notifChannelName => 'Pengingat Perawatan Barang';

  @override
  String get notifChannelDesc =>
      'Pengingat bertahap H-3 persiapan dan Hari-H jadwal perawatan barang.';

  @override
  String notifPrepTitle(String itemName) {
    return 'Persiapan H-3: $itemName';
  }

  @override
  String notifPrepBodyWithPart(String part) {
    return '3 hari lagi jadwal perawatan. Siapkan $part!';
  }

  @override
  String get notifPrepBodyNoPart =>
      '3 hari lagi waktunya perawatan. Siapkan jadwal/teknisi dari sekarang.';

  @override
  String notifDueTitle(String itemName) {
    return 'Waktunya Rawat: $itemName';
  }

  @override
  String notifDueBody(String itemName) {
    return 'Hari ini jadwal perawatan $itemName. Ketuk \"Selesai Hari Ini\" setelah dikerjakan.';
  }

  @override
  String notifWarrantyTitle(String assetName) {
    return 'Garansi H-30: $assetName';
  }

  @override
  String notifWarrantyBody(String assetName) {
    return 'Garansi $assetName berakhir 30 hari lagi. Cek struk atau klaim sebelum kedaluwarsa.';
  }

  @override
  String get errDatabaseLoadItems => 'Gagal memuat daftar perawatan barang.';

  @override
  String get errItemNotFound => 'Data barang tidak ditemukan.';

  @override
  String get errDatabaseLoadDetail => 'Gagal memuat detail barang.';

  @override
  String get errDatabaseLoadLogs => 'Gagal memuat riwayat servis.';

  @override
  String get errDatabaseSaveItem => 'Gagal menyimpan data barang.';

  @override
  String get errDatabaseDeleteItem => 'Gagal menghapus barang.';

  @override
  String get errDatabaseComplete => 'Gagal mencatat penyelesaian perawatan.';

  @override
  String get errDatabaseUndo => 'Gagal membatalkan pencatatan servis.';

  @override
  String get errDatabaseUpdateNote => 'Gagal memperbarui catatan servis.';

  @override
  String get errDatabaseUpdateMeter => 'Gagal memperbarui angka meter.';

  @override
  String get errDatabaseSnooze => 'Gagal menunda pengingat perawatan.';

  @override
  String get errLogNotFound => 'Riwayat tidak ditemukan.';

  @override
  String get errShoppingLoad => 'Gagal memuat status daftar belanja.';

  @override
  String get errShoppingToggle => 'Gagal memperbarui status belanja.';

  @override
  String errValidMeterBelowLast(String min, String unit) {
    return 'Angka meter tidak boleh lebih kecil dari servis terakhir ($min $unit).';
  }

  @override
  String get errValidNameRequired => 'Nama barang wajib diisi.';

  @override
  String get errValidIntervalPositive => 'Siklus perawatan harus lebih dari 0.';

  @override
  String get errValidCurrentMeterBelowLast =>
      'Angka meter saat ini tidak boleh kurang dari angka saat terakhir dirawat.';

  @override
  String get errValidSnoozeRange =>
      'Durasi tunda harus antara 1 sampai 7 hari.';

  @override
  String get errBackupExport => 'Gagal mengekspor cadangan data JSON.';

  @override
  String get errBackupEmpty =>
      'Data JSON kosong. Tempel isi cadangan terlebih dahulu.';

  @override
  String get errBackupTooLarge =>
      'Ukuran berkas cadangan melebihi batas aman 5 MB.';

  @override
  String get errBackupInvalidObject =>
      'Format JSON tidak dikenali sebagai cadangan RawatRutin.';

  @override
  String get errBackupWrongApp =>
      'Cadangan bukan berasal dari aplikasi RawatRutin.';

  @override
  String get errBackupUnsupportedSchema =>
      'Struktur cadangan tidak lengkap atau versi skema tidak didukung.';

  @override
  String get errBackupInvalidEntry =>
      'Terdapat entri barang tidak valid di dalam JSON.';

  @override
  String get errBackupCorruptColumns =>
      'Kolom wajib barang (id/nama/siklus/tanggal) ada yang rusak atau hilang.';

  @override
  String get errBackupMalformedJson =>
      'Teks JSON tidak valid. Periksa kembali tanda kurung atau kutip.';

  @override
  String get errBackupRestoreFailed =>
      'Gagal memulihkan data. Pastikan teks JSON utuh dan benar.';

  @override
  String get errUnexpected =>
      'Terjadi kesalahan tak terduga. Silakan coba lagi.';

  @override
  String get notifCardTitle => 'Pengingat & Notifikasi';

  @override
  String get notifCardDesc =>
      'Pengingat lokal dijadwalkan pukul 08:30 pada H-3 persiapan dan Hari-H.';

  @override
  String notifPendingCount(int count) {
    return '$count pengingat terjadwal aktif';
  }

  @override
  String get notifTestButton => 'Kirim Notifikasi Uji';

  @override
  String get notifTestTitle => 'Uji Pengingat RawatRutin';

  @override
  String get notifTestBody =>
      'Notifikasi lokal dan saluran pengingat berjalan lancar di perangkat ini.';

  @override
  String get notifTestSuccess =>
      'Notifikasi uji dikirim! Periksa bilah status perangkat.';

  @override
  String get notifTestDenied =>
      'Izin notifikasi belum aktif. Aktifkan di Pengaturan sistem.';

  @override
  String get notifSimulateButton => 'Simulasi Alarm Item Nyata (5 Detik)';

  @override
  String notifSimulateScheduled(String itemName) {
    return 'Alarm dijadwalkan untuk \"$itemName\" (muncul ±5 detik lagi).';
  }

  @override
  String get notifSimulateEmpty =>
      'Tambahkan minimal 1 barang berbasis waktu untuk simulasi.';

  @override
  String get notifBatteryHint =>
      'Tips HP Samsung/Xiaomi: Atur baterai RawatRutin ke \"Tidak Dibatasi\" dan kecualikan dari mode Tidur Nyenyak agar alarm 08:30 tetap tepat waktu.';

  @override
  String get supportCardTitle => 'Masukan & Privasi';

  @override
  String get supportCardDesc =>
      'Kelola laporan crash otomatis, kirim saran perbaikan ke pengembang, atau baca kebijakan privasi.';

  @override
  String get crashReportingToggleTitle => 'Laporan Crash Otomatis';

  @override
  String get crashReportingToggleDesc =>
      'Kirim diagnostik error teknis via Firebase Crashlytics agar bug cepat diperbaiki (tanpa catatan, jadwal, atau foto pribadi).';

  @override
  String get crashTestButton => 'Simulasi Crash Uji (Dev)';

  @override
  String get feedbackButton => 'Masukan & Saran';

  @override
  String get feedbackEmailSubject => 'Masukan RawatRutin';

  @override
  String get feedbackEmailPrompt =>
      'Tulis masukan, saran, atau kendala yang Anda alami di sini:';

  @override
  String get feedbackDeviceInfoHeader =>
      'Info perangkat (opsional, boleh dihapus):';

  @override
  String get feedbackNoEmailApp =>
      'Tidak ada aplikasi email di perangkat ini. Hubungi hwaheedxy354@gmail.com.';

  @override
  String get privacyPolicyButton => 'Kebijakan Privasi';

  @override
  String get privacyDialogTitle => 'Kebijakan Privasi';

  @override
  String get privacySummaryOffline =>
      'Seluruh jadwal, kartu aset, foto aset/struk (rawat_photos), riwayat servis, dan snapshot widget disimpan 100% lokal di perangkat. Pemindaian struk diproses on-device oleh Google ML Kit tanpa mengirim data atau foto ke server RawatRutin.';

  @override
  String get privacySummaryFeedback =>
      'Di Android, Firebase Crashlytics aktif secara default untuk mengirim diagnostik error teknis tanpa data pribadi (bisa dimatikan di Pengaturan). Izin notifikasi & mulai ulang dipakai untuk pengingat lokal H-3, Hari-H pukul 08:30, dan H-30 garansi; Masukan & Saran mengisi draf email yang baru terkirim bila Anda menekan kirim.';

  @override
  String get privacyReadOnlineButton => 'Baca Versi Lengkap (Web)';

  @override
  String get privacyOpenBrowserError =>
      'Tidak ada browser untuk membuka tautan kebijakan privasi.';

  @override
  String get closeAction => 'Tutup';

  @override
  String get addFromTemplateButton => 'Tambah dari Template Paket';

  @override
  String get templatePacksTitle => 'Pilih Paket Perawatan';

  @override
  String get templatePacksSubtitle =>
      'Pilih kategori dan paket untuk langsung mengaktifkan beberapa jadwal sekaligus.';

  @override
  String get templateAllCategories => 'Semua Kategori';

  @override
  String templateTaskCountChip(int count) {
    return '$count tugas';
  }

  @override
  String get templateCreateAssetToggle => 'Buat juga Kartu Identitas Aset';

  @override
  String get templateAssetNameLabel => 'Nama Aset / Paket';

  @override
  String get templateStartDatePrefix => 'Mulai:';

  @override
  String templateSaveSelectedButton(int count) {
    return 'Simpan $count Tugas & Aktifkan Alarm';
  }

  @override
  String templateSavedToast(int count) {
    return '$count jadwal perawatan berhasil ditambahkan.';
  }

  @override
  String get templatePickAtLeastOne =>
      'Centang minimal 1 tugas untuk disimpan.';

  @override
  String get saveJsonFileButton => 'Simpan ke File JSON (.json)';

  @override
  String get shareJsonFileButton => 'Bagikan File Cadangan';

  @override
  String get backupFileSavedToast => 'File cadangan berhasil disimpan.';

  @override
  String get backupFileSaveCancelled =>
      'Penyimpanan file dibatalkan atau gagal.';

  @override
  String get pickJsonFileButton => 'Pilih File .json';

  @override
  String get restoreModeLabel => 'Mode Pemulihan:';

  @override
  String get restoreModeOverwrite => 'Timpa Semua';

  @override
  String get restoreModeMerge => 'Gabung (Merge)';

  @override
  String get restoreModeMergeHint =>
      'Data yang sudah ada dipertahankan; barang & riwayat baru dari cadangan ditambahkan.';

  @override
  String get assetsScreenTitle => 'Kartu Identitas Aset';

  @override
  String get addAssetButton => 'Tambah Aset';

  @override
  String get editAssetTitle => 'Edit Aset';

  @override
  String get emptyAssetsTitle => 'Belum Ada Kartu Aset';

  @override
  String get emptyAssetsDesc =>
      'Simpan merek, lokasi, foto, spesifikasi sparepart custom, serta info garansi H-30 agar tidak lupa di toko atau bengkel.';

  @override
  String get copySpecsButton => 'Salin Spesifikasi';

  @override
  String get specsCopiedToast =>
      'Spesifikasi disalin & siap ditempel ke WhatsApp/catatan.';

  @override
  String get assetBrandLabel => 'Merek / Tipe';

  @override
  String get assetLocationLabel => 'Lokasi Penyimpanan';

  @override
  String get assetSpecsCardTitle => 'Spesifikasi Cepat (Custom)';

  @override
  String get assetAddSpecButton => 'Tambah Spesifikasi';

  @override
  String get assetSpecKeyLabel => 'Label (mis. Ukuran Ban)';

  @override
  String get assetSpecValueLabel => 'Nilai (mis. 195/65 R15)';

  @override
  String get assetWarrantyCardTitle => 'Info Pembelian & Garansi';

  @override
  String get assetPurchaseDateLabel => 'Tanggal Beli';

  @override
  String get assetPurchasePriceLabel => 'Harga Beli (Rp)';

  @override
  String get assetVendorLabel => 'Toko / Penjual';

  @override
  String get assetSerialLabel => 'Nomor Seri';

  @override
  String get assetWarrantyDateLabel => 'Tanggal Habis Garansi';

  @override
  String get assetPhotoLabel => 'Foto Aset';

  @override
  String get assetReceiptPhotoLabel => 'Foto Struk Pembelian';

  @override
  String get assetPickGallery => 'Pilih Foto / Galeri';

  @override
  String get assetTakePhoto => 'Ambil Kamera';

  @override
  String get assetClearDate => 'Hapus Tanggal';

  @override
  String assetWarrantyExpiringSoon(int days) {
    return 'Garansi H-$days';
  }

  @override
  String get assetWarrantyExpired => 'Garansi Habis';

  @override
  String get assetWarrantyActive => 'Garansi Aktif';

  @override
  String assetLinkedTasksTitle(int count) {
    return 'Jadwal Perawatan Terkait ($count)';
  }

  @override
  String get assetDeleteTitle => 'Hapus Kartu Aset?';

  @override
  String assetDeleteBody(String name) {
    return 'Hapus identitas \"$name\"? Jadwal perawatannya tetap aman tersimpan.';
  }

  @override
  String get assetLinkedFieldLabel => 'Kartu Aset Terkait (Opsional)';

  @override
  String get assetLinkedNone => 'Tanpa Kartu Aset';

  @override
  String get navStats => 'Statistik';

  @override
  String get serviceCostLabel => 'Biaya Servis (Rp, Opsional)';

  @override
  String get serviceCostHint => 'Misal 150000';

  @override
  String get statsTitle => 'Statistik Perawatan';

  @override
  String get statsSubtitle =>
      'Ringkasan biaya, kepatuhan jadwal, dan estimasi bulan depan';

  @override
  String get statsMonthlyExpense => 'Biaya Bulan Ini';

  @override
  String get statsYearlyExpense => 'Biaya Tahun Ini';

  @override
  String get statsCompletedVsPending => 'Selesai vs Tertunda';

  @override
  String statsCompletedPendingSummary(int done, int pending) {
    return '$done selesai • $pending perlu rawat';
  }

  @override
  String get statsComplianceTitle => 'Rasio Kepatuhan Jadwal';

  @override
  String get statsComplianceEmpty =>
      'Belum ada riwayat penyelesaian servis untuk menghitung rasio kepatuhan.';

  @override
  String statsComplianceBreakdown(int onTime, int delayed) {
    return '$onTime tepat waktu • $delayed ditunda/terlambat';
  }

  @override
  String get statsRankingTitle => 'Pengeluaran per Aset / Barang';

  @override
  String get statsRankingEmpty =>
      'Catat biaya servis pada riwayat agar grafik ranking pengeluaran tahun ini muncul.';

  @override
  String get statsForecastTitle => 'Perkiraan Biaya 30 Hari ke Depan';

  @override
  String statsForecastHint(int count) {
    return 'Berdasarkan rata-rata riwayat biaya dari $count tugas yang jatuh tempo dalam 30 hari ke depan.';
  }

  @override
  String get intervalSuggestionHeading =>
      'Saran interval otomatis (ketuk untuk terapkan):';

  @override
  String get saveZipFileButton => 'Simpan Cadangan Lengkap (.zip)';

  @override
  String get shareZipFileButton => 'Bagikan Cadangan (.zip)';

  @override
  String get pickBackupFileButton => 'Pilih File (.zip / .json)';

  @override
  String get zipPhotosIncludedLabel =>
      'Mencakup database jadwal, aset, riwayat, & foto lokal.';

  @override
  String zipDecodeErrorToast(String reason) {
    return 'Gagal membaca arsip ZIP: $reason';
  }

  @override
  String get reportCardTitle => 'Buku Riwayat Perawatan';

  @override
  String get reportCardDesc =>
      'Ekspor catatan servis beserta biaya ke PDF siap cetak/kirim atau CSV untuk spreadsheet.';

  @override
  String get exportPdfButton => 'Ekspor Buku Riwayat (.pdf)';

  @override
  String get exportCsvButton => 'Ekspor Tabel Riwayat (.csv)';

  @override
  String get widgetDueTodayLabel => 'Perlu Dirawat Hari Ini';

  @override
  String get widgetAllClearLabel => 'Semua Terjadwal Aman';

  @override
  String get widgetTaskOverdue => 'Terlambat!';

  @override
  String get widgetTaskDueToday => 'Jatuh tempo hari ini';

  @override
  String widgetTaskDaysLeft(int days) {
    return '$days hari lagi';
  }

  @override
  String get scanReceiptButton => 'Scan Struk (OCR)';

  @override
  String get scanReceiptTitle => 'Scan Struk Servis / Pembelian';

  @override
  String get scanReceiptDesc =>
      'Foto atau pilih gambar struk untuk mengekstrak tanggal, nominal total, dan catatan secara offline on-device.';

  @override
  String get scanReceiptPasteOption => 'Tempel Teks Struk Manual';

  @override
  String get scanReceiptNoTextToast =>
      'Tidak ada teks terbaca pada gambar struk.';

  @override
  String get scanReceiptPasteTitle => 'Ekstrak Data Struk';

  @override
  String get scanReceiptPasteHintDesc =>
      'Tempel atau ketik isi nota/struk untuk otomatis mengisi biaya & ringkasan:';

  @override
  String get scanReceiptPasteFieldHint =>
      'BENGKEL MAJU JAYA\n25/11/2026\nGanti Oli + Filter\nTOTAL Rp 275.000';

  @override
  String get scanReceiptExtractButton => 'Ekstrak Nominal';

  @override
  String get tourSkipButton => 'Lewati';

  @override
  String get tourNextButton => 'Lanjut';

  @override
  String get tourDoneButton => 'Selesai';

  @override
  String get tourAssetsTitle => 'Kartu Identitas Aset & Garansi';

  @override
  String get tourAssetsDesc =>
      'Simpan merek, lokasi, foto aset, salin spesifikasi sekali tekan, dan aktifkan pengingat garansi H-30.';

  @override
  String get tourTemplateFabTitle => 'Tambah Cepat & Paket Template';

  @override
  String get tourTemplateFabDesc =>
      'Gunakan paket siap pakai (Mobil, AC, Akuarium, Perkakas) atau ketik nama barang untuk saran interval otomatis.';

  @override
  String get tourStatsTitle => 'Statistik & Perkiraan Biaya';

  @override
  String get tourStatsDesc =>
      'Pantau biaya bulanan dan tahunan, rasio kepatuhan jadwal, ranking aset, serta estimasi biaya 30 hari ke depan.';

  @override
  String get tourBackupTitle => 'Cadangan ZIP, PDF/CSV & Widget';

  @override
  String get tourBackupDesc =>
      'Ekspor cadangan lengkap beserta foto ke ZIP, cetak buku riwayat PDF/CSV, dan pasang Widget Layar Utama 2x2 atau 4x2.';

  @override
  String get replayFeatureTourButton => 'Panduan Fitur Baru';
}
