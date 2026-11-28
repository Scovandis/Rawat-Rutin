---
name: designer
description: Panduan standar perancangan (design) dan evaluasi ulang (redesign audit) untuk aplikasi mobile yang berfokus pada kesederhanaan, keseimbangan visual, aksesibilitas, dan kenyamanan customer. Digunakan saat merancang UI/UX baru, mereview antarmuka aplikasi, atau melakukan redesign screen.
---

# MOBILE APP DESIGN & REDESIGN PLAYBOOK
## Standar Perancangan & Audit UI/UX Aplikasi Mobile

Skill ini memandu AI Assistant dan tim pengembang dalam merancang tampilan antarmuka (UI) baru maupun mengevaluasi/meredesign tampilan aplikasi mobile yang sudah ada. Fokus utama adalah **kesederhanaan, konsistensi visual, aksesibilitas, dan kenyamanan customer (user-centric)**.

---

## 1. Core Principles (Prinsip Utama)

### 1.1 Simplicity First
- **Esensial & Bebas Distraksi**: Tampilkan hanya informasi yang paling penting dan dibutuhkan customer pada tahapan tersebut. Singkirkan elemen dekoratif berlebih, banner menumpuk, atau teks panjang yang tidak perlu (*avoid cognitive overload*).
- **Satu Layar, Satu Tujuan Utama**: Setiap screen harus memiliki fokus aksi yang jelas. Jangan membingungkan pengguna dengan terlalu banyak tombol aksi dengan bobot visual yang sama.

### 1.2 Visual Balance & Hierarchy
- **Type Scale yang Teratur**: Gunakan skala tipografi yang konsisten (Title, Subtitle, Body, Caption). Bedakan fungsi teks melalui ukuran dan ketebalan (*font weight*), bukan dengan mencampur banyak jenis font.
- **Whitespace (Ruang Kosong)**: Berikan ruang bernapas yang cukup antar elemen. Whitespace bukan ruang kosong yang terbuang, melainkan alat bantu agar mata customer secara alami tertuju pada informasi utama (*natural eye flow: F-Pattern / Z-Pattern*).
- **Grouping & Proximity**: Elemen yang saling terkait (misal: label harga dan tombol beli) harus dikelompokkan berdekatan di dalam satu kontainer/card.

### 1.3 Base Color Consistency
- **Aturan 60-30-10**:
  - **60% Warna Dasar/Dominan**: Warna latar belakang (canvas), background screen, dan area netral (putih, abu-abu sangat muda, atau surface dark).
  - **30% Warna Sekunder**: Warna kartu (cards), list container, app bar, navigation bar, dan elemen struktural.
  - **10% Warna Aksen / CTA**: Warna mencolok khusus untuk aksi prioritas utama (*Primary Button*, status aktif, badge diskon, highlight penting).
- **Pertimbangan Dark Mode**:
  - Hindari penggunaan warna hitam murni (`#000000`) untuk background penuh; gunakan abu-abu gelap terstruktur (`#121212` / `#1E1E1E`) untuk mengurangi ketegangan mata (*eye strain*) dan mempertahankan kedalaman layer (*elevation surface*).
  - Pastikan warna aksen tidak terlalu menyilaukan di atas latar gelap.

### 1.4 Accessibility & Contrast *(Penyempurnaan)*
- **Rasio Kontras (WCAG 2.1 AA)**:
  - Teks normal: Rasio kontras minimal **4.5:1** terhadap warna latar.
  - Teks besar (≥18pt atau ≥14pt bold) & komponen UI interaktif: Rasio kontras minimal **3.0:1**.
- **Dynamic Type & Font Scaling**: Desain harus fleksibel dan tidak boleh patah (*clipped / truncated*) saat ukuran font sistem diperbesar oleh pengguna demi kemudahan membaca.
- **Warna Bukan Satu-Satunya Indikator**: Jangan hanya mengandalkan warna untuk status error/sukses. Selalu sertakan ikon dan teks deskriptif (ramah untuk pengguna buta warna).

---

## 2. Layout, Navigation, & Interaction

### 2.1 Thumb Zone (Jangkauan Jempol)
- **Bottom-Heavy Action**: Letakkan tombol aksi utama (*Primary CTA*) dan kontrol penting di area bawah layar (1/3 bawah) agar mudah dijangkau dengan satu tangan (*one-handed operation*).
- **Zona Aman vs Zona Sukar**:
  - *Natural Zone (Bawah)*: Primary button, tab bar, quick filters.
  - *Hard Zone (Atas)*: Search bar sekunder, info status, profil/setting yang jarang disentuh.
  - Hindari meletakkan aksi kritis yang sering dipakai di pojok kiri atas layar.

