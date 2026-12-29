<div align="center">
  <img src="docs/brand/rawat_icon_1024.png" alt="Logo RawatRutin" width="92" />
  <h1>RawatRutin (<code>rawat</code>)</h1>
  <p>
    <strong>Aplikasi Flutter <em>Offline-First</em> untuk Android &amp; Windows Desktop: Pencatatan Servis, Pemantauan Kondisi (<em>Health Bar</em>), Pengingat Bertahap, Kartu Identitas Aset, Statistik Biaya, &amp; Daftar Belanja Suku Cadang.</strong>
  </p>
  <p>
    <img src="https://img.shields.io/badge/Flutter-Stable-02569B?logo=flutter&logoColor=white" alt="Flutter" />
    <img src="https://img.shields.io/badge/Platforms-Android%20%7C%20Windows%20Desktop-0D9488" alt="Platforms Android and Windows Desktop" />
    <img src="https://img.shields.io/badge/Dart-%5E3.14.0-0175C2?logo=dart&logoColor=white" alt="Dart ^3.14.0" />
    <img src="https://img.shields.io/badge/Architecture-Feature--First%20Clean-2E7D32" alt="Feature-First Clean Architecture" />
    <img src="https://img.shields.io/badge/State-Riverpod%203-00ACC1" alt="Riverpod 3" />
    <img src="https://img.shields.io/badge/Storage-SQLite%20%2F%20Drift%20v3-1565C0" alt="SQLite Drift v3" />
    <img src="https://img.shields.io/badge/i18n-ID%20%7C%20EN-6A1B9A" alt="Localization ID & EN" />
  </p>
</div>

---

## Ringkasan Produk

**RawatRutin** dirancang sebagai buku servis dan pengelola perawatan aset berkala yang bekerja **100% lokal di perangkat** (tanpa akun, tanpa server, dan tetap instan dibuka di garasi, bengkel, maupun meja kerja desktop tanpa koneksi internet).

Kemampuan inti lintas platform (**Android** & **Windows Desktop**):
- **Dual Trigger (*Time & Usage*):** Jadwal berbasis hari (mis. Cuci AC tiap 90 hari) sekaligus berbasis pemakaian meter/odometer (mis. Ganti Oli Motor tiap 2.000 km atau Filter Air RO tiap 1.000 liter).
- **Template Paket Perawatan & Saran Interval Lokal:** Tambah jadwal sekali centang dari katalog JSON lokal (`assets/templates/maintenance_packs.json`) maupun saran interval otomatis saat mengetik nama barang.
- **Kartu Identitas Aset & Pengingat Garansi:** Menyimpan merek/tipe, lokasi, foto aset, spesifikasi *key-value* kustom, salin spesifikasi 1-ketuk, dan pengingat otomatis **H-30 sebelum garansi berakhir**.
- **Statistik & Prakiraan Biaya:** Ringkasan biaya bulanan/tahunan, rasio kepatuhan jadwal, peringkat pengeluaran per aset, serta perkiraan biaya 30 hari ke depan.
- **Daftar Belanja Otomatis:** Suku cadang yang mendekati jadwal servis (`H-7` atau `<= 25%`) otomatis terkumpul di tab **Belanja**.
- **Tema Adaptif & Multi-Bahasa:** Mendukung pilihan tema **Ikuti Sistem / Terang / Gelap** (beserta sinkronisasi *title bar* DWM di Windows) dan bahasa **Indonesia / Inggris** yang tersimpan persisten.
- **Portabilitas Data & Laporan:** Ekspor/Impor cadangan lengkap **ZIP** (beserta foto lokal) atau **JSON** (*overwrite* / *merge*) di *background isolate*, serta ekspor buku riwayat **PDF** dan **CSV**.

---

## Daftar Isi

