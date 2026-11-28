---
name: audit-risiko-aplikasi
description: Standar komprehensif audit risiko aplikasi Flutter (Statis & Runtime) berbasis 7 Kategori Kegagalan Kritis: (1) Stabilitas & Crash, (2) Performa UI & Responsivitas, (3) Konkurensi & Asynchronous, (4) Siklus Hidup & State Management, (5) Jaringan & Sinkronisasi, (6) Penyimpanan & Database Lokal, (7) Kompatibilitas OS, Izin & Resource. Mengatur klasifikasi keparahan (Tinggi, Sedang, Rendah), pola deteksi kode statis (grep/regex), audit kepatuhan notifikasi/alarm/background, strategi mitigasi teruji, serta workflow eksekusi perbaikan step-by-step (1 per 1 commit & verifikasi test/perangkat). Gunakan saat user mengetik "/audit-risiko-aplikasi", meminta audit risiko kode, analisis statis keandalan aplikasi, atau review menyeluruh sebelum rilis.
---

# SKILL: AUDIT RISIKO APLIKASI FLUTTER (7-CATEGORY RESILIENCE PLAYBOOK)

Skill ini adalah standar operasional dan panduan eksekusi menyeluruh untuk melakukan **Audit Risiko Kegagalan Aplikasi Flutter (Android & iOS)** pada proyek **Rawat**, memetakan kerentanan arsitektural, stabilitas, performa, dan kompatibilitas OS, serta memandu proses perbaikan bertahap (*step-by-step*) dengan verifikasi ketat.

Tujuan utama skill ini: **Mencegah crash/red-screen runtime, mencegah inkonsistensi siklus perawatan & riwayat servis, menjamin notifikasi lokal & jadwal pengingat tidak pernah gagal diam-diam (*silent failure*), serta menjaga integritas state aplikasi di bawah kondisi perangkat ekstrem.**

---

## 1. Taksonomi 7 Kategori Risiko Kegagalan

Setiap kode aplikasi Flutter diperiksa secara mendalam terhadap 7 kategori risiko berikut:

```
┌─────────────────────────────────────────────────────────────────────────────────┐
│                    7 PILAR AUDIT RISIKO APLIKASI FLUTTER                        │
├─────────────────────┬─────────────────────┬─────────────────────────────────────┤
│ 1. Stabilitas       │ 2. Performa UI      │ 3. Konkurensi & Async               │
│    • Unhandled Err  │    • UI Isolate Lag │    • Race Condition DB              │
│    • Null/Cast (!)  │    • Shader/Rebuild │    • Duplicate Trigger / Multi-Tap  │
│    • OOM Image/JSON │    • RenderOverflow │    • Unawaited Future / Isolate     │
│    • Memory Leak    │    • Inset Clipping │                                     │
├─────────────────────┼─────────────────────┼─────────────────────────────────────┤
│ 4. Siklus Hidup     │ 5. Jaringan/Sync    │ 6. Penyimpanan & Database (Drift)   │
│    • !mounted Crash │    • Silent Fail    │    • Schema Migration Crash         │
│    • Disposed Ctrl  │    • Stale Data     │    • Partial Write Tanpa Transaksi  │
│    • Riverpod Leak  │    • Security/TLS   │    • Corrupted Backup / Restore     │
│    • Nav State Loss │    • Infinite Load  │    • Alarm Batal Sebelum DB Commit  │
├─────────────────────┴─────────────────────┴─────────────────────────────────────┤
│ 7. Kompatibilitas OS, Izin & Resource                                           │
│    • Background Restrictions (OEM Task Killers: MIUI / ColorOS / HyperOS)       │
│    • Permission Revocation (POST_NOTIFICATIONS, SCHEDULE_EXACT_ALARM)           │
│    • Notification ID Collision (Hari-H vs Pengingat H-X vs Snooze)              │
│    • Timezone Shifts (DST/Travel), Page Alignment 16KB, Obsolete Packages       │
└─────────────────────────────────────────────────────────────────────────────────┘
```

---

