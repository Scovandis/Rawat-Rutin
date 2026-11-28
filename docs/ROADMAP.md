# RawatRutin — Roadmap, Backlog & Decision Log

Dokumen ini menjadi *Single Source of Truth* ringan untuk memandu prioritas pengembangan, menjaga fokus skop MVP (*anti-scope creep*), menentukan jalur eksekusi, serta mencatat keputusan arsitektur/produk yang sudah dikunci.

> Untuk detail struktur folder, skema database, dan alur data saat ini, lihat [README.md](../README.md).

---

## 1. Alur Eksekusi 3 Jalur (*Tiered Workflow*)

Agar proses kerja tetap cepat tanpa birokrasi berlebih (*Minimum Governance*), pilih jalur sesuai tingkat risiko perubahan:

| Jalur | Kriteria Perubahan | Alur Kerja & Skills | Syarat Selesai (*DoD*) |
| :--- | :--- | :--- | :--- |
| **1. Fast Track** | *Bugfix* kecil, perbaikan teks/kamus ARB, penyesuaian warna/spacing minor (< 2 jam) | Langsung eksekusi (`/flutter-senior`) | Lolos `.\tool\verify.ps1` + *atomic commit* |
| **2. Standard Track** | Fitur baru, komponen/layar UI baru, perubahan alur interaksi pengguna | Spesifikasi & *Acceptance Criteria* singkat (`/project-manager`) → `/designer` + `/flutter-senior` → `/audit-responsif-ui` | Lolos `.\tool\verify.ps1` + aman di layar `320dp` & *font scale* `1.5x` |
| **3. Critical Track** | Perubahan skema SQLite, Backup/Restore JSON, penjadwalan notifikasi/alarm OS, atau persiapan rilis produksi | Evaluasi teknis (`/cto`) + implementasi → `/audit-risiko-aplikasi` + uji skenario *rollback*/data korup | Lolos `.\tool\verify.ps1` + *automated DB/regression test* hijau |

---

## 2. Backlog Aktif Menuju Rilis Publik v1.0 (*In-Scope*)

| ID | Prioritas | Item Pekerjaan | Jalur | Acceptance Criteria (Bukti Selesai) | Status |
| :--- | :---: | :--- | :---: | :--- | :---: |
| **BL-01** | **P2** | **Automated Test Data Layer (SQLite In-Memory)** | Critical | - Test ekspor → impor JSON memulihkan `items`, `logs`, dan `shopping_checks` 100% identik tanpa menghapus `app_settings`.<br/>- Impor JSON rusak/tidak valid gagal dengan aman tanpa menghapus data lama di DB.<br/>- Skenario `completeToday` lalu `undoCompletion` mengembalikan tanggal & meter sebelumnya secara akurat (`test/data/sqlite_repositories_test.dart`). | `Done` |
| **BL-02** | **P3** | **Pemisahan Seed Data `dev` vs `prod`** | Critical | - Instalasi baru pada `--dart-define=FLAVOR=prod` dimulai dengan database bersih (atau pilihan muat contoh secara eksplisit).<br/>- Mode `dev` tetap memuat 5 data contoh otomatis untuk mempermudah pengujian UI. | `Backlog` |
| **BL-03** | **P3** | **Persistensi Pilihan Bahasa & Lokalisasi Notifikasi** | Standard | - Pilihan bahasa (`Sistem` / `id` / `en`) tetap tersimpan di tabel `app_settings` saat aplikasi ditutup dan dibuka kembali.<br/>- Judul & isi notifikasi H-3 serta Hari-H mengikuti bahasa aktif aplikasi. | `Done` |
| **BL-04** | **P3** | **Pipeline CI Otomatis (GitHub Actions)** | Fast | - Workflow `.github/workflows/ci.yml` otomatis menjalankan `gen-l10n`, cek `untranslated.json`, `flutter analyze`, dan `flutter test` di setiap *push*/*PR*. | `Backlog` |
| **BL-05** | **P4** | **Mekanisme Migrasi Skema Backup JSON (`v1` → `v2`)** | Critical | - Tersedia pola *schema upgrader* di `BackupRepositoryImpl` sebelum ada penambahan tabel/kolom baru pada versi mendatang. | `Backlog` |

---

## 3. Parkir Ide / *Out-of-Scope* MVP v1.0

Fitur di bawah ini **sengaja ditunda** hingga MVP v1.0 tervalidasi pengguna nyata untuk menjaga kecepatan rilis dan menekan kompleksitas/biaya operasional:

- **Cloud Sync & Autentikasi Akun Multi-Perangkat:** Membutuhkan biaya server berkelanjutan, manajemen konflik sinkronisasi offline-online, dan kebijakan privasi akun. Saat ini cukup dijembatani fitur Ekspor/Impor JSON.
- **Lampiran Foto Struk/Barang di Database Lokal:** Berisiko membengkakkan ukuran file cadangan di atas batas aman 5 MB; perlu desain penyimpanan terpisah bila dibutuhkan di Fase 2.
- **Integrasi Marketplace / Belanja Suku Cadang Otomatis:** Di luar fokus inti pencatatan perawatan rutin pada tahap awal.

---

## 4. Decision Log (Keputusan Produk & Arsitektur)

| ID | Tanggal | Topik | Keputusan Final | Alasan & Dampak |
| :--- | :--- | :--- | :--- | :--- |
| **DEC-001** | 2026-11 | Penyimpanan Data MVP | **100% Offline-First (SQLite via Drift)** tanpa backend cloud. | Biaya operasional server Rp 0, cepat diakses tanpa sinyal, dan privasi data rumah tangga terjaga penuh. |
| **DEC-002** | 2026-11 | Isolasi Layer UI | Presentation Layer dilarang mengimpor `dart:io`, `dart:ffi`, atau implementasi Data Layer secara langsung; wajib melalui override DI di `domain_providers.dart`. | Memastikan seluruh layar/widget mudah diuji pada *Widget Test* dan *Flutter Widget Preview* dengan data *fake* deterministik. |
| **DEC-003** | 2026-11 | Reaktivitas Antar-Tab | Menggunakan sinyal integer ringan (`dataRevisionProvider` & `backupRestoreRevisionProvider`) di `core/providers/`. | Menjaga isolasi antar-fitur (`maintenance`, `shopping`, `settings`) tanpa saling mengimpor *notifier* internal fitur lain. |
| **DEC-004** | 2026-11 | Keamanan Backup & Alarm | Serialisasi JSON dijalankan via `Isolate.run` (batas 5 MB), validasi penuh di memori sebelum transaksi DB, dan `reconcileAll` notifikasi hanya setelah transaksi *commit*. | Mencegah *frame drop* (jank) di UI thread, mencegah korupsi data separuh jalan, dan menjaga sinkronisasi alarm sistem. |
| **DEC-005** | 2026-11 | Tata Kelola Pengembangan | Menerapkan skrip verifikasi satu pintu `tool/verify.ps1` dan pembagian 3 jalur kerja (*Fast*, *Standard*, *Critical*). | Memangkas langkah manual berulang sebelum *commit* sekaligus menjaga kualitas tinggi pada area berisiko data. |
