# Kebijakan Privasi — RawatRutin

**Berlaku sejak:** 27 Desember 2026 · Aplikasi Android `com.rawat.rawat`  
**Versi Web (GitHub Pages):** https://scovandis.github.io/Rawat-Rutin-Privacy-policy/ (repo khusus [Rawat-Rutin-Privacy-policy](https://github.com/Scovandis/Rawat-Rutin-Privacy-policy), mendukung `?lang=id` & `?lang=en`)

**RawatRutin** adalah aplikasi pengingat dan buku servis berkala untuk barang pribadi dan rumah tangga yang bekerja **offline-first** langsung di perangkat pengguna.

## 1. Data yang Dikumpulkan
RawatRutin **tidak mengumpulkan, menjual, atau membagikan data perawatan pribadi maupun foto Anda** ke server pengembang maupun pihak ketiga, dan tidak memiliki akun login maupun SDK iklan atau Google Analytics.

Khusus pada aplikasi Android, RawatRutin menggunakan **Firebase Crashlytics** (aktif secara default, dapat dimatikan kapan saja melalui menu *Pengaturan -> Laporan Crash Otomatis*) hanya untuk mengirim laporan teknis jika aplikasi mengalami *crash* atau error tak tertangani (stack trace error, versi aplikasi, flavor, versi OS, dan model perangkat — **tanpa** jadwal perawatan, catatan servis, kartu aset, maupun foto Anda).

## 2. Penyimpanan Lokal, Foto, OCR On-Device, Cadangan & Masukan
- Seluruh data barang, kartu identitas aset (spesifikasi & garansi), riwayat servis, biaya, daftar belanja, serta preferensi bahasa disimpan **secara lokal** di database SQLite internal perangkat Anda.
- **Foto Aset & Foto Struk** yang Anda pilih melalui kamera sistem atau Pemilih Foto Android disalin ke penyimpanan internal privat (`rawat_photos/`), dan dihapus otomatis bila Anda mengganti foto atau menghapus aset yang tidak lagi merujuk foto tersebut.
- **Scan Struk (Google ML Kit Text Recognition)** memproses gambar struk **secara on-device** di perangkat untuk mengekstrak nominal, tanggal, dan nama toko tanpa mengunggah foto/teks ke server RawatRutin.
- **Widget Layar Utama (2x2 & 4x2)** menyimpan ringkasan jadwal jatuh tempo di `SharedPreferences` lokal perangkat.
- Fitur **Ekspor & Pulihkan Cadangan (`.json` / `.zip` termasuk foto)** serta **Ekspor Laporan (`.pdf` / `.csv`)** membuat salinan cadangan tidak terenkripsi ke papan klip, pemilih berkas sistem (Storage Access Framework), atau dialog berbagi Android (`FileProvider`) hanya ketika Anda menekan tombol ekspor/pulihkan secara sadar.
- Menu **Masukan & Saran** membuka aplikasi email pilihan Anda dengan draf pesan berisi info perangkat (versi aplikasi, versi Android, model perangkat, bahasa) yang baru terkirim bila Anda menekan kirim dan dapat diedit atau dihapus terlebih dahulu.

## 3. Izin & Akses Perangkat yang Digunakan
- **Notifikasi (`POST_NOTIFICATIONS`) & Getar (`VIBRATE`)**: Untuk menampilkan pengingat lokal perawatan H-3, Hari-H pukul 08:30, serta pengingat H-30 masa garansi berakhir.
- **Mulai Ulang Perangkat (`RECEIVE_BOOT_COMPLETED`)**: Untuk menjadwalkan ulang pengingat lokal setelah ponsel di-restart atau aplikasi diperbarui.
- **Kamera / Pemilih Foto Sistem & Pemilih Berkas Sistem**: Hanya aktif atas tindakan sadar pengguna saat melampirkan foto, memindai struk, atau mengekspor/memulihkan cadangan.
- **Akses Jaringan (`INTERNET`, `ACCESS_NETWORK_STATE`)**: Digunakan oleh Firebase Crashlytics (jika aktif di Pengaturan Android) untuk mengirim laporan teknis error aplikasi serta modul bawaan Google Play Services / ML Kit, dan tidak digunakan RawatRutin untuk mengunggah catatan maupun foto pengguna.

## 4. Penghapusan Data
Karena seluruh data dan foto berada di perangkat Anda, menghapus item/foto di aplikasi, membersihkan data aplikasi (*Clear Data*), atau menghapus instalasi aplikasi akan menghapus seluruh data secara permanen kecuali Anda menyimpan salinan cadangan terlebih dahulu.

## 5. Kontak Pengembang
Jika ada pertanyaan terkait privasi atau dukungan aplikasi, silakan hubungi pengembang melalui email [hwaheedxy354@gmail.com](mailto:hwaheedxy354@gmail.com) atau repositori resmi RawatRutin di GitHub (`Scovandis/Rawat-Rutin`).

---

# Privacy Policy — RawatRutin (English)

**Effective:** December 27, 2026 · Android app `com.rawat.rawat`

**RawatRutin** operates **offline-first** directly on your device:
- **Zero Developer Record Collection & Optional Crash Diagnostics:** We do not collect, transmit, store, or share personal maintenance records or photos on external servers, and no account login, ad SDKs, or Google Analytics are included. On Android, **Firebase Crashlytics** is enabled by default solely to send technical crash diagnostics (stack traces, app version, OS version, and device model — never schedules, notes, or photos) and can be disabled anytime in *Settings -> Automatic Crash Reports*.
- **On-Device Storage & Photos:** All maintenance items, asset specifications & warranty info, service logs, shopping checks, widget snapshots (`SharedPreferences`), and language settings reside locally on your device. Attached asset/receipt photos are stored in private app storage (`rawat_photos/`) and cleaned up automatically when replaced or deleted.
- **On-Device Receipt OCR:** Receipt scanning via Google ML Kit Text Recognition processes receipt images locally on your device to extract totals, dates, and merchant names without sending receipt images to RawatRutin servers.
- **Backup, Export & Feedback:** Unencrypted JSON/ZIP backups and PDF/CSV exports run strictly on explicit user action via Android Storage Access Framework, clipboard, or `FileProvider` share sheet. Tapping Feedback opens your email app with a draft containing device metadata (app version, Android version, device model, language) that you can edit or clear before sending.
- **Device Permissions:** `POST_NOTIFICATIONS`, `VIBRATE`, and `RECEIVE_BOOT_COMPLETED` deliver and reschedule local maintenance and 30-day warranty reminders. Android's camera intent, Photo Picker, and system file picker run only on user tap. `INTERNET` and `ACCESS_NETWORK_STATE` are used by Firebase Crashlytics (when enabled in Settings) for technical crash reporting and by bundled Google Play Services / ML Kit, and are never used by RawatRutin to upload personal records or photos.
- **Contact:** [hwaheedxy354@gmail.com](mailto:hwaheedxy354@gmail.com) · [github.com/Scovandis/Rawat-Rutin](https://github.com/Scovandis/Rawat-Rutin)