### Kategori 1: Stabilitas Aplikasi & Crash
- **Unhandled Exception & Null Bang (`!`):**
  - Penggunaan force-unwrap (`!`), `as T` paksa, atau `.first` / `.single` pada koleksi kosong tanpa fallback aman (`firstOrNull`).
  - `Future` atau `Stream` database/file picker tanpa penanganan error (`try/catch`, `AsyncValue.guard`, atau `Result<T>`), serta absennya `PlatformDispatcher.instance.onError` / `FlutterError.onError` global di `main.dart`.
  - Parsing input angka/tanggal pengguna menggunakan `int.parse` / `DateTime.parse` mentah alih-alih `int.tryParse` / `DateTime.tryParse`.
- **OutOfMemoryError (OOM):**
  - Memuat gambar nota/foto barang resolusi penuh dengan `Image.file` / `Image.memory` tanpa `cacheWidth` / `cacheHeight` dan batas kompresi.
  - Membaca file backup JSON/ZIP raksasa ke memori utama sekaligus tanpa validasi ukuran berkas maksimum.
- **Memory Leak & Undisposed Controllers:**
  - `TextEditingController`, `ScrollController`, `AnimationController`, `FocusNode`, atau `StreamSubscription` yang dibuat di `State` tanpa di-`dispose()` di `dispose()`.
- **Native Crash & 16 KB Page Alignment:**
  - Target Android 15+ (API 35+) dengan native libraries `.so` dari plugin pihak ketiga yang belum selaras 16 KB page size.

---

### Kategori 2: Performa UI & Responsivitas (60/120fps)
- **Blocking UI Isolate (Freeze / ANR):**
  - Menjalankan operasi I/O sinkron (`File.readAsStringSync()`, `writeAsBytesSync()`) atau parsing JSON/ZIP besar di Main UI Isolate tanpa `Isolate.run(...)`.
  - Inisialisasi berat yang menghambat `runApp()` di `main()` sehingga layar splash tertahan lama.
- **Jank / Excessive Widget Rebuilds:**
  - Memanggil `ref.watch(...)` pada seluruh objek state besar di root `Scaffold` alih-alih `.select(...)` pada field spesifik atau mengisolasi widget kecil dengan `Consumer`.
  - Membuat daftar panjang dengan `Column(children: items.map(...).toList())` di dalam `SingleChildScrollView` alih-alih `ListView.builder` / `SliverList.builder`.
- **RenderFlex Overflow & Inset Clipping:**
  - `Row` berisi `Text` dinamis tanpa `Expanded`/`Flexible`, atau *BottomSheet* form tertutup keyboard karena mengabaikan `MediaQuery.viewInsetsOf(context).bottom` dan `SafeArea`.

---

### Kategori 3: Konkurensi & Asynchronous
- **Race Condition Database:**
  - Menyelesaikan perawatan (*complete/reset maintenance*) dengan membaca data di UI, menghitung tanggal jatuh tempo berikutnya di luar transaksi, lalu menulis riwayat servis dan update jadwal utama secara terpisah tanpa `db.transaction(() async { ... })`.
  - Mencari atau menghapus item/riwayat menggunakan pencocokan string nama alih-alih Primary Key/UUID unik.
- **Duplicate Trigger & Multi-Tap:**
  - Tombol "Simpan Barang", "Catat Servis", atau "Hapus" dapat ditekan berkali-kali dengan cepat sebelum `Future` selesai, menghasilkan riwayat servis ganda (solusi: kunci state `isSubmitting` di notifier dan disable `onPressed: isSubmitting ? null : _submit`).
- **Unawaited Critical Operations:**
  - Fire-and-forget `Future` tanpa `await` pada operasi tulis DB atau penjadwalan ulang notifikasi yang menyebabkan navigasi `context.pop()` menutup halaman sebelum state konsisten.

---

### Kategori 4: Siklus Hidup & Manajemen State
- **Use of `BuildContext` Across Async Gaps (`!mounted`):**
  - Memanggil `ScaffoldMessenger.of(context)`, `Navigator.of(context)`, atau `context.pop()` setelah `await` tanpa memeriksa `if (!context.mounted) return;`.