### 2.2 Touch Targets
- **Ukuran Minimal 48 x 48 dp/pt**: Setiap elemen yang dapat diklik (tombol, ikon, checklist, link) wajib memiliki area sentuh minimal 48 x 48 dp/pt.
- **Visual Icon vs Hit Area**: Jika ikon berukuran 24 x 24 dp, tambahkan padding transparan minimal 12 dp di sekelilingnya sehingga luas area sentuhnya tetap 48 x 48 dp.
- **Jarak Antar Target**: Berikan jarak minimal 8 dp antar tombol yang berdekatan untuk mencegah salah sentuh (*fat finger syndrome*).

### 2.3 Navigasi Simpel
- **Bottom Navigation Bar**: Batasi menu utama maksimal **3 hingga 5 pilihan**.
- **Label Wajib Ada**: Setiap ikon pada bottom bar wajib memiliki label teks pendek di bawahnya untuk menghindari tebak-tebakan ikon (*unclear iconography*).
- **Pola Navigasi Konsisten**: Gunakan pola standar mobile (Back gesture, Top App Bar dengan tombol kembali di kiri atas untuk sub-halaman).

### 2.4 Visual Feedback & Micro-interactions
- **Respons Sentuhan Instan (< 100ms)**: Setiap tombol atau item yang ditekan harus memberikan respon visual langsung (misal: efek ripple, perubahan saturasi warna, atau sedikit mengecil/pressed state).
- **Progress Feedback**: Jika proses membutuhkan waktu > 1 detik, tampilkan status loading pada tombol atau progress bar.

### 2.5 8-Point Spacing Grid System *(Penyempurnaan)*
- Gunakan kelipatan 4dp dan 8dp untuk semua jarak (margin, padding, gap) dan kelengkungan sudut (*corner radius*):
  - Spacing scale: `4dp`, `8dp`, `12dp`, `16dp`, `24dp`, `32dp`, `48dp`, `64dp`.
  - Border radius standar: `4dp` (subtle), `8dp` (card/input), `16dp` (modal/sheet), `999dp` (pill button).

### 2.6 Safe Areas & System Insets *(Penyempurnaan)*
- Wajib memperhatikan area sistem operasi:
  - Bagian atas: Status bar & camera cutout / dynamic island.
  - Bagian bawah: Home gesture indicator bar.
  - Elemen sticky bottom atau primary button tidak boleh tertimpa gesture bar perangkat.

### 2.7 Mobile Form & Input Experience *(Penyempurnaan)*
- **Keyboard Optimization**: Sesuaikan jenis keyboard dengan tipe data (keyboard numerik untuk nomor HP/OTP, email keyboard untuk alamat email).
- **Sticky CTA**: Tombol konfirmasi form harus tetap terlihat (*sticky*) di atas keyboard saat keyboard virtual aktif, bukan tersembunyi di bawah layar.
- **Inline Validation**: Tampilkan pesan validasi tepat di bawah field input yang bermasalah secara langsung, bukan hanya melalui popup modal umum.

---

## 3. Mandatory States (Kelengkapan Kondisi Tampilan)

Setiap layar atau komponen fitur interaktif **wajib** merancang kondisi tampilan berikut:

### 3.1 Loading State
- **Skeleton Screen**: Gunakan shimmer placeholder yang menyerupai bentuk konten asli (kartu, teks, avatar) untuk memuat data awal. Ini memberikan persepsi kecepatan yang jauh lebih baik daripada layar kosong dengan spinner.
- **Spinner / Loader**: Gunakan loader melingkar kecil hanya untuk aksi mikro (seperti di dalam tombol saat proses submit).

### 3.2 Empty State
- **Komponen**:
  1. Ilustrasi atau ikon representatif yang ramah dan tidak kaku.
  2. Judul singkat dan deskripsi yang menjelaskan situasi (misal: "Keranjang Belanja Masih Kosong").
  3. Tombol aksi solutif (*Call to Action*, misal: "Jelajahi Produk").
- Hindari menampilkan layar putih kosong tanpa arahan ke customer.