1. [Bukti Foto & Tangkapan Layar (Windows & Android)](#1-bukti-foto--tangkapan-layar-windows--android)
2. [Alur Penggunaan & Perbedaan Flow Platform](#2-alur-penggunaan--perbedaan-flow-platform)
3. [Tech Stack & Sorotan Rekayasa](#3-tech-stack--sorotan-rekayasa)
4. [Struktur Project Lengkap (Android, Windows, & Core)](#4-struktur-project-lengkap-android-windows--core)
5. [Prinsip Arsitektur & Aturan Ketergantungan](#5-prinsip-arsitektur--aturan-ketergantungan)
6. [Flow Aplikasi & Alur Data Teknis (Windows vs Android)](#6-flow-aplikasi--alur-data-teknis-windows-vs-android)
7. [Skema Database Lokal (SQLite / Drift v3)](#7-skema-database-lokal-sqlite--drift-v3)
8. [Build, Verifikasi, & Rilis (Windows & Android)](#8-build-verifikasi--rilis-windows--android)

---

## 1. Bukti Foto & Tangkapan Layar (Windows & Android)

### A. Bukti Tampilan Windows Desktop (`rawat.exe`)

<table>
  <tr>
    <td align="center" width="50%">
      <img src="docs/screenshots/13_windows_desktop_home.png" width="430" alt="Beranda RawatRutin di Windows Desktop 1366x768" /><br />
      <strong>Beranda Desktop (<code>1366×768</code>)</strong><br />
      <sub>Extended <code>NavigationRail</code> kiri, ikon desktop &amp; title bar DWM sinkron tema Terang, header &amp; daftar kartu sejajar <code>maxWidth: 760</code></sub>
    </td>
    <td align="center" width="50%">
      <img src="docs/screenshots/14_windows_desktop_stats.png" width="430" alt="Statistik Perawatan di Windows Desktop" /><br />
      <strong>Statistik &amp; Prakiraan Biaya</strong><br />
      <sub>3 kartu KPI rata tinggi (<code>IntrinsicHeight</code>), rasio kepatuhan jadwal, &amp; estimasi biaya 30 hari ke depan</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <img src="docs/screenshots/15_windows_desktop_settings.png" width="430" alt="Pengaturan Bahasa, Tema, & Notifikasi WinRT di Windows" /><br />
      <strong>Pengaturan Desktop &amp; Notifikasi WinRT</strong><br />
      <sub>Pilihan tema (Ikuti Sistem/Terang/Gelap), <strong>5 pengingat terjadwal aktif</strong> WinRT, tanpa tip baterai HP &amp; tanpa tombol Share duplikat</sub>
    </td>
    <td align="center" width="50%">
      <img src="docs/screenshots/16_windows_snap_640.png" width="430" alt="Tampilan Snap 50% Windows 640x720" /><br />
      <strong>Mode Snap 50% (<code>640×720</code>)</strong><br />
      <sub>Otomatis beralih ke <code>NavigationBar</code> bawah saat lebar <code>&lt; 840px</code> dengan batas minimum window <code>600×560</code></sub>
    </td>
  </tr>
</table>

### B. Bukti Tampilan Android — Phone, Panduan Fitur, & Widget Layar Utama

<table>
  <tr>
    <td align="center" width="25%">
      <img src="docs/screenshots/01_dashboard_personal.png" width="210" alt="Beranda Android Mode Pribadi" /><br />
      <strong>Beranda (Mode Pribadi)</strong><br />
      <sub>Urut urgensi otomatis, status meter &amp; waktu, chip filter status</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/02_dashboard_household.png" width="210" alt="Beranda Android Mode Rumah" /><br />
      <strong>Beranda (Mode Rumah)</strong><br />
      <sub>Pemisahan barang keluarga lengkap dengan badge penanggung jawab (PIC)</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/03_dashboard_search.png" width="210" alt="Mode Pencarian dan Filter Android" /><br />
      <strong>Pencarian &amp; Filter Cepat</strong><br />
      <sub>Pencarian nama/sparepart, menu kategori, dan filter status persisten</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/08_dashboard_dark.png" width="210" alt="Beranda Android Dark Mode" /><br />
      <strong>Mode Gelap (Dark Theme)</strong><br />
      <sub>Palet kontras WCAG 2.1 AA dengan latar struktur gelap <code>#121212</code></sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="25%">
      <img src="docs/screenshots/04_add_item.png" width="210" alt="Tambah Barang dan Template Android" /><br />
      <strong>Tambah Barang + Template</strong><br />
      <sub>Isi otomatis 1-ketuk dari katalog template populer &amp; dual trigger</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/05_item_detail.png" width="210" alt="Detail Barang dan Riwayat Android" /><br />
      <strong>Detail, Snooze &amp; Riwayat</strong><br />
      <sub>Tunda 1/3 hari, spesifikasi teknis, &amp; riwayat catatan servis</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/06_shopping_list.png" width="210" alt="Daftar Belanja Sparepart Otomatis Android" /><br />
      <strong>Belanja Sparepart Otomatis</strong><br />
      <sub>Suku cadang H-7 / &le; 25% terkumpul otomatis lengkap dengan spek</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/07_settings_backup.png" width="210" alt="Pengaturan Bahasa Notifikasi dan Backup Android" /><br />
      <strong>Pengaturan &amp; Backup</strong><br />
      <sub>Bahasa (ID/EN), uji alarm Android, tip baterai OEM, &amp; ekspor/impor</sub>
    </td>
  </tr>
</table>

<table>
  <tr>
    <td align="center" width="50%">
      <img src="docs/screenshots/17_android_showcase_tour.png" width="420" alt="ShowcaseView Panduan Fitur Baru di Tablet Android" /><br />
      <strong>Panduan Interaktif <code>ShowcaseView</code> (Tablet Android)</strong><br />
      <sub>Spotlight 4 langkah terlokalisasi untuk fitur Aset, Template, Statistik, &amp; Backup/Widget</sub>
    </td>
    <td align="center" width="50%">
      <img src="docs/screenshots/18_android_home_widget.png" width="240" alt="Home Screen Widget 2x2 dan 4x2 di Android" /><br />
      <strong>Widget Layar Utama Android (<code>2×2</code> &amp; <code>4×2</code>)</strong><br />
      <sub>Menampilkan tugas mendesak &amp; antrean check-off langsung dari home screen</sub>
    </td>
  </tr>
</table>

### C. Bukti Tampilan Tablet Android (Layar Lebar & Landscape — `maxWidth: 760dp`)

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

## 2. Alur Penggunaan & Perbedaan Flow Platform

```mermaid
flowchart LR
    A["1. Daftarkan Barang &amp; Aset<br/>(Template Paket JSON / Manual / Kartu Aset)"] --> B["2. Pantau Health Bar &amp; Alarm<br/>(Android AlarmManager / Windows WinRT Toast)"]
    B --> C["3. Siapkan Sparepart &amp; Statistik<br/>(Tab Belanja H-7/&le;25% &amp; Prakiraan Biaya)"]
    C --> D["4. Eksekusi &amp; Reset 1-Ketuk<br/>(Selesai Hari Ini + Catatan/Biaya + Undo)"]
    D -->|Siklus baru dihitung 100% dari tanggal aktual| B
```

### Matriks Perbandingan Flow Windows Desktop vs Android

| Area Flow | Android (Mobile & Tablet) | Windows Desktop (`.exe`) |
| :--- | :--- | :--- |
| **Navigasi Utama** | `NavigationBar` bawah pada Phone; `NavigationRail` otomatis pada Tablet lebar `>= 840dp` | `NavigationRail` kiri (`>= 840px` compact, `>= 1120px` extended); otomatis jadi `NavigationBar` saat Snap `< 840px` |
| **Kontrol Window & Keyboard** | *Back gesture* sistem, tap sentuh `>= 48dp`, keyboard lunak (`viewInsets`) | Batas ukuran minimum **`600×560` DIP** (DPI-aware), pintasan **`Ctrl+F`** (buka cari) & **`Esc`** (tutup cari), serta *tooltip* hover |
| **Notifikasi & Alarm** | `flutter_local_notifications` + `AlarmManager` + `RECEIVE_BOOT_COMPLETED` (tahan reboot & OEM) + tip baterai Samsung/Xiaomi | [`WindowsToastScheduler`](lib/core/services/windows_toast_scheduler.dart) via WinRT `ToastNotificationManager` & `ScheduledToastNotification` (HKCU AUMID `com.rawat.rawat.desktop`, tanpa ATL); tip baterai HP disembunyikan |
| **Sinkronisasi Tema** | `ThemeMode` (Sistem / Terang / Gelap) mengikuti tema sistem Android & *Material You* | `ThemeMode` menyinkronkan warna **title bar Win32** secara langsung lewat `DWMWA_USE_IMMERSIVE_DARK_MODE` |
| **Ekspor / Bagikan File** | *Save As* + *Share Sheet* (`ACTION_SEND` via MethodChannel `MainActivity.kt`) | *File Save / Open Dialog* (`file_selector_windows`); tombol duplikat *Bagikan ZIP/JSON* disembunyikan |
| **Foto Aset & Scan Struk** | Galeri, Kamera (`ImagePicker`), dan OCR nota on-device (`google_mlkit_text_recognition`) | Pilih gambar via Explorer (`ImageSource.gallery`); tombol kamera disembunyikan & Scan Struk memakai dialog tempel teks [`ReceiptParser`](lib/features/maintenance/domain/services/receipt_parser.dart) |
| **Home Screen Widget** | Widget native `2×2` (`RawatSmallWidgetProvider`) & `4×2` (`RawatMediumWidgetProvider`) dengan *check-off* ke app | Tidak berlaku di Windows; `WidgetSyncService` berjalan *no-op* aman |

---

## 3. Tech Stack & Sorotan Rekayasa

| Komponen | Teknologi / Package | Peran & Standar Teknis |
| :--- | :--- | :--- |
| **Framework & Bahasa** | Flutter & Dart (`^3.14.0`) | Strict type-safety (`strict-casts`, `strict-inference`, `strict-raw-types`) |
| **State Management & DI** | `flutter_riverpod` (`^3.5.0`) | Unidirectional Data Flow (`AsyncNotifier`, `Notifier`, `FutureProvider`) & Override DI |
| **Navigasi** | `go_router` (`^18.2.1`) | Navigasi deklaratif berbasis `StatefulShellRoute.indexedStack` + *root routes* |
| **Database Lokal** | `drift` & `drift_flutter` | SQLite lokal (`schemaVersion: 3`), transaksi atomik & `PRAGMA foreign_keys = ON` |
| **Notifikasi & Alarm** | `flutter_local_notifications` + WinRT Toast Bridge | Alarm H-3 & Hari-H pukul 08:30 + garansi H-30 dengan ID deterministik 32-bit FNV-1a |
| **Backup, Arsip & Laporan** | `archive`, `pdf`, `file_selector` | Cadangan ZIP+foto terisolasi path-traversal, ekspor buku servis PDF & CSV anti-injeksi |
| **Panduan Interaktif** | `showcaseview` (`^5.1.0`) | Tur 4 langkah terlokalisasi (`id`/`en`) dengan status persisten & tombol putar ulang |
| **OCR & Media (Android)** | `google_mlkit_text_recognition`, `image_picker` | Scan struk on-device (offline) dengan fallback parser teks manual di desktop |
| **CI & Quality Gate** | GitHub Actions & `tool/verify.ps1` | Otomatisasi `gen-l10n`, cek kamus kosong, `flutter analyze`, dan `flutter test` |

---

## 4. Struktur Project Lengkap (Android, Windows, & Core)

Project menerapkan **Feature-First Clean Architecture**, memisahkan runner native **Android** (`android/`), runner native **Windows** (`windows/`), infrastruktur lintas-fitur (`lib/core/`), dan modul bisnis mandiri (`lib/features/`):

```text
Rawat/
├── android/                         # Native Android Runner, Widgets, & Konfigurasi Gradle
│   └── app/src/main/
│       ├── AndroidManifest.xml      # Izin alarm eksak, BOOT_COMPLETED, & provider file
│       ├── kotlin/com/rawat/rawat/
│       │   ├── MainActivity.kt      # MethodChannel: share/save SAF, buka URL/email, sync widget
│       │   └── widget/              # Native AppWidget Android (SharedPreferences + RemoteViews)
│       │       ├── RawatSmallWidgetProvider.kt  # Widget ringkas 2x2
│       │       ├── RawatMediumWidgetProvider.kt # Widget daftar tugas + check-off 4x2
│       │       └── RawatWidgetStore.kt          # Penyimpanan snapshot & antrean aksi widget
│       └── res/                     # Ikon adaptif, layout XML widget 2x2 & 4x2, colors/strings
├── windows/                         # Native Windows Desktop Runner (Win32 + CMake)
│   ├── CMakeLists.txt               # Deteksi ATL otomatis (fallback no-ATL memakai WinRT PS)
│   └── runner/
│       ├── main.cpp                 # Entrypoint wWinMain dengan ukuran awal 1280x720
│       ├── win32_window.cpp/.h      # PerMonitorV2 DPI, WM_DPICHANGED, WM_GETMINMAXINFO (600x560), SetDarkMode
│       ├── flutter_window.cpp/.h    # MethodChannel com.rawat.rawat/window_theme (sync DWM title bar)
│       ├── runner.exe.manifest      # DPI Awareness PerMonitorV2 untuk Windows 10/11
│       ├── Runner.rc                # Metadata aplikasi & resource IDI_APP_ICON
│       └── resources/app_icon.ico   # Ikon multi-resolusi (16..256px) sama dengan Android
├── assets/
│   └── templates/
│       └── maintenance_packs.json   # Katalog preset paket perawatan siap pakai
├── lib/
│   ├── main.dart                    # Inisialisasi DB, locale, tema + title bar Windows, rekonsiliasi pengingat
│   ├── core/                        # Modul inti lintas-fitur
│   │   ├── constants/               # AppEnv (flavor dev/staging/prod), spacing tokens, RawatFormatters
│   │   ├── database/
│   │   │   ├── app_database.dart    # Skema SQLite v3, migrasi v1->v2->v3, foreign keys, & seed per flavor
│   │   │   └── models/              # DTO SQLite bersama (Item, Log, Asset)
│   │   ├── error/                   # Sealed Result<T> (Success/Error) & FailureCode terlokalisasi
│   │   ├── l10n/                    # Ekstensi BuildContext (context.l10n) & helper terjemahan
│   │   ├── providers/               # DI providers, AppLocaleNotifier, AppThemeModeNotifier, FeatureTourNotifier
│   │   ├── router/                  # GoRouter & _MainNavigationShell adaptif (NavigationBar <-> NavigationRail)
│   │   ├── services/                # NotificationService, WindowsToastScheduler (WinRT), FileTransfer, Media, OCR, WidgetSync, Support
│   │   ├── theme/                   # AppColors (60-30-10 WCAG 2.1 AA) & AppTheme (Light/Dark)
│   │   └── widgets/                 # RawatLogoMark, HealthProgressBar, StatusBadge, FeatureShowcaseTarget, EmptyStateView
│   ├── features/                    # Modul fitur bisnis terisolasi
│   │   ├── maintenance/             # Perawatan, Kartu Identitas Aset, Template Paket, & Scan Struk
│   │   ├── shopping/                # Daftar belanja otomatis suku cadang (tabel shopping_checks)
│   │   ├── statistics/              # Dashboard statistik biaya, kepatuhan, ranking aset, & forecast 30 hari
│   │   └── settings/                # Pengaturan bahasa, tema, uji pengingat, backup/restore ZIP/JSON, laporan PDF/CSV
│   └── l10n/                        # Kamus app_id.arb, app_en.arb, & hasil AppLocalizations
├── test/                            # Unit, SQLite in-memory, WindowsToastScheduler, & Widget Audit tests
├── integration_test/                # Pengujian E2E notifikasi pada perangkat Android nyata
├── docs/                            # Dokumentasi, aset brand, kebijakan privasi, checklist rilis, & screenshots
├── tool/verify.ps1                  # Quality Gate 1 perintah (gen-l10n -> l10n check -> analyze -> test)
├── .gitattributes                   # Konsistensi line-ending (LF default, CRLF untuk .ps1/.bat/.rc)
└── analysis_options.yaml            # Aturan strict analyzer & lint
```

---

## 5. Prinsip Arsitektur & Aturan Ketergantungan

```mermaid
flowchart TD
    UI["Presentation Layer<br/>(Screens, Widgets, Riverpod Notifiers)"]
    CORE_PROV["Core Providers<br/>(domain_providers.dart & feature_tour_provider.dart)"]
    DOMAIN["Domain Layer (Pure Dart)<br/>(Entities, UseCases, Repository & Service Interfaces)"]
    DATA["Data & Platform Layer<br/>(Drift SQLite, Android MethodChannel, WinRT Toast, File/Media)"]

    UI --> CORE_PROV
    UI --> DOMAIN
    CORE_PROV --> DOMAIN
    DATA -. "Implements Interfaces &<br/>Injected in main.dart" .-> DOMAIN
```

1. **Domain Layer Murni (*Pure Dart*):** Bebas dari ketergantungan Flutter UI, plugin OS, maupun SQLite. Semua operasi mengembalikan `Result<T>` (`Success<T>` / `Error<T>`) dengan `FailureCode` yang dipetakan ke pesan terlokalisasi tanpa *silent catch*.
2. **Presentation Terisolasi dari `dart:io` & Implementasi Platform:** Penyesuaian UI Windows vs Android di Presentation hanya memakai `kIsWeb` dan `defaultTargetPlatform` (`package:flutter/foundation.dart`), sedangkan seluruh interaksi OS didelegasikan lewat kontrak service di `lib/core/services/`.
3. **Sinkronisasi Reaktif Lintas Fitur:** Fitur `shopping`, `statistics`, dan `settings` berkomunikasi melalui sinyal `dataRevisionProvider` dan `backupRestoreRevisionProvider` di `core` tanpa saling mengimpor folder internal fitur lain.

---

## 6. Flow Aplikasi & Alur Data Teknis (Windows vs Android)

### A. Alur Navigasi Adaptif & Ergonomi Desktop (`GoRouter`)

Menggunakan `StatefulShellRoute.indexedStack` di [app_router.dart](lib/core/router/app_router.dart) dengan 4 tab utama (`/beranda`, `/belanja`, `/statistik`, `/backup`) serta root routes (`/barang/baru`, `/barang/template`, `/barang/:id`, `/aset`, `/aset/baru`, `/aset/:id`):

```mermaid
flowchart TD
    START["_MainNavigationShell (LayoutBuilder)"] --> CHECK{"Lebar Jendela >= 840px?"}
    CHECK -- "Tidak (Phone & Windows Snap 50%)" --> NAV_BAR["Bottom NavigationBar"]
    CHECK -- "Ya" --> EXT{"Lebar >= 1120px?"}
    EXT -- "Tidak (Tablet / Desktop Sempit)" --> RAIL_COMPACT["NavigationRail Kiri (Compact + Label)"]
    EXT -- "Ya (Laptop / Desktop FHD+)" --> RAIL_EXT["NavigationRail Kiri (Extended 184px)"]
```

- Pada Windows Desktop, [`Win32Window`](windows/runner/win32_window.cpp) membatasi ukuran minimum jendela **`600×560` DIP** melalui `WM_GETMINMAXINFO` (mengikuti DPI monitor) agar elemen Beranda dan tombol CTA tidak terpotong saat di-resize ekstrem.
- Di layar Beranda, `Ctrl+F` membuka kotak pencarian dan `Esc` menutupnya via [`_DashboardKeyScope`](lib/features/maintenance/presentation/screens/dashboard_screen.dart).

### B. Alur Inisialisasi Tema, Bahasa, & Rekonsiliasi Pengingat

```mermaid
flowchart LR
    BOOT["main() Startup"] --> READ_PREF["Baca app_locale & app_theme_mode<br/>dari SettingsRepositoryImpl (SQLite)"]
    READ_PREF --> SYNC_WIN{"Platform Windows?"}
    SYNC_WIN -- Ya --> DWM["Sinkron DWM Title Bar<br/>(setDarkTitleBar via MethodChannel)"]
    SYNC_WIN -- Tidak --> RUNAPP["runApp(ProviderScope)"]
    DWM --> RUNAPP
    RUNAPP --> RECONCILE["reconcileAll() Non-Blocking<br/>(Queue Lock + Hash ID FNV-1a)"]
    RECONCILE --> ANDROID_ALM["Android: AlarmManager<br/>(H-3, Hari-H 08:30, Garansi H-30)"]
    RECONCILE --> WIN_TOAST["Windows: WindowsToastScheduler<br/>(WinRT ScheduledToastNotification + AUMID)"]
```

1. **Android:** Menjadwalkan notifikasi melalui `flutter_local_notifications` + `AlarmManager` (`exactAllowWhileIdle`) agar tahan terhadap restart perangkat (`RECEIVE_BOOT_COMPLETED`).
2. **Windows Desktop:** Jika library `atlbase.h` tidak terpasang saat build CMake, [CMakeLists.txt](windows/CMakeLists.txt) otomatis melewati plugin native `flutter_local_notifications_windows` dan [NotificationService](lib/core/services/notification_service.dart) mendelegasikan seluruh jadwal H-3, Hari-H `08:30`, garansi H-30, notifikasi uji, dan simulasi alarm 5 detik ke [`WindowsToastScheduler`](lib/core/services/windows_toast_scheduler.dart) menggunakan WinRT `ToastNotificationManager` (`ScheduledToastNotification`, termasuk `scenario='alarm'`) dengan AUMID `com.rawat.rawat.desktop` di Registry `HKCU`.

### C. Alur Penyelesaian Perawatan, Undo, Widget Android, & Backup

```mermaid
sequenceDiagram
    actor User as Pengguna
    participant UI as Dashboard / Android Widget
    participant Notifier as DashboardNotifier
    participant Repo as MaintenanceRepositoryImpl
    participant DB as AppDatabase (SQLite v3)
    participant Notif as ReminderScheduler

    User->>UI: Ketuk "Selesai Hari Ini" (atau centang di Widget 4x2 Android)
    UI->>Notifier: completeItemToday(item, meter, note, costAmount)
    Notifier->>Repo: completeToday(...)
    Repo->>DB: Transaksi: Simpan MaintenanceLog (snapshot + biaya) + Reset jadwal/meter & hapus snooze/shopping_checks
    DB-->>Repo: Sukses
    Notifier->>Notif: scheduleForItem(updatedItem)
    Notifier->>Notifier: bump dataRevisionProvider & sinkron HomeWidgetSnapshot (Android)
    UI-->>User: Tampilkan konfirmasi "+ Catatan" & "Urungkan (Undo)" 6 detik
```

- **Backup & Laporan:** Ekspor/Impor ZIP (`BackupZipCodec`), JSON (`schema_version` v1–v3, mode *Overwrite* atau *Merge* dijalankan di *Isolate*), PDF, dan CSV memakai [`PlatformFileTransferService`](lib/core/services/file_transfer_service.dart) — lewat SAF/`ACTION_SEND` di Android dan pemilih file native (`file_selector_windows`) di Windows.

---

## 7. Skema Database Lokal (SQLite / Drift v3)

Database berada pada **`schemaVersion: 3`**, mengaktifkan `PRAGMA foreign_keys = ON` di setiap pembukaan koneksi, dan memiliki 5 tabel utama:

1. **`maintenance_items`**: Definisi barang, kategori, cakupan (`personal` / `household`), PIC (`assignee_name`), pemicu (`time` / `usage`), interval siklus, catatan spesifikasi, suku cadang, status snooze, dan relasi opsional `asset_id`.
2. **`maintenance_logs`**: Riwayat servis (`FOREIGN KEY (item_id) ... ON DELETE CASCADE`), pembacaan meter, catatan, nominal biaya (`cost_amount`), jatuh tempo saat selesai (`due_at_completion_ms`), status tunda (`was_snoozed`), serta snapshot nilai sebelumnya untuk *Undo*.
3. **`assets`**: Kartu identitas aset (nama, kategori, merek/model, lokasi penyimpanan, path foto aset, spesifikasi kustom JSON, tanggal & harga beli, penjual, nomor seri, tanggal habis garansi, dan foto struk).
4. **`shopping_checks`**: Status centang pembelian suku cadang (`item_id` & `is_purchased`).
5. **`app_settings`**: Preferensi lokal `key`-`value` (`app_locale`, `app_theme_mode`, filter dashboard terakhir, serta status selesainya `ShowcaseView` tur fitur).

> **Seed Data Berbasis Flavor:** Mode `dev` dan `staging` otomatis mengisi data contoh awal (`5` item & log contoh); mode `prod` dimulai dengan database bersih.

---

## 8. Build, Verifikasi, & Rilis (Windows & Android)

### A. Menjalankan & Build Aplikasi (Windows & Android)

```powershell
# 1. Unduh dependensi & generate lokalisasi
flutter pub get
flutter gen-l10n

# 2. Jalankan langsung di Windows Desktop (mode dev)
flutter run -d windows --dart-define=FLAVOR=dev

# 3. Build .exe Release Windows Desktop (dev atau prod)
flutter build windows --release --dart-define=FLAVOR=dev
flutter build windows --release --dart-define=FLAVOR=prod --dart-define=APP_TITLE="RawatRutin"

# 4. Jalankan & Build Android (APK / Play Store .aab)
flutter run --flavor dev --dart-define=FLAVOR=dev
flutter build appbundle --flavor prod --release --dart-define=FLAVOR=prod --dart-define=APP_TITLE="RawatRutin"
```

### B. Verifikasi Kualitas Satu Perintah (*Quality Gate*)

Sebelum melakukan *commit*, jalankan skrip [verify.ps1](tool/verify.ps1) yang menjalankan 4 pengecekan secara berurutan (juga berjalan otomatis di [GitHub Actions CI](.github/workflows/ci.yml)):

```powershell
powershell -ExecutionPolicy Bypass -File .\tool\verify.ps1
```

Cakupan pemeriksaan:
1. `flutter gen-l10n` (regenerasi kode lokalisasi `id` & `en`).
2. Validasi `lib/l10n/untranslated.json` wajib kosong (`0 untranslated keys`).
3. `flutter analyze` dengan aturan ketat (`strict-casts`, `strict-inference`, `strict-raw-types`).
4. `flutter test` mencakup unit test domain/formatter/WinRT scheduler, test SQLite *in-memory* (Backup/Restore ZIP/JSON, Undo, Settings), serta widget test audit responsivitas (`320×568` + font `1.5x`, landscape `640×320`, tablet `1024×768`, navigasi desktop `NavigationRail`, tema & pintasan keyboard).

### C. Dokumen Pendukung Proyek

- **[docs/ROADMAP.md](docs/ROADMAP.md)** — Backlog prioritas menuju rilis, *Tiered Workflow*, & *Decision Log*.
- **[docs/RELEASE_CHECKLIST.md](docs/RELEASE_CHECKLIST.md)** — Panduan eksekusi Gate 3 rilis Google Play Store (*Upload Keystore*, AAB `--flavor prod`, R8/ProGuard, *Data Safety*, & *Staged Rollout*).
- **[docs/PRIVACY_POLICY.md](docs/PRIVACY_POLICY.md)** — Kebijakan privasi bilingual untuk publikasi toko aplikasi.
