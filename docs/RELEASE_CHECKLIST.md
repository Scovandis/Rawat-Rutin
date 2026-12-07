# RawatRutin — Panduan Eksekusi Gate 3 & Rilis Google Play Store

Dokumen ini menjadi panduan praktis Project Manager & Release Owner untuk menuntaskan sisa syarat non-kode menuju rilis publik Google Play Store dengan biaya operasional **Rp 0**.

---

## 1. Penanganan Signing Produksi (`Upload Keystore`) — Wajib Sebelum Upload Play Console

Konfigurasi Gradle di `android/app/build.gradle.kts` sudah mendukung `android/key.properties` (dan aman di `.gitignore`). Langkah eksekusi oleh Release Owner:

1. **Generate Upload Keystore** (simpan file `.jks` di folder aman pribadi + backup ke password manager, **jangan di dalam Git**):
   ```powershell
   keytool -genkey -v -keystore "$env:USERPROFILE\rawat-upload-keystore.jks" -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```
2. **Buat file lokal `android/key.properties`**:
   ```properties
   storePassword=<PASSWORD_KEYSTORE>
   keyPassword=<PASSWORD_KEY>
   keyAlias=upload
   storeFile=C:\\Users\\<USER>\\rawat-upload-keystore.jks
   ```
3. **Verifikasi Application ID Final** (`com.rawat.rawat` di `android/app/build.gradle.kts`):
   * Pastikan nama paket sudah final sebelum unggahan pertama ke Play Console (tidak dapat diganti setelah rilis perdana).
4. **Build Bundle Produksi Rilis** (*selalu awali `flutter clean && flutter pub get` bila sebelumnya menjalankan `flutter test` / `integration_test`*):
   ```powershell
   flutter clean
   flutter pub get
   flutter build appbundle --release --flavor prod --dart-define=FLAVOR=prod
   ```
   Hasil otomatis dinamai `build/app/outputs/bundle/prodRelease/rawatrutin-<version>-prod-release.aab` (dan `build/app/outputs/flutter-apk/rawatrutin-<version>-prod-release.apk` untuk build APK).

---

## 2. Pemenuhan Kebijakan & Aset Google Play Console (Rp 0)

| Item Play Console | Cara Pemenuhan Cepat | Sumber / Referensi |
| :--- | :--- | :--- |
| **Privacy Policy URL** | Aktifkan **GitHub Pages** (*Deploy from branch `main` → folder `/ (root)`*) di repo [`Scovandis/Rawat-Rutin-Privacy-policy`](https://github.com/Scovandis/Rawat-Rutin-Privacy-policy) agar tayang di `https://scovandis.github.io/Rawat-Rutin-Privacy-policy/` (`?lang=id` / `?lang=en`). | Biaya hosting **Rp 0** |
| **Data Safety Form** | Pilih **"No, does not collect or share user data"** (100% offline SQLite lokal, tanpa server/SDK iklan). | Sesuai arsitektur *Offline-First* |
| **App Icon 512x512** | Resize dari aset resmi 1024px. | [docs/brand/rawat_icon_1024.png](brand/rawat_icon_1024.png) |
| **Feature Graphic 1024x500** | Export banner dari sumber desain. | [docs/Rawat_Brand.figcraft](Rawat_Brand.figcraft) |
| **Screenshots Phone & Tablet** | Ambil dari pengujian `--flavor prod` di Phone (`SM_A155F`) & Tablet. | Minimal 2 Phone + 2 Tablet 7"/10" |

---

## 3. Strategi Rollout, Rollback & Pemantauan tanpa Server (OpEx Rp 0)

1. **Staged Rollout (Bertahap)**:
   - Mulai dari **Internal Testing** (2–5 penguji internal minimal 2 hari menggunakan `--flavor prod`).
   - Lanjutkan **Open Beta / Production 10% -> 50% -> 100%** sambil memantau tab **Android Vitals (Crashes & ANRs)** di Google Play Console (gratis bawaan Google Play, tanpa perlu Firebase Crashlytics di v1.0).
2. **Prosedur Rollback Cepat**:
   - Play Console menyediakan tombol **Halt Rollout** untuk menghentikan distribusi seketika bila muncul regresi pada persentase awal.
   - Karena skema Backup JSON mendukung migrasi bertahap (`v1 -> v2`), pengguna lama aman melakukan pembaruan aplikasi tanpa kehilangan database lokal.
3. **Menjaga Kesinambungan Data Dev vs Prod**:
   - Gunakan `--flavor dev --dart-define=FLAVOR=dev` (`com.rawat.rawat.dev` / **"RawatRutin Dev"**) untuk pengujian harian ber-seed 5 item.
   - Gunakan `--flavor prod --dart-define=FLAVOR=prod` (`com.rawat.rawat` / **"RawatRutin"**) untuk pengujian rilis bersih tanpa data contoh.