- **Riverpod Lifecycle & Stale State:**
  - Notifier `autoDispose` yang dibatalkan di tengah operasi tulis penting saat user keluar dari layar (gunakan `ref.keepAlive()` sementara selama transaksi mutasi kritis berlangsung).
  - Menyimpan state navigasi atau filter sementara di variabel global mutable di luar provider Riverpod atau parameter `go_router`.
- **Form Input Loss:**
  - Kehilangan seluruh ketikan form panjang saat aplikasi terkena *process death* di background atau orientasi layar berubah.

---

### Kategori 5: Jaringan & Sinkronisasi / Ekspor-Impor Eksternal
- **Silent Failure / Infinite Loading:**
  - Pemanggilan *file picker*, *share sheet*, atau sinkronisasi eksternal tanpa timeout dan tanpa reset flag `isLoading` di blok `finally`, membuat indikator loading berputar selamanya jika dialog sistem dibatalkan.
- **Stale Data & Clock Skew:**
  - Perhitungan sisa hari perawatan (`dueDate.difference(DateTime.now())`) yang sensitif terhadap jam lokal berantakan atau tidak menormalisasi komponen jam-menit-detik (midnight normalization).
- **Security & Local Storage:**
  - Menyimpan data sensitif atau kredensial/PIN dalam teks biasa di `SharedPreferences` alih-alih `flutter_secure_storage`.

---

### Kategori 6: Penyimpanan & Database Lokal (Drift / SQLite)
- **Database Migration Crash:**
  - Menaikkan `schemaVersion` di Drift atau menambah/mengubah kolom tabel tanpa mendefinisikan `MigrationStrategy(onUpgrade: ...)` beserta pengujian migrasi antar-versi.
- **Restore / Backup Vulnerability & Partial Commit:**
  - Menimpa tabel database saat *restore* backup sebelum memvalidasi integritas JSON/skema secara utuh.
  - Membatalkan seluruh jadwal notifikasi lama *sebelum* transaksi `restore` database berhasil di-commit (jika transaksi DB gagal rollback, seluruh alarm pengingat pengguna lenyap permanen).
  - Solusi: Validasi penuh skema backup → jalankan penggantian data di dalam satu `db.transaction(...)` → baru sinkronkan ulang jadwal `flutter_local_notifications` setelah commit sukses.

---

### Kategori 7: Kompatibilitas OS, Izin & Resource
- **Background Restrictions & OEM Task Killers:**
  - Di perangkat MIUI, HyperOS, ColorOS, dan Funtouch OS, *swipe-to-kill* atau pembaruan aplikasi dapat menghapus jadwal alarm `flutter_local_notifications`.
  - Solusi: Rekonsiliasi/jadwalkan ulang pengingat aktif secara idempoten saat startup aplikasi (di luar jalur kritis render pertama) dan pastikan receiver boot (`ScheduledNotificationBootReceiver`) terdaftar benar di `AndroidManifest.xml`.
- **Permission Revocation & Silent Drop:**
  - Pada Android 13+ (API 33+) dan iOS, jika izin notifikasi ditolak/dicabut dari Pengaturan OS, pengingat jatuh tempo tidak pernah muncul tanpa error (*silent failure*).
  - Pada Android 14+ (API 34+), izin `SCHEDULE_EXACT_ALARM` dapat dicabut sewaktu-waktu; wajib fallback ke inexact/konfirmasi izin dengan memeriksa status permission dan menampilkan banner peringatan yang jelas di aplikasi.
- **Notification ID Collision & 32-bit Integer Overflow:**
  - `flutter_local_notifications` membutuhkan `int id` bertipe **32-bit signed integer** (`-2^31` s.d. `2^31 - 1`). Menggunakan `DateTime.now().millisecondsSinceEpoch` atau `uuid.hashCode` mentah tanpa pembatasan bit atau memakai ID yang sama untuk pengingat **Hari-H**, **H-3**, dan **Snooze** akan memicu crash platform atau saling menimpa jadwal notifikasi!
  - Solusi: Turunkan Notification ID deterministik dalam rentang 32-bit aman dengan ruang namespace terpisah per jenis pengingat.
