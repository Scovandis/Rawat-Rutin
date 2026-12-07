<div align="center">
  <img src="docs/brand/rawat_icon_1024.png" alt="Logo RawatRutin" width="92" />
  <h1>RawatRutin (<code>rawat</code>)</h1>
  <p>
    <strong>Aplikasi Flutter <em>Offline-First</em> untuk Pencatatan, Pemantauan Kondisi (<em>Health Bar</em>), Pengingat Bertahap, dan Daftar Belanja Suku Cadang Perawatan Barang Pribadi &amp; Rumah Tangga.</strong>
  </p>
  <p>
    <img src="https://img.shields.io/badge/Flutter-Stable-02569B?logo=flutter&logoColor=white" alt="Flutter" />
    <img src="https://img.shields.io/badge/Dart-%5E3.14.0-0175C2?logo=dart&logoColor=white" alt="Dart ^3.14.0" />
    <img src="https://img.shields.io/badge/Architecture-Feature--First%20Clean-2E7D32" alt="Feature-First Clean Architecture" />
    <img src="https://img.shields.io/badge/State-Riverpod%203-00ACC1" alt="Riverpod 3" />
    <img src="https://img.shields.io/badge/Storage-SQLite%20%2F%20Drift-1565C0" alt="SQLite Drift" />
    <img src="https://img.shields.io/badge/i18n-ID%20%7C%20EN-6A1B9A" alt="Localization ID & EN" />
  </p>
</div>

---

## Ringkasan Produk

**RawatRutin** dirancang sebagai buku servis dan asisten perawatan berkala yang bekerja **100% lokal di perangkat** (tanpa akun, tanpa server, dan tetap instan dibuka di garasi atau ruang mesin tanpa koneksi internet).

Berbeda dengan aplikasi *to-do list* berjadwal kaku, RawatRutin menggunakan pendekatan:
- **Dual Trigger (*Time & Usage*):** Mendukung jadwal berbasis rentang hari (mis. Cuci AC tiap 90 hari) sekaligus berbasis pemakaian meter/odometer (mis. Ganti Oli Motor tiap 2.000 km atau Filter Air RO tiap 1.000 liter).
- **Visual *Health Bar* & Pengurutan Urgensi Otomatis:** Setiap barang memiliki indikator kesehatan `0%–100%` (`Kritis`, `Segera`, `Aman`) dan otomatis diurutkan dari kondisi paling mendesak.
- **Interval-Based Reset + 1-Tap Undo:** Menekan *Selesai Hari Ini* langsung me-reset siklus dari tanggal/meter aktual pengerjaan, menyimpan riwayat log, dan menyediakan bar *Undo* serta tambah catatan instan.
- **Daftar Belanja Otomatis:** Suku cadang yang mendekati jadwal servis (`H-7` untuk waktu atau `<= 25%` untuk meter) otomatis terkumpul di tab Belanja lengkap dengan catatan spesifikasi teknisnya.
- **Portabilitas Data Aman:** Ekspor & Impor cadangan JSON dijalankan pada *background isolate* dengan validasi skema sebelum menyentuh database lokal.

---

## Daftar Isi