### 3.3 Success State
- **Komponen**:
  1. Konfirmasi visual yang jelas (ikon centang hijau, ilustrasi sukses).
  2. Ringkasan singkat transaksi/aksi (misal: No. Referensi, Total Pembayaran).
  3. Tombol langkah selanjutnya yang terarah (misal: "Lihat Status Pesanan" atau "Kembali ke Beranda").

### 3.4 Error State
- **Komponen**:
  1. Pesan kesalahan yang ramah dan solutif (hindari istilah teknis seperti "500 Internal Server Error" atau "JSON Parse Error").
  2. Penjelasan masalah dalam bahasa customer ("Koneksi internetmu terputus").
  3. Tombol pemulihan (*Recovery Action*, misal: "Coba Lagi", "Muat Ulang", atau "Bantuan Customer Service").

### 3.5 Offline & Partial State *(Penyempurnaan)*
- Jika aplikasi kehilangan sambungan internet di tengah penggunaan:
  - Tampilkan banner status non-intrusif di atas layar ("Kamu sedang offline").
  - Pertahankan data cache yang terakhir berhasil dimuat daripada langsung me-reset ke error screen.
  - Sediakan tombol penyegaran (*refresh/pull-to-refresh*) saat internet kembali tersambung.

---

## 4. Redesign & Audit Guidelines (Cara Evaluasi Tampilan)

Gunakan framework berikut saat mengevaluasi atau mereview UI aplikasi:

### 4.1 Audit Kerapian & Hirarki Visual (3-Second Rule)
1. **Tes 3 Detik Pertama**: Apakah pengguna baru bisa langsung mengenali apa tujuan utama layar ini dan apa tindakan yang harus diambil dalam 3 detik?
2. **Kepadatan Elemen (Cluttering)**: Apakah terlalu banyak kartu, warna, border, atau badge promosi yang bertumpuk?
3. **Pemberian Bobot Visual**: Apakah tombol utama (*Primary*) tampak lebih menonjol dibandingkan tombol sekunder/batal?

### 4.2 Audit Konsistensi & Design System
1. **Penerapan 60-30-10**: Apakah warna aksen digunakan secara hemat dan hanya untuk titik fokus penting?
2. **Keselarasan Tipografi & Spacing**: Apakah ukuran font dan jarak antar komponen konsisten menggunakan sistem grid kelipatan 4/8dp?
3. **Kepatuhan Mode Gelap**: Apakah elemen tetap memiliki kontras yang baik dan tidak ada teks hitam di atas latar gelap atau sebaliknya?

### 4.3 Audit Interaktivitas & Ergonomi
1. **Jangkauan Jempol**: Apakah tombol utama berada di area yang mudah dijangkau?
2. **Ukuran Target Sentuh**: Apakah ada tombol atau ikon yang terlalu kecil (< 48dp) atau terlalu mepet dengan elemen lain?
3. **Kelengkapan State**: Apakah screen sudah memikirkan bagaimana saat data kosong, saat jaringan lambat, atau saat terjadi error?

---

## 5. Output Format Standar Saat Memberikan Review / Saran Redesign

Ketika diminta melakukan review, evaluasi, atau mendesain ulang layar aplikasi, sajikan laporan dengan struktur berikut:

```markdown
### 1. Ringkasan Evaluasi & Skor Kenyamanan
- **Fokus Layar**: [Nama Layar / Fitur]
- **Kesan Pertama (3-Detik)**: [Jelas / Membingungkan / Terlalu Padat]
- **Tingkat Keselarasan Rules**: [Tinggi / Sedang / Perlu Perbaikan]

### 2. Temuan Masalah (Pain Points)
- **[Kerapian & Hirarki]**: [Identifikasi elemen yang clutter atau prioritas yang rancu]
- **[Warna & Kontras]**: [Identifikasi ketidaksesuaian aturan 60-30-10 atau isu kontras]
- **[Ergonomi & Sentuh]**: [Identifikasi tombol di luar thumb zone atau target sentuh terlalu kecil]
- **[Kondisi Tampilan (States)]**: [State yang belum tercover: empty/loading/error/offline]

### 3. Rekomendasi Solusi & Perubahan Spesifik (Before vs After)
| Elemen / Komponen | Tampilan Saat Ini (Before) | Rekomendasi Perbaikan (After) | Alasan & Manfaat Customer |
|---|---|---|---|
| ... | ... | ... | ... |

### 4. Wireframe Konseptual / Layout Blueprint
[Sajikan representasi layout visual atau ASCII/Markdown mockup yang menunjukkan penempatan elemen baru yang lebih bersih dan ramah jempol]
```