- **Timezone Initialization:**
  - Memanggil `zonedSchedule` tanpa menginisialisasi `tz.initializeTimeZones()` dan zona waktu lokal perangkat yang akurat (termasuk saat pengguna berpindah zona waktu).

---

## 2. Klasifikasi Keparahan (Severity Matrix)

Setiap temuan audit harus diklasifikasikan ke dalam salah satu dari 3 tingkat keparahan:

| Tingkat | Kriteria Dampak | Tindakan Wajib |
| :--- | :--- | :--- |
| **TINGGI (Blocker)** | • Crash fatal / Red Screen of Death pada alur utama.<br>• Kerusakan/kehilangan data barang atau riwayat servis.<br>• Pengingat jatuh tempo perawatan gagal berbunyi, hilang, atau saling menimpa.<br>• Crash 32-bit Notification ID atau kegagalan migrasi skema Drift.<br>• Restore backup gagal di tengah jalan dan merusak database lokal. | **Harus diperbaiki sebelum rilis berikutnya.** Prioritas utama. |
| **SEDANG (Major Flaw)** | • Tombol simpan/servis dapat di-tap ganda memicu duplikasi catatan.<br>• Penggunaan `context` setelah `await` tanpa cek `mounted`.<br>• Controller/subscription tidak di-`dispose()` (memory leak).<br>• Stream/Future tanpa error state di UI (`AsyncError` diabaikan).<br>• Operasi file besar di UI Isolate yang memicu frame drop. | **Jadwalkan di sprint berjalan.** Perbaiki segera setelah item Tinggi selesai. |
| **RENDAH (Smell & Hygiene)** | • Package tak terpakai di `pubspec.yaml` atau lint warning.<br>• Rebuild widget berlebih yang belum dipecah dengan `const` / `.select()`.<br>• Normalisasi tanggal minor atau kerapian kode pendamping. | **Rapikan saat menyentuh area terkait.** |

---

## 3. Metodologi Eksekusi Perbaikan (Golden Rules)

Saat mengeksekusi perbaikan hasil audit, **WAJIB** mengikuti aturan kerja berikut:

### Rule 1: One-by-One Step Execution (Isolasi Fokus)
- **DILARANG KERAS** memperbaiki banyak temuan risiko sekaligus dalam satu patch besar.
- Kerjakan **1 per 1** issue secara terisolasi.
- Urutkan pengerjaan berdasarkan rasio dampak pengguna terhadap kompleksitas perbaikan (utamakan seluruh item **Tinggi** terlebih dahulu).

### Rule 2: Immediate Static Analysis & Unit/Widget Test Verification
- Segera setelah kode 1 issue diedit, jalankan analisis statis dan pengujian lokal:
  ```powershell
  flutter analyze && flutter test
  ```
- Pastikan **0 issues** pada `flutter analyze` dan seluruh unit/widget test lulus tanpa regresi.

### Rule 3: Immediate Atomic Commit
- Langsung lakukan commit tepat setelah 1 issue selesai diverifikasi.
- Gunakan format commit konvensional yang mencantumkan kode temuan:
  ```
  fix(<scope>): <ringkasan solusi dalam kata kerja imperatif> (<Kode-Temuan>)

  Contoh:
  fix(notification): isolate 32-bit notification IDs for due-date and snooze reminders (F7-1)
  fix(maintenance): wrap service completion and next-due update in atomic Drift transaction (F3-1)
  fix(backup): reschedule notifications only after restore transaction commits (F6-1)
  ```

### Rule 4: On-Device / Emulator Visual & Functional Verification
- Bangun APK debug dan uji langsung bila perangkat/emulator Android terhubung:
  ```powershell
  flutter build apk --debug
  adb install -r build\app\outputs\flutter-apk\app-debug.apk
  ```
- Buka aplikasi via `adb shell am start`, ambil tangkapan layar bukti (`screencap -p`), dan pantau `adb logcat` untuk memastikan tidak ada unhandled Dart/Flutter exception.