1. [Tangkapan Layar Aplikasi (Screenshots)](#1-tangkapan-layar-aplikasi-screenshots)
2. [Alur Penggunaan Pengguna (User Flow)](#2-alur-penggunaan-pengguna-user-flow)
3. [Tech Stack & Sorotan Rekayasa](#3-tech-stack--sorotan-rekayasa)
4. [Struktur Kerja & Arsitektur Folder](#4-struktur-kerja--arsitektur-folder)
5. [Prinsip Arsitektur & Aturan Ketergantungan](#5-prinsip-arsitektur--aturan-ketergantungan)
6. [Flow Aplikasi & Alur Data Teknis](#6-flow-aplikasi--alur-data-teknis)
7. [Skema Database Lokal (SQLite / Drift)](#7-skema-database-lokal-sqlite--drift)
8. [Alur Kerja Pengembangan, Pengujian & Rilis](#8-alur-kerja-pengembangan-pengujian--rilis)

---

## 1. Tangkapan Layar Aplikasi (Screenshots)

### Tampilan Phone — Utama, Mode Rumah, Pencarian, & Mode Gelap

<table>
  <tr>
    <td align="center" width="25%">
      <img src="docs/screenshots/01_dashboard_personal.png" width="210" alt="Beranda Mode Pribadi" /><br />
      <strong>Beranda (Mode Pribadi)</strong><br />
      <sub>Urut urgensi otomatis, status meter &amp; waktu, chip filter status</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/02_dashboard_household.png" width="210" alt="Beranda Mode Rumah" /><br />
      <strong>Beranda (Mode Rumah)</strong><br />
      <sub>Pemisahan barang keluarga lengkap dengan badge penanggung jawab (PIC)</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/03_dashboard_search.png" width="210" alt="Mode Pencarian dan Filter" /><br />
      <strong>Pencarian &amp; Filter Cepat</strong><br />
      <sub>Pencarian nama/sparepart, menu kategori, dan filter status persisten</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/08_dashboard_dark.png" width="210" alt="Beranda Dark Mode" /><br />
      <strong>Mode Gelap (Dark Theme)</strong><br />
      <sub>Dukungan penuh tema Material 3 Terang &amp; Gelap adaptif</sub>
    </td>
  </tr>
</table>

### Alur Phone — Tambah Barang, Detail & Riwayat, Belanja Otomatis, & Pengaturan

<table>
  <tr>
    <td align="center" width="25%">
      <img src="docs/screenshots/04_add_item.png" width="210" alt="Tambah Barang dan Template" /><br />
      <strong>Tambah Barang + Template</strong><br />
      <sub>Isi otomatis 1-ketuk dari katalog template populer &amp; dual trigger</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/05_item_detail.png" width="210" alt="Detail Barang dan Riwayat" /><br />
      <strong>Detail, Snooze &amp; Riwayat</strong><br />
      <sub>Tunda 1/3 hari, spesifikasi teknis, &amp; riwayat catatan servis</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/06_shopping_list.png" width="210" alt="Daftar Belanja Sparepart Otomatis" /><br />
      <strong>Belanja Sparepart Otomatis</strong><br />
      <sub>Suku cadang H-7 / &le; 25% terkumpul otomatis lengkap dengan spek</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/07_settings_backup.png" width="210" alt="Pengaturan Bahasa Notifikasi dan Backup JSON" /><br />
      <strong>Pengaturan &amp; Backup JSON</strong><br />
      <sub>Ganti bahasa (ID/EN), uji notifikasi, &amp; ekspor/impor JSON</sub>
    </td>
  </tr>
</table>

### Tampilan Tablet (Layar Lebar & Landscape — `maxWidth: 760dp`)

<table>
  <tr>
    <td align="center" width="50%">
      <img src="docs/screenshots/09_tablet_dashboard.png" width="420" alt="Beranda Tablet Landscape" /><br />
      <strong>Beranda Tablet &amp; Landscape</strong><br />
      <sub>Header 1 baris penuh, menu kategori di awal, &amp; kartu proporsional terpusat (760dp)</sub>
    </td>
    <td align="center" width="50%">
      <img src="docs/screenshots/10_tablet_search.png" width="420" alt="Pencarian di Tablet dengan Keyboard Aktif" /><br />
      <strong>Pencarian + Keyboard Adaptif</strong><br />
      <sub>Baris brand &amp; FAB disembunyikan otomatis agar hasil kartu terlihat di atas keyboard</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <img src="docs/screenshots/11_tablet_detail.png" width="420" alt="Detail Barang di Tablet" /><br />
      <strong>Detail Barang &amp; Tunda Cepat</strong><br />
      <sub>Ringkasan kondisi, spesifikasi teknis, &amp; sticky CTA terpusat rapi di layar lebar</sub>
    </td>
    <td align="center" width="50%">
      <img src="docs/screenshots/12_tablet_shopping.png" width="420" alt="Daftar Belanja Sparepart di Tablet" /><br />
      <strong>Daftar Belanja Sparepart</strong><br />
      <sub>Kontainer terpusat bebas melar dengan badge tab sinkron otomatis</sub>
    </td>
  </tr>
</table>

<details>
  <summary><strong>Lihat Peta Visual Alur Layar Lengkap (UI Workflow Overview)</strong></summary>
  <br />
  <p align="center">
    <img src="docs/brand/rawat_app_workflow_mockup.png" alt="Peta Alur UI RawatRutin" width="100%" />
  </p>
</details>

---

## 2. Alur Penggunaan Pengguna (User Flow)

```mermaid
flowchart LR
    A["1. Daftarkan Barang<br/>(Pilih Template 1-Ketuk / Manual)"] --> B["2. Pantau Health Bar &amp; Terima Alarm<br/>(H-3 Persiapan &amp; Hari-H 08:30)"]
    B --> C["3. Siapkan Sparepart<br/>(Otomatis muncul di Tab Belanja)"]
    C --> D["4. Eksekusi &amp; Reset 1-Ketuk<br/>(Selesai Hari Ini + Catatan / Undo)"]
    D -->|Siklus baru dimulai 100% dari tanggal aktual| B
```

1. **Pendaftaran Cepat:** Pengguna memilih dari katalog template populer (*Cuci AC, Oli Motor, Filter RO, Akuarium, Vitamin, dll.*) atau mengisi form kustom untuk pemicu **Waktu (hari)** maupun **Angka (km/liter)** beserta spesifikasi teknis & nama suku cadang.
2. **Pemantauan & Pengingat:** Item berbasis waktu mendapat alarm lokal terjadwal pukul **08:30 waktu lokal** pada **H-3 persiapan** dan **Hari-H**. Item berbasis pemakaian diperbarui cepat via tombol odometer instan (`+100`, `+200`, `+500`).
3. **Persiapan Belanja:** Barang yang memasuki ambang batas jatuh tempo otomatis muncul di tab **Belanja** (ditandai *badge* jumlah aktif pada *Bottom Navigation Bar*) agar suku cadang siap sebelum teknisi/bengkel datang.
4. **Reset Aktual & Riwayat:** Menekan *Selesai Hari Ini* me-reset *Health Bar* ke `100%`, mengarsipkan riwayat log servis, dan membersihkan centang belanja siklus sebelumnya—dengan opsi *Undo* instan maupun *Snooze* (1–3 hari) jika sedang sibuk.

---

## 3. Tech Stack & Sorotan Rekayasa

| Komponen | Teknologi / Package | Peran & Standar Teknis |
| :--- | :--- | :--- |
| **Framework & Bahasa** | Flutter & Dart (`^3.14.0`) | Strict type-safety (`strict-casts`, `strict-inference`, `strict-raw-types`) |
| **State Management & DI** | `flutter_riverpod` (`^3.5.0`) | Unidirectional Data Flow (`AsyncNotifier`, `Notifier`, `FutureProvider`) & Override DI |
| **Navigasi** | `go_router` (`^18.1.4`) | Navigasi deklaratif berbasis `StatefulShellRoute.indexedStack` + *root routes* |
| **Database Lokal** | `drift` & `drift_flutter` | SQLite lokal (`schemaVersion: 2`), transaksi atomik & `PRAGMA foreign_keys = ON` |
| **Notifikasi Lokal** | `flutter_local_notifications` & `timezone` | Pengingat lokal H-3 & Hari-H pukul 08:30 dengan ID deterministik 32-bit & *queue lock* |
| **Immutability** | `equatable` (`^3.0.0`) | Value equality pada Entity, Model, dan State |
| **Lokalisasi (i18n)** | `flutter_localizations` & `intl` | Dukungan penuh multi-bahasa Indonesia (`id`) & Inggris (`en`) yang persisten |
| **CI & Quality Gate** | GitHub Actions & `tool/verify.ps1` | Otomatisasi `gen-l10n`, cek kamus kosong, `flutter analyze`, dan `flutter test` |

---

## 4. Struktur Kerja & Arsitektur Folder

Project menerapkan **Feature-First Clean Architecture**, memisahkan infrastruktur lintas-fitur di `lib/core/` dan modul bisnis mandiri di `lib/features/`:

```text
Rawat/
├── .agents/skills/                  # SOP & standar kerja tim/AI (Arsitektur, UI, QA, PM, Risiko)
├── .github/workflows/ci.yml         # Pipeline CI otomatis: gen-l10n, untranslated check, analyze, test
├── docs/
│   ├── brand/                       # Aset ikon resmi, brand guidelines, & peta workflow UI
│   ├── screenshots/                 # Galeri tangkapan layar aplikasi untuk dokumentasi & portofolio
│   ├── PRIVACY_POLICY.md            # Kebijakan privasi aplikasi 100% offline-first (ID & EN)
│   ├── RELEASE_CHECKLIST.md         # Panduan Gate 3 rilis Google Play Store (keystore, R8, rollout)
│   └── ROADMAP.md                   # Backlog terstruktur, jalur eksekusi 3-tier, & Decision Log
├── integration_test/
│   └── notification_alarm_e2e_test.dart # Pengujian E2E penjadwalan notifikasi pada perangkat nyata
├── lib/
│   ├── main.dart                    # Entrypoint: inisialisasi DB/Settings/Notifikasi, rekonsiliasi alarm, ProviderScope
│   ├── core/                        # Modul inti lintas-fitur
│   │   ├── constants/               # AppEnv (flavor dev/staging/prod), spacing tokens, RawatFormatters
│   │   ├── database/
│   │   │   ├── app_database.dart    # Skema SQLite v2, migrasi, foreign keys, & seed data per flavor
│   │   │   └── models/              # Shared SQLite DTOs (MaintenanceItemModel, MaintenanceLogModel)
│   │   ├── error/                   # Sealed Result<T> (Success/Error) & Failure/FailureCode terlokalisasi
│   │   ├── l10n/                    # Ekstensi BuildContext (context.l10n) & helper terjemahan
│   │   ├── providers/               # Kontrak DI, clockProvider, sinyal revisi data, & preview_fakes
│   │   ├── router/                  # GoRouter & Bottom Navigation Shell 3 tab
│   │   ├── services/                # LocalNotificationServiceImpl & NoopReminderScheduler
│   │   ├── theme/                   # Palet warna (app_colors.dart) & tema Light/Dark (app_theme.dart)
│   │   └── widgets/                 # Komponen bersama (RawatLogoMark, HealthProgressBar, StatusBadge, EmptyStateView)
│   ├── features/                    # Modul fitur bisnis terisolasi
│   │   ├── maintenance/             # Fitur perawatan: dashboard, filter/search, reset, meter, snooze, riwayat
│   │   │   ├── data/                # MaintenanceLocalDataSource & MaintenanceRepositoryImpl
│   │   │   ├── domain/              # Entities, ItemTemplateCatalog, MaintenanceRepository, UseCases
│   │   │   └── presentation/        # DashboardNotifier, itemDetailProvider, Screens & Widgets
│   │   ├── shopping/                # Fitur daftar belanja otomatis suku cadang / bahan habis pakai
│   │   │   ├── data/                # ShoppingRepositoryImpl (tabel shopping_checks)
│   │   │   ├── domain/              # ShoppingEntry & kontrak ShoppingRepository
│   │   │   └── presentation/        # ShoppingNotifier & ShoppingScreen
│   │   └── settings/                # Fitur preferensi bahasa, uji alarm, & backup/restore JSON
│   │       ├── data/                # BackupRepositoryImpl (Isolate & upgrader v1->v2) & SettingsRepositoryImpl
│   │       ├── domain/              # BackupSummary & kontrak SettingsRepository
│   │       └── presentation/        # BackupScreen & modal restore JSON
│   └── l10n/                        # Kamus ARB (app_id.arb, app_en.arb) & hasil generate AppLocalizations
├── test/
│   ├── core/                        # Pengujian formatter & utilitas inti
│   ├── data/                        # Pengujian SQLite in-memory (Backup/Restore JSON, Undo, Settings)
│   ├── domain/                      # Pengujian aturan bisnis, dual-trigger, & lokalisasi notifikasi/error
│   └── widget_test.dart             # Pengujian integrasi UI & audit responsif (320dp + 1.5x font, landscape, tablet)
├── tool/verify.ps1                  # Skrip verifikasi 1 perintah (gen-l10n -> l10n check -> analyze -> test)
├── analysis_options.yaml            # Konfigurasi strict analyzer & aturan linter
└── l10n.yaml                        # Konfigurasi generator lokalisasi Flutter
```

---

## 5. Prinsip Arsitektur & Aturan Ketergantungan

```mermaid
flowchart TD
    UI["Presentation Layer<br/>(Screens, Widgets, Riverpod Notifiers)"]
    CORE_PROV["Core Providers<br/>(domain_providers.dart)"]
    DOMAIN["Domain Layer (Pure Dart)<br/>(Entities, UseCases, Repository & Scheduler Interfaces)"]
    DATA["Data & Infrastructure Layer<br/>(Repositories Impl, Drift SQLite, Local Notifications)"]

    UI --> CORE_PROV
    UI --> DOMAIN
    CORE_PROV --> DOMAIN
    DATA -. "Implements Interfaces &<br/>Injected in main.dart" .-> DOMAIN
```

1. **Domain Layer Murni (*Pure Dart*):**
   - Bebas dari ketergantungan Flutter UI, plugin OS, maupun SQLite.
   - Seluruh operasi mengembalikan `Result<T>` (`Success<T>` / `Error<T>`) dengan `FailureCode` yang dipetakan secara konsisten ke pesan terlokalisasi (`id`/`en`) tanpa *silent catch*.
2. **Presentation Terisolasi dari Data/`dart:io`:**
   - Kontrak `maintenanceRepositoryProvider`, `shoppingRepositoryProvider`, `backupRepositoryProvider`, `settingsRepositoryProvider`, dan `reminderSchedulerProvider` didefinisikan di [domain_providers.dart](lib/core/providers/domain_providers.dart) lalu di-*override* pada `ProviderScope` di [main.dart](lib/main.dart).
   - Model DTO SQLite bersama ditempatkan di `lib/core/database/models/` agar `BackupRepositoryImpl` di fitur `settings` tidak melanggar isolasi dengan mengimpor folder internal fitur `maintenance`.
   - Seluruh layar dapat dirender langsung pada *Widget Test* maupun *Flutter Widget Preview* memakai [preview_fakes.dart](lib/core/providers/preview_fakes.dart) dan `clockProvider`.
3. **Sinkronisasi Reaktif Lintas Fitur:**
   - Fitur `shopping` dan `settings` tidak saling mengimpor internal `presentation` milik `maintenance`.
   - Perubahan data disinkronkan melalui sinyal integer ringan di `core`: `dataRevisionProvider` (memicu pembaruan tab Belanja & jumlah pengingat aktif) dan `backupRestoreRevisionProvider` (memuat ulang Dashboard setelah *restore* JSON).

---

## 6. Flow Aplikasi & Alur Data Teknis

### A. Alur Navigasi Aplikasi (`GoRouter`)

Menggunakan `StatefulShellRoute.indexedStack` di [app_router.dart](lib/core/router/app_router.dart) agar state guliran dan input tiap tab tetap terjaga:

- **Main Navigation Shell (Bottom Navigation Bar):**
  1. `/beranda` (`DashboardScreen`) — Header *scrollable*, toggle cakupan *Pribadi | Rumah*, pencarian *live* (menyembunyikan baris brand & FAB saat aktif agar ruang hasil tetap lega di atas keyboard), menu kategori, filter status (*Mendesak / Segera / Aman*), serta daftar kartu perawatan.
  2. `/belanja` (`ShoppingScreen`) — Daftar belanja suku cadang otomatis dilengkapi *badge* angka merah pada ikon keranjang tab bar.
  3. `/backup` (`BackupScreen` / Tab Pengaturan) — Pengaturan bahasa (*Sistem / ID / EN*), jumlah pengingat terjadwal & tes notifikasi (simulasi alarm 5 detik otomatis disembunyikan pada build `prod`), tips pengecualian baterai OEM, serta Ekspor/Impor JSON.
- **Root Routes (di atas Navigation Shell):**
  - `/barang/baru` (`AddItemScreen`) — Tambah barang baru lewat katalog template atau input manual.
  - `/barang/:id` (`ItemDetailScreen`) — Metrik kondisi detail, tombol *Snooze* (1 atau 3 hari), spesifikasi teknis, serta riwayat pengerjaan (*maintenance logs*) yang dapat disunting catatannya.
  - `/barang/:id/edit` (`AddItemScreen`) — Sunting konfigurasi barang yang sudah ada.

### B. Alur Inisialisasi & Rekonsiliasi Pengingat (`Startup & Alarm Flow`)

1. Saat `main()` berjalan, `AppDatabase` dan `SettingsRepositoryImpl` membaca preferensi bahasa tersimpan sebelum `runApp()` agar UI serta notifikasi langsung tampil dalam bahasa pilihan pengguna.
2. Secara *non-blocking* (`unawaited`), `reconcileAll()` pada [notification_service.dart](lib/core/services/notification_service.dart) mencocokkan seluruh item aktif dengan jadwal sistem Android/iOS (aman terhadap *reboot* via `RECEIVE_BOOT_COMPLETED` maupun *OEM task killer*).
3. Eksekusi `reconcileAll()` dilindungi *serial queue lock* (`_reconcileQueue`) agar tidak terjadi *race condition* ketika pengguna mengganti bahasa atau memulihkan backup berdekatan.
4. Setiap item memiliki ID notifikasi 32-bit deterministik berbasis hash **FNV-1a** (`deterministicBaseId`). Untuk item `TriggerType.time`, sistem menjadwalkan dua notifikasi terlokalisasi pada pukul **08:30 waktu lokal**:
   - **H-3 Persiapan** (khusus siklus `>= 5` hari): Pengingat menyiapkan suku cadang atau menghubungi teknisi.
   - **Hari-H Eksekusi:** Pengingat pengerjaan perawatan pada `effectiveDueDate`.

### C. Alur *Health Bar*, Filter Persisten & Pencarian In-Memory

- **Perhitungan Kondisi (`MaintenanceItem`):**
  - `TriggerType.time`: Rasio sisa hari dari `lastCompletedAt` menuju `effectiveDueDate` (`rawNextDueDate` atau `snoozedUntil` jika ditunda).
  - `TriggerType.usage`: Rasio sisa pemakaian `(currentMeter - lastCompletedMeter)` terhadap `intervalValue` menuju `targetMeter`.
- **Level Kondisi (`HealthLevel`):**
  - `critical`: Sudah lewat jadwal (*overdue*) atau rasio `<= 20%`.
  - `soon`: Rasio `<= 45%`.
  - `safe`: Rasio `> 45%`.
- **Efisiensi Query & Persistensi Filter:**
  - `DashboardNotifier` memuat seluruh item dari SQLite dalam satu query, menghitung jumlah per status (`statusCounts`), lalu menyaring berdasarkan cakupan, kategori, status, serta kata kunci pencarian (*nama barang* / *nama sparepart*) secara *in-memory* tanpa query ulang per ketikan.
  - Pilihan filter terakhir (`dashboard_scope`, `dashboard_category`, `dashboard_status`) disimpan otomatis ke tabel `app_settings`.

### D. Alur Penyelesaian Perawatan, Undo, Snooze & Update Meter

```mermaid
sequenceDiagram
    actor User as Pengguna
    participant UI as Dashboard / Detail Screen
    participant Notifier as DashboardNotifier
    participant UC as UseCase (Domain)
    participant Repo as MaintenanceRepositoryImpl
    participant DB as AppDatabase (SQLite)
    participant Notif as NotificationService

    User->>UI: Ketuk "Selesai Hari Ini"
    UI->>Notifier: completeItemToday(item, meter, note)
    Note over Notifier: Guard multi-tap via _inFlightItemIds
    Notifier->>UC: CompleteMaintenanceToday(...)
    UC->>Repo: completeToday(...)
    Repo->>DB: Transaksi: Simpan MaintenanceLog (snapshot lama) + Reset jadwal/meter & hapus snooze/shopping_checks
    DB-->>Repo: Sukses
    UC->>Notif: scheduleForItem(updatedItem)
    UC-->>Notifier: Success((updatedItem, newLog))
    Notifier->>Notifier: bump dataRevisionProvider & muat ulang state + Toast Undo (6 detik)
    UI-->>User: Tampilkan konfirmasi "+ Catatan" & "Urungkan (Undo)"
```

- **Undo Instan:** Setiap baris `maintenance_logs` menyimpan `previous_last_completed_at_ms` dan `previous_last_completed_meter`. Jika pengguna menekan *Urungkan*, `UndoMaintenanceCompletion` memulihkan kondisi sebelumnya, menghapus log terkait, dan menjadwalkan ulang notifikasi.
- **Tunda (*Snooze*):** `SnoozeMaintenanceReminder` menunda jatuh tempo antara **1 s.d. 7 hari** ke depan dan memperbarui alarm lokal.

### E. Alur Otomatisasi Daftar Belanja (`Shopping Flow`)

Sebuah barang otomatis masuk ke Daftar Belanja (`needsSparePartPurchase`) jika `sparePartName` terisi **dan** memenuhi:
- **Time-Based:** Sudah *overdue* **atau** sisa waktu `<= 7 hari` **dan** rasio kondisi `<= 45%` (mencegah barang bersiklus pendek `<= 7 hari` terus muncul di daftar belanja ketika baru saja dirawat).
- **Usage-Based:** Rasio kondisi `<= 25%` atau sudah *overdue*.

Status centang pembelian dikelola di tabel `shopping_checks` melalui `ShoppingRepositoryImpl` (dan direset otomatis ketika barang ditandai selesai dirawat).

### F. Alur Cadangan & Pemulihan Data (`Backup & Restore JSON Flow`)

1. **Ekspor JSON:** Mengambil isi `maintenance_items`, `maintenance_logs`, dan `shopping_checks`, lalu mengenkode JSON berindentasi (`schema_version: 2`) melalui `Isolate.run` di helper statis (bebas tangkapan pointer `FfiDatabase`).
2. **Impor / Restore JSON:**
   - Memvalidasi ukuran payload (maksimal **5 MB**), tag aplikasi (`RawatRutin`), dan rentang versi skema (`1..2`).
   - Jika payload berasal dari `schema_version: 1`, `BackupRepositoryImpl` menjalankan *schema upgrader* (`v1 -> v2`) secara otomatis sebelum pemrosesan.
   - Seluruh item dan log divalidasi penuh di memori terlebih dahulu sebelum membuka transaksi.
   - Penghapusan dan penyisipan ulang data dijalankan secara atomik dalam satu blok `_db.transaction(...)` tanpa menghapus preferensi di `app_settings`.
   - Rekonsiliasi notifikasi (`reconcileAll`) dijalankan **hanya setelah** transaksi berhasil *commit*, diikuti pemanggilan `backupRestoreRevisionProvider.notifier.bump()`.

---

## 7. Skema Database Lokal (SQLite / Drift)

Database berada pada **`schemaVersion: 2`**, mengaktifkan `PRAGMA foreign_keys = ON` di setiap pembukaan koneksi, dan memiliki 4 tabel utama:

1. **`maintenance_items`**: Definisi barang, kategori (`vehicle`, `homeElectronics`, `hobby`, `personalHealth`), cakupan (`personal`, `household`), penanggung jawab (`assignee_name`), jenis pemicu (`time`, `usage`), interval siklus, catatan spesifikasi teknis (`tech_spec_note`), nama suku cadang (`spare_part_name`), serta cap waktu perawatan/snooze.
2. **`maintenance_logs`**: Riwayat servis (`FOREIGN KEY (item_id) REFERENCES maintenance_items(id) ON DELETE CASCADE`), pembacaan meter, catatan pengerjaan, serta snapshot nilai sebelumnya untuk *Undo*.
3. **`shopping_checks`**: Status centang pembelian suku cadang (`item_id` & `is_purchased`).
4. **`app_settings`**: Penyimpanan preferensi lokal berbasis `key`-`value` (kode bahasa `app_locale` serta filter dashboard terakhir `dashboard_scope`, `dashboard_category`, `dashboard_status`).

> **Seed Data Berbasis Flavor:** Mode `dev` dan `staging` otomatis mengisi 5 barang contoh dan 1 riwayat awal saat instalasi baru untuk memudahkan pengujian visual; mode `prod` dimulai dengan database bersih.

---

## 8. Alur Kerja Pengembangan, Pengujian & Rilis

### A. Menjalankan Aplikasi & Build Flavors

Konfigurasi `AppEnv` dan Android Gradle Flavors memisahkan package ID, nama aplikasi, ikon, dan nama database SQLite (`rawat_rutin_dev`, `rawat_rutin_staging`, `rawat_rutin`):

```bash
# 1. Unduh dependensi & generate lokalisasi
flutter pub get
flutter gen-l10n

# 2. Jalankan mode Development (default, terpisah dengan seed 5 contoh)
flutter run --flavor dev --dart-define=FLAVOR=dev

# 3. Jalankan mode Staging / Production (database bersih)
flutter run --flavor staging --dart-define=FLAVOR=staging
flutter run --flavor prod --dart-define=FLAVOR=prod --dart-define=APP_TITLE="RawatRutin"
```

### B. Verifikasi Kualitas Satu Perintah (*Quality Gate*)

Sebelum melakukan *commit*, jalankan skrip [verify.ps1](tool/verify.ps1) yang menjalankan 4 pengecekan secara berurutan (juga dijalankan otomatis di [GitHub Actions CI](.github/workflows/ci.yml)):

```powershell
powershell -ExecutionPolicy Bypass -File .\tool\verify.ps1
```

Cakupan pemeriksaan:
1. `flutter gen-l10n` (regenerasi kode lokalisasi `id` & `en`).
2. Validasi `lib/l10n/untranslated.json` wajib kosong (`0 untranslated keys`).
3. `flutter analyze` dengan aturan ketat (`strict-casts`, `strict-inference`, `strict-raw-types`).
4. `flutter test` mencakup unit test domain/usecase/formatter, test SQLite *in-memory* (Backup/Restore, Undo, Settings), serta widget test audit responsivitas (`320x568` + font `1.5x`, landscape `640x320`, tablet `1024x768`, dan pergantian bahasa langsung).

### C. Dokumen Pendukung Proyek

- **[docs/ROADMAP.md](docs/ROADMAP.md)** — Backlog prioritas menuju rilis, *Tiered Workflow* (*Fast / Standard / Critical Track*), parkir ide *Out-of-Scope*, dan *Decision Log*.
- **[docs/RELEASE_CHECKLIST.md](docs/RELEASE_CHECKLIST.md)** — Panduan eksekusi Gate 3 rilis Google Play Store (*Upload Keystore*, AAB `--flavor prod`, R8/ProGuard, *Data Safety*, dan *Staged Rollout*).
- **[docs/PRIVACY_POLICY.md](docs/PRIVACY_POLICY.md)** — Kebijakan privasi bilingual untuk publikasi toko aplikasi.
