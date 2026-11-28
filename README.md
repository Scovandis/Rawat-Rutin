# RawatRutin (`rawat`)

**RawatRutin** adalah aplikasi Flutter *offline-first* untuk mencatat, memantau kondisi (*health bar*), menjadwalkan pengingat bertahap, serta mengelola kebutuhan suku cadang (*spare part*) perawatan berkala barang pribadi maupun rumah tangga—baik berbasis rentang waktu (*time-based*) maupun pemakaian meter/odometer (*usage-based*).

---

## Daftar Isi

1. [Tech Stack Utama](#1-tech-stack-utama)
2. [Struktur Kerja & Arsitektur Folder](#2-struktur-kerja--arsitektur-folder)
3. [Prinsip Arsitektur & Aturan Ketergantungan](#3-prinsip-arsitektur--aturan-ketergantungan)
4. [Flow Aplikasi & Alur Data (Data Flow)](#4-flow-aplikasi--alur-data-data-flow)
5. [Skema Database Lokal (SQLite / Drift)](#5-skema-database-lokal-sqlite--drift)
6. [Alur Kerja Pengembangan (Development Workflow)](#6-alur-kerja-pengembangan-development-workflow)

---

## 1. Tech Stack Utama

| Komponen | Teknologi / Package | Peran dalam Project |
| :--- | :--- | :--- |
| **Framework & Bahasa** | Flutter & Dart (`^3.14.0`) | UI lintas platform dengan strict type-safety (`strict-casts`, `strict-inference`, `strict-raw-types`) |
| **State Management & DI** | `flutter_riverpod` (`^3.5.0`) | Unidirectional Data Flow (`AsyncNotifier`, `Notifier`, `FutureProvider`) & Dependency Injection |
| **Navigasi** | `go_router` (`^18.1.4`) | Navigasi deklaratif berbasis `StatefulShellRoute.indexedStack` |
| **Database Lokal** | `drift` & `drift_flutter` | Penyimpanan SQLite lokal dengan transaksi atomik & `PRAGMA foreign_keys = ON` |
| **Notifikasi Lokal** | `flutter_local_notifications` & `timezone` | Pengingat lokal terjadwal H-3 (persiapan) & Hari-H pukul 08:30 waktu lokal |
| **Immutability** | `equatable` (`^3.0.0`) | Value equality pada Entity dan UI State |
| **Lokalisasi (i18n)** | `flutter_localizations` & `intl` | Dukungan multi-bahasa Indonesia (`id` - template utama) & Inggris (`en`) |

---

## 2. Struktur Kerja & Arsitektur Folder

Project ini menerapkan **Feature-First Clean Architecture**, memisahkan infrastruktur lintas-fitur di `lib/core/` dan membagi modul bisnis secara mandiri di dalam `lib/features/`:

```text
Rawat/
├── .agents/
│   └── skills/                      # Standar kerja & SOP AI Agent (Arsitektur, Audit, PM, C-Suite, UI)
│       ├── audit-responsif-ui/      # SOP audit responsivitas layar kecil (320dp), font scale, & tablet
│       ├── audit-risiko-aplikasi/   # SOP audit 7 kategori kegagalan kritis (stabilitas, DB, alarm, state)
│       ├── designer/                # Standar desain UI/UX, aksesibilitas, dan kenyamanan visual
│       ├── flutter-senior/          # Standar Feature-First Clean Architecture & kualitas kode
│       ├── project-manager/         # SOP manajemen proyek, WBS, RICE, dan manajemen risiko
│       └── c-suite/, ceo/, cto/, cfo/ # Evaluasi produk, teknis, dan efisiensi biaya MVP
├── lib/
│   ├── main.dart                    # Entrypoint: inisialisasi DB/Service, rekonsiliasi alarm, ProviderScope
│   ├── core/                        # Modul inti lintas-fitur
│   │   ├── constants/               # AppEnv (flavor dev/staging/prod), spacing tokens, formatter tanggal/angka
│   │   ├── database/                # AppDatabase (skema SQLite, migrasi, foreign keys, initial seed data)
│   │   ├── error/                   # Sealed class Result<T> (Success/Error) & daftar Failure terstruktur
│   │   ├── l10n/                    # Ekstensi BuildContext (context.l10n) & konfigurasi delegasi bahasa
│   │   ├── providers/               # Kontrak DI lintas-fitur, clockProvider, sinyal revisi data, & preview fakes
│   │   ├── router/                  # Konfigurasi GoRouter & Bottom Navigation Shell 3 tab
│   │   ├── services/                # LocalNotificationServiceImpl & NoopReminderScheduler
│   │   ├── theme/                   # Palet warna & tema Material (Light & Dark)
│   │   └── widgets/                 # Komponen UI bersama (HealthProgressBar, StatusBadge, EmptyStateView)
│   ├── features/                    # Modul fitur bisnis terisolasi
│   │   ├── maintenance/             # Fitur utama: daftar perawatan, pencatatan selesai, meter, snooze, riwayat
│   │   │   ├── data/                # LocalDataSource, Models (DTO SQLite <-> Entity), RepositoryImpl
│   │   │   ├── domain/              # Entities (MaintenanceItem, MaintenanceLog, Template), Repo Contract, UseCases
│   │   │   └── presentation/        # DashboardNotifier, itemDetailProvider, Screens (Dashboard, Add/Edit, Detail), Widgets
│   │   ├── shopping/                # Fitur daftar belanja otomatis suku cadang / bahan habis pakai
│   │   │   ├── data/                # ShoppingRepositoryImpl (tabel shopping_checks)
│   │   │   ├── domain/              # ShoppingEntry & kontrak ShoppingRepository
│   │   │   └── presentation/        # ShoppingScreen & state checklist belanja
│   │   └── settings/                # Fitur cadangan data (Ekspor/Impor JSON) & pengaturan bahasa
│   │       ├── data/                # BackupRepositoryImpl (Isolate JSON, validasi skema, transaksi restore)
│   │       ├── domain/              # BackupSummary & kontrak BackupRepository
│   │       └── presentation/        # BackupScreen & pemilih bahasa (Sistem / ID / EN)
│   └── l10n/                        # Kamus ARB (app_id.arb, app_en.arb) & hasil generate AppLocalizations
├── test/                            # Unit test domain/usecase & widget test
├── analysis_options.yaml            # Konfigurasi strict analyzer & aturan linter
└── l10n.yaml                        # Konfigurasi generator lokalisasi Flutter
```

---

## 3. Prinsip Arsitektur & Aturan Ketergantungan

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

1. **Domain Layer Murni (*Pure Dart*)**:
   - Tidak bergantung pada plugin OS, Flutter UI, maupun SQLite.
   - Seluruh operasi bisnis menghasilkan tipe eksplisit `Result<T>` (`Success<T>` atau `Error<T>` dengan `Failure` spesifik) tanpa *silent catch*.
2. **Presentation Bebas Ketergantungan Data/`dart:io`**:
   - Kontrak `maintenanceRepositoryProvider`, `shoppingRepositoryProvider`, `backupRepositoryProvider`, dan `reminderSchedulerProvider` didefinisikan di `core/providers/domain_providers.dart` dan di-*override* pada `ProviderScope` di `lib/main.dart`.
   - Pola ini menjaga layar dan widget 100% kompatibel untuk diuji secara terisolasi pada *Widget Test* maupun *Flutter Widget Preview* menggunakan `preview_fakes.dart` dan `clockProvider`.
3. **Isolasi Lintas Fitur (*Cross-Feature Decoupling*)**:
   - Fitur `shopping` dan `settings` tidak mengimpor internal `presentation` milik fitur `maintenance` untuk sinkronisasi perubahan data.
   - Sinkronisasi reaktif antar-fitur dijembatani oleh penanda revisi ringan di level `core`:
     - `dataRevisionProvider`: di-*bump* setiap kali ada perubahan item, penyelesaian perawatan, update meter, undo, atau snooze agar tab Belanja & Backup ikut memperbarui tampilannya.
     - `backupRestoreRevisionProvider`: di-*bump* setelah proses impor JSON selesai agar `DashboardNotifier` memuat ulang seluruh data dari SQLite.

---

## 4. Flow Aplikasi & Alur Data (Data Flow)

### A. Alur Navigasi Aplikasi (`GoRouter`)

Aplikasi menggunakan `StatefulShellRoute.indexedStack` untuk menjaga state antar 3 tab utama, ditambah *root routes* untuk form dan detail:

- **Shell Utama (Bottom Navigation Bar)**:
  1. `/beranda` (`DashboardScreen`) — Ringkasan prioritas perawatan, filter cakupan (*Pribadi* / *Rumah*), filter kategori, aksi cepat selesai/meter/tunda.
  2. `/belanja` (`ShoppingScreen`) — Daftar suku cadang yang mendekati jadwal servis dilengkapi *badge* penghitung aktif di tab bar.
  3. `/backup` (`BackupScreen`) — Pengaturan bahasa aplikasi (Sistem / Indonesia / English) serta Ekspor & Impor cadangan JSON.
- **Root Routes (di atas Navigation Shell)**:
  - `/barang/baru` (`AddItemScreen`) — Tambah barang baru (dari *preset template* maupun manual).
  - `/barang/:id` (`ItemDetailScreen`) — Detail metrik kesehatan barang, spesifikasi teknis, dan riwayat pengerjaan (*maintenance logs*).
  - `/barang/:id/edit` (`AddItemScreen`) — Sunting konfigurasi barang yang sudah ada.

### B. Alur Inisialisasi & Rekonsiliasi Pengingat (`Startup Flow`)

1. Saat `main()` dijalankan, `AppDatabase`, repository, dan `LocalNotificationServiceImpl` diinisialisasi.
2. Secara *non-blocking* (`unawaited`), aplikasi memanggil `reconcileAll()` untuk mencocokkan seluruh item aktif dari SQLite dengan jadwal notifikasi sistem Android/iOS (ketahanan terhadap *reboot* perangkat maupun *OEM task killer*).
3. Setiap item memiliki ID notifikasi 32-bit deterministik berbasis hash **FNV-1a** (`deterministicBaseId`), dan bagi item berbasis waktu (`TriggerType.time`) dijadwalkan dua tahap pada pukul **08:30 waktu lokal**:
   - **H-3 Persiapan** (khusus siklus ≥ 5 hari): Pengingat menyiapkan suku cadang atau menghubungi teknisi.
   - **Hari-H Eksekusi**: Pengingat pengerjaan perawatan pada hari jatuh tempo (`effectiveDueDate`).

### C. Alur Perhitungan Kondisi (*Health Bar*) & Urutan Prioritas

- **Dua Jenis Pemicu (`TriggerType`)**:
  - `TriggerType.time`: Menghitung rasio sisa hari dari `lastCompletedAt` menuju `effectiveDueDate` (`rawNextDueDate` atau `snoozedUntil` jika ditunda).
  - `TriggerType.usage`: Menghitung rasio pemakaian `(currentMeter - lastCompletedMeter)` terhadap `intervalValue` menuju `targetMeter`.
- **Level Kondisi (`HealthLevel`)**:
  - `critical`: Sudah lewat jadwal (*overdue* / sisa unit `< 0`) atau kondisi `<= 20%`.
  - `soon`: Kondisi `<= 45%`.
  - `safe`: Kondisi `> 45%`.
- **Urutan Dashboard (`GetSortedDashboardItems`)**:
  1. Barang yang *overdue* ditempatkan paling atas.
  2. Diurutkan berdasarkan `healthRatio` terendah (paling mendesak).
  3. Jika rasio sama, diurutkan berdasarkan `remainingUnits` terkecil.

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
    Repo->>DB: Transaksi: Simpan MaintenanceLog (simpan snapshot lama) + Reset lastCompletedAt/Meter & hapus snooze
    DB-->>Repo: Sukses
    UC->>Notif: scheduleForItem(updatedItem)
    UC-->>Notifier: Success((updatedItem, newLog))
    Notifier->>Notifier: bump dataRevisionProvider & muat ulang state + tampilkan Toast Undo
    UI-->>User: Tampilkan konfirmasi & tombol "Urungkan (Undo)"
```

- **Fitur Undo Instan**: Setiap baris `maintenance_logs` menyimpan `previous_last_completed_at_ms` dan `previous_last_completed_meter`. Jika pengguna menekan *Undo*, transaksi memulihkan tanggal/meter sebelumnya dan menghapus log terkait.
- **Fitur Tunda (*Snooze*)**: Menunda jadwal jatuh tempo antara **1 s.d. 7 hari** ke depan melalui `SnoozeMaintenanceReminder` dan menjadwalkan ulang notifikasi lokal.

### E. Alur Otomatisasi Daftar Belanja (`Shopping Flow`)

Sebuah barang otomatis masuk ke Daftar Belanja (`needsSparePartPurchase`) apabila memiliki `sparePartName` tidak kosong **dan** memenuhi salah satu syarat berikut:
- Berbasis Waktu (`TriggerType.time`): Sudah *overdue* atau sisa waktu `<= 7 hari` (H-7) **dan** rasio kondisi `<= 45%` (mencegah barang bersiklus pendek `<= 7 hari` terus masuk daftar belanja saat kondisinya baru saja dirawat/aman).
- Berbasis Pemakaian (`TriggerType.usage`): Rasio kondisi `<= 25%` atau sudah *overdue*.

Status centang "sudah dibeli" disimpan secara persisten di tabel `shopping_checks` melalui `ShoppingRepositoryImpl`.

### F. Alur Cadangan & Pemulihan Data (`Backup & Restore JSON Flow`)

1. **Ekspor JSON**: Mengambil seluruh baris `maintenance_items`, `maintenance_logs`, dan `shopping_checks`, lalu mengenkode payload JSON berindentasi di *background isolate* (`Isolate.run`) agar UI tetap mulus 60/120fps.
2. **Impor / Restore JSON**:
   - Memvalidasi ukuran payload (maksimal **5 MB**), tag aplikasi (`RawatRutin`), dan kecocokan `schema_version == 1`.
   - Decoding JSON dijalankan di `Isolate.run`.
   - Seluruh item dan log divalidasi secara menyeluruh di memori terlebih dahulu sebelum menyentuh database.
   - Penghapusan data lama dan penyisipan data baru dieksekusi secara atomik di dalam satu blok `_db.transaction(...)` tanpa menghapus preferensi aplikasi perangkat (`app_settings`).
   - Rekonsiliasi ulang seluruh jadwal notifikasi (`reconcileAll`) dijalankan **hanya setelah** transaksi SQLite berhasil *commit*, diikuti pemanggilan `backupRestoreRevisionProvider.notifier.bump()`.

---

## 5. Skema Database Lokal (SQLite / Drift)

Database berada pada **`schemaVersion: 2`**, mengaktifkan `PRAGMA foreign_keys = ON` setiap kali koneksi dibuka, dan memiliki 4 tabel utama (beserta 5 item *seed data* awal saat instalasi baru):

1. **`maintenance_items`**: Menyimpan definisi barang, kategori (`vehicle`, `homeElectronics`, `hobby`, `personalHealth`), cakupan (`personal`, `household`), penanggung jawab (`assignee_name`), jenis pemicu (`time`, `usage`), interval siklus, catatan spesifikasi teknis (`tech_spec_note`), nama suku cadang (`spare_part_name`), serta cap waktu perawatan/snooze.
2. **`maintenance_logs`**: Menyimpan riwayat servis per barang (`FOREIGN KEY (item_id) REFERENCES maintenance_items(id) ON DELETE CASCADE`), pembacaan meter, catatan pengerjaan, serta snapshot nilai sebelumnya untuk kebutuhan *Undo*.
3. **`shopping_checks`**: Menyimpan status centang pembelian suku cadang (`item_id` & `is_purchased`).
4. **`app_settings`**: Menyimpan preferensi lokal aplikasi berbasis `key`-`value` (seperti kode bahasa pilihan `app_locale` yang bertahan antar-restart aplikasi).

---

## 6. Alur Kerja Pengembangan (Development Workflow)

### A. Menjalankan Aplikasi & Build Flavors

Project mendukung pemisahan *environment* (`dev`, `staging`, `prod`) melalui `AppEnv` yang secara otomatis memisahkan nama file database SQLite (`rawat_rutin_dev`, `rawat_rutin_staging`, `rawat_rutin`):

```bash
# 1. Unduh dependensi & generate file lokalisasi
flutter pub get
flutter gen-l10n

# 2. Jalankan pada mode Development (default)
flutter run

# 3. Jalankan pada mode Staging / Production
flutter run --dart-define=FLAVOR=staging
flutter run --dart-define=FLAVOR=prod --dart-define=APP_TITLE="RawatRutin"
```

### B. Alur Penambahan Teks & Lokalisasi (l10n)

1. Tambahkan kunci dan teks Bahasa Indonesia pada `lib/l10n/app_id.arb` (template utama).
2. Tambahkan terjemahan Bahasa Inggris yang setara pada `lib/l10n/app_en.arb`.
3. Jalankan `flutter gen-l10n` dan pastikan `lib/l10n/untranslated.json` tetap kosong (`{}`).
4. Gunakan teks di layer UI melalui ekstensi `context.l10n.<namaKey>`.

### C. Verifikasi Kualitas Kode & Pengujian (Satu Perintah)

Gunakan skrip satu pintu [verify.ps1](tool/verify.ps1) sebelum melakukan *commit* untuk menjalankan `flutter gen-l10n`, memeriksa kelengkapan terjemahan (`untranslated.json`), analisis statis ketat, dan seluruh *automated test* sekaligus:

```powershell
powershell -ExecutionPolicy Bypass -File .\tool\verify.ps1
```

Atau jalankan secara terpisah bila diperlukan:

```bash
# Analisis statis ketat (wajib 0 warning / 0 error)
flutter analyze

# Menjalankan seluruh pengujian domain & widget
flutter test
```

### D. Alur Kolaborasi, Prioritas Backlog, & 3 Jalur Eksekusi

Untuk menjaga kecepatan pengembangan (*Minimum Governance*), prioritas backlog menuju rilis, batasan *Out-of-Scope*, *Decision Log*, serta aturan pemilihan 3 jalur eksekusi (*Fast Track*, *Standard Track*, dan *Critical Track*) dicatat terpusat di **[docs/ROADMAP.md](docs/ROADMAP.md)**.

Ringkasan peran *AI Agent Skills* yang tersedia di `.agents/skills/`:

1. **Validasi Produk & Perencanaan** (`c-suite`, `ceo`, `cto`, `cfo`, `project-manager`): Menentukan skop fitur MVP, prioritas, serta kelayakan teknis tanpa *feature creep*.
2. **Perancangan UI/UX** (`designer`): Memastikan hierarki informasi bersih, nyaman dilihat, dan aksesibel.
3. **Implementasi Clean Architecture** (`flutter-senior`): Mengimplementasikan perubahan dari Domain → Data → Presentation dengan `Result<T>` eksplisit dan *strict typing*.
4. **Audit Risiko & Responsivitas** (`audit-risiko-aplikasi`, `audit-responsif-ui`): Memverifikasi ketahanan konkurensi (*multi-tap guard*, `mounted` check), keamanan transaksi DB, kepatuhan notifikasi, serta uji tampilan pada layar kecil (`320dp`), *font scaling* (`1.5x`), dan tablet.
5. **Commit Terstruktur**: Menggunakan konvensi *Conventional Commits* (`feat:`, `fix:`, `refactor:`, `docs:`, `chore:`) secara atomik setelah lolos `.\tool\verify.ps1`.
