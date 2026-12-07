# Kebijakan Privasi — RawatRutin

**Berlaku sejak:** 7 Desember 2026 · Aplikasi Android `com.rawat.rawat`  
**Versi Web (GitHub Pages):** https://scovandis.github.io/Rawat-Rutin-Privacy-policy/ (repo khusus [Rawat-Rutin-Privacy-policy](https://github.com/Scovandis/Rawat-Rutin-Privacy-policy), mendukung `?lang=id` & `?lang=en`)

**RawatRutin** adalah aplikasi pengingat perawatan barang pribadi dan rumah tangga yang bekerja **100% secara luring (*offline-first*)** di perangkat pengguna.

## 1. Data yang Dikumpulkan
RawatRutin **tidak mengumpulkan, mengirim, menjual, atau membagikan data pribadi apa pun** ke server pengembang maupun pihak ketiga. Tidak ada proses registrasi akun, pelacak iklan (*ad SDK*), Firebase Analytics/Crashlytics, ataupun analitik perilaku tersembunyi.

## 2. Penyimpanan Lokal, Cadangan (*Backup*) & Masukan
- Seluruh data barang, riwayat servis, daftar belanja, serta preferensi bahasa disimpan **secara lokal** di database SQLite internal perangkat Anda.
- Fitur **Ekspor & Pulihkan JSON** membuat salinan cadangan teks JSON tidak terenkripsi ke papan klip hanya ketika Anda menekan tombol ekspor/pulihkan secara sadar.
- Menu **Masukan & Saran** membuka aplikasi email pilihan Anda dengan draf pesan berisi info perangkat (versi aplikasi, versi Android, model perangkat, bahasa) yang baru terkirim bila Anda menekan tombol kirim dan dapat diedit atau dihapus terlebih dahulu.

## 3. Izin Perangkat yang Digunakan
- **Notifikasi (`POST_NOTIFICATIONS`)**: Hanya untuk menampilkan pengingat lokal perawatan H-3 dan Hari-H pukul 08:30 yang Anda jadwalkan di perangkat.
- **Mulai Ulang Perangkat (`RECEIVE_BOOT_COMPLETED`)**: Hanya untuk menjadwalkan ulang pengingat lokal setelah ponsel di-restart atau aplikasi diperbarui agar alarm perawatan tidak terlewat.

## 4. Penghapusan Data
Karena seluruh data berada di perangkat Anda, menghapus data aplikasi (*Clear Data*) atau menghapus instalasi aplikasi akan menghapus seluruh data secara permanen kecuali Anda menyimpan salinan cadangan JSON terlebih dahulu.

## 5. Kontak Pengembang
Jika ada pertanyaan terkait privasi atau dukungan aplikasi, silakan hubungi pengembang melalui email [hwaheedxy354@gmail.com](mailto:hwaheedxy354@gmail.com) atau repositori resmi RawatRutin di GitHub (`Scovandis/Rawat-Rutin`).

---

# Privacy Policy — RawatRutin (English)

**Effective:** December 7, 2026 · Android app `com.rawat.rawat`

**RawatRutin** operates **100% offline-first** directly on your device:
- **Zero Server Data Collection:** We do not collect, transmit, store, or share personal data on external servers. No account login, ads SDK, Firebase Analytics/Crashlytics, or third-party trackers are included.
- **On-Device Storage:** All maintenance items, logs, shopping checks, and language settings reside locally in your device's private SQLite storage. Unencrypted JSON backup export/restore runs strictly on explicit user action.
- **Feedback & Suggestions:** Tapping the Feedback button opens your email app with a draft containing device metadata (app version, Android version, device model, language) that you can edit or clear before choosing to send.
- **Minimal Permissions:** Notification (`POST_NOTIFICATIONS`) and Boot Receiver (`RECEIVE_BOOT_COMPLETED`) permissions are used solely to deliver local maintenance reminders on your device.
- **Contact:** [hwaheedxy354@gmail.com](mailto:hwaheedxy354@gmail.com) · [github.com/Scovandis/Rawat-Rutin](https://github.com/Scovandis/Rawat-Rutin)