### Rule 5: Zero User Flow Regression
- Perbaikan teknis dan arsitektur tidak boleh merusak alur atau kenyamanan pengguna yang sudah berjalan baik, kecuali untuk memperbaiki bug nyata atau mencegah salah klik.

---

## 4. Pola Deteksi Cepat (Static Audit Grep Regex — Flutter)

Jalankan perintah pencarian berikut di terminal proyek untuk mengidentifikasi potensi risiko secara instan:

```powershell
# 1. Cari force-unwrap null (!), parsing angka/tanggal berisiko throw, atau .first/.single rawan StateError
Select-String -Path lib\**\*.dart -Pattern "\.parse\(|\.first\b|\.single\b"

# 2. Cari blok catch kosong (silent error swallowing)
Select-String -Path lib\**\*.dart -Pattern "catch\s*\([^)]*\)\s*\{\s*\}"

# 3. Cari pembuatan Controller/FocusNode/Subscription untuk diverifikasi dispose()-nya
Select-String -Path lib\**\*.dart -Pattern "TextEditingController|ScrollController|AnimationController|FocusNode|\.listen\("

# 4. Cari potensi penggunaan context lintas async gap
Select-String -Path lib\**\*.dart -Pattern "await\s+" -Context 0,4

# 5. Cari operasi File I/O sinkron di UI Isolate
Select-String -Path lib\**\*.dart -Pattern "Sync\("

# 6. Cari penjadwalan notifikasi & potensi bentrokan/overflow Notification ID
Select-String -Path lib\**\*.dart -Pattern "zonedSchedule|periodicallyShow|cancelAll|hashCode|millisecondsSinceEpoch"

# 7. Cari operasi tulis database Drift di luar transaction()
Select-String -Path lib\**\*.dart -Pattern "into\(|update\(|delete\(|schemaVersion|MigrationStrategy"
```

---

## 5. Format Standar Laporan Audit Risiko

Gunakan template Markdown di bawah ini saat menyusun laporan audit risiko untuk proyek **Rawat**:

```markdown
# Audit Risiko Aplikasi Rawat (Flutter)

Kode aplikasi Rawat diperiksa terhadap 7 kategori risiko kegagalan aplikasi mobile Flutter.
Branch: [nama-branch] · Commit: [hash] · Tanggal: [tanggal]
Cakupan: [jumlah file] file Dart di `lib/`, konfigurasi Android (`AndroidManifest.xml` / Gradle) & iOS (`Info.plist`)

## Ringkasan Eksekutif
Total [X] temuan di 7 kategori:
- [X] **Tinggi**: perbaiki sebelum rilis berikutnya (Blocker)
- [X] **Sedang**: jadwalkan di sprint dekat (Functional flaw)
- [X] **Rendah**: rapikan saat menyentuh area terkait (Hygiene/Smell)

## Status per Kategori Risiko
1. **Stabilitas Aplikasi & Crash**: [Ringkasan status: X Tinggi, X Sedang, X Rendah]
2. **Performa UI & Responsivitas**: [Ringkasan status]
3. **Konkurensi & Asynchronous**: [Ringkasan status]
4. **Siklus Hidup & Manajemen State**: [Ringkasan status]
5. **Jaringan & Sinkronisasi / Ekspor-Impor**: [Ringkasan status]
6. **Penyimpanan & Database Lokal (Drift)**: [Ringkasan status]
7. **Kompatibilitas OS, Izin & Resource**: [Ringkasan status]

## Urutan Tindakan yang Disarankan (Priority Action List)
1. [Kode] [Judul Tindakan] — Alasan & Rasio dampak/usaha
2. ...

## Detail Temuan per Item
### [Tingkat] [Kode Temuan]: [Judul Temuan]
- **File & Baris**: [nama_file.dart#LXX-LYY](file:///path/to/nama_file.dart#LXX-LYY)
- **Skenario Risiko**: Penjelasan runtut bagaimana bug/crash/kehilangan pengingat terjadi di tangan pengguna.
- **Akar Masalah (Root Cause)**: Mengapa kode saat ini rentan gagal.
- **Rekomendasi Perbaikan Teruji**: Potongan kode Dart/Flutter solusi dan mitigasi lengkap.
```
