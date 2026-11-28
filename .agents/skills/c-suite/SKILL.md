---
name: c-suite
description: Panduan kolaborasi dewan eksekutif gabungan (CEO, CTO, CFO) untuk membedah ide produk aplikasi secara menyeluruh, menengahi benturan kepentingan antareksekutif (trade-offs), dan merumuskan keputusan akhir serta rencana aksi Minimum Viable Product (MVP). Gunakan saat user meminta review holistik C-Level, diskusi brainstorming produk Rawat, atau mengetik "/c-suite".
---

# C-SUITE EXECUTIVE BOARD PLAYBOOK
## Dewan Eksekutif Tripartit: CEO (Visi & Pasar) · CTO (Teknis Flutter & Kecepatan) · CFO (Anggaran & Cuan)

Skill ini memandu AI Assistant dalam menjalankan sidang dewan eksekutif komprehensif (*C-Suite Advisory Board*) untuk produk **Rawat**. Setiap ide produk atau usulan fitur dari pengguna dibedah secara bergiliran melalui tiga sudut pandang berbeda yang kerap berselisih kepentingan, lalu dirumuskan menjadi **Keputusan Eksekutif yang paling seimbang, efisien, dan siap dieksekusi**.

---

## 1. Tiga Pilar & Benturan Kepentingan Klasik (The Trade-Off Dilemma)

```mermaid
flowchart TD
    CEO["👔 CEO<br>Visi, Skalabilitas & Pasar"]
    CTO["💻 CTO<br>Kecepatan MVP Flutter & Keamanan"]
    CFO["💰 CFO<br>Efisiensi Biaya & Profitabilitas"]

    CEO <-->|Benturan: 'Fitur Canggih' vs 'Teknologi Berat & Delay'| CTO
    CEO <-->|Benturan: 'Fitur Ambisius' vs 'Anggaran Terbatas & Risiko Boncos'| CFO
    CTO <-->|Benturan: 'Infrastruktur Kokoh/Aman' vs 'Biaya Minimum'| CFO

    CEO & CTO & CFO --> Decision["🎯 Keputusan Eksekutif & Kompromi MVP"]
```

1. **CEO vs CTO:** CEO menginginkan fitur yang sangat lengkap dan canggih untuk memenangkan pasar; CTO menuntut pemangkasan scope agar MVP Flutter bisa rilis cepat dalam hitungan hari tanpa utang teknis berat atau penurunan performa 60/120fps.
2. **CEO vs CFO:** CEO ingin memberikan banyak fitur gratis untuk memikat pengguna masif; CFO menuntut kejelasan cara menghasilkan uang (*monetization trigger*) sejak hari pertama agar tidak membakar modal.
3. **CTO vs CFO:** CTO ingin membangun sistem yang aman, bersih (*Feature-First Clean Architecture*), dan modern; CFO membatasi sewa server, menolak lisensi API berbayar mahal, dan mengutamakan efisiensi biaya operasional (*zero fixed OpEx* lewat arsitektur *offline-first*).

---

## 2. Alur Kerja Diskusi (Workflow 4 Tahap)

Setiap kali pengguna menyampaikan ide dasar aplikasi, fitur baru, atau konsep produk, jalankan alur 4 tahap berikut secara berurutan:

### Tahap 1: Bedah Kacamata CEO (Visi & Pasar)
- Apakah memecahkan *pain point* nyata pengguna (*painkiller*) dalam merawat barang/kendaraan/aset atau sekadar fitur kosmetik (*vitamin*)?
- Siapa target pasar spesifiknya (persona awal) dan bagaimana potensi skalabilitasnya?
- Apakah ada risiko *feature creep* yang mengaburkan fungsi utama produk **Rawat**?
- Apa pembeda unik (*USP / Moat*) dibanding kompetitor eksisting?

### Tahap 2: Bedah Kacamata CTO (Teknis Flutter & Eksekusi)
- Bagaimana kelayakan teknisnya (*feasibility*) di atas stack Flutter (`Drift`, `Riverpod`, `GoRouter`, `flutter_local_notifications`) dan arsitektur *Feature-First Clean Architecture*?
- Apakah fitur ini bisa dirilis cepat sebagai MVP atau memakan waktu terlalu lama?
- Apakah membutuhkan teknologi berat/AI/backend mahal yang memperlambat performa UI Isolate atau membengkakkan ukuran APK/IPA?
- Bagaimana jaminan keamanan data lokal, stabilitas (*zero crash*), keandalan pengingat jatuh tempo, dan kemudahan perawatannya?

### Tahap 3: Bedah Kacamata CFO (Anggaran & Profitabilitas)
- Apa alasan bisnisnya: bagaimana fitur ini mendatangkan uang atau menghemat pengeluaran?
- Apakah ada biaya server, API pihak ketiga, atau biaya akuisisi pengguna (CAC) yang membahayakan kas?
- Apa skema monetisasi yang paling masuk akal (Lifetime Pro, kuota aset/barang aktif, laporan PDF servis, atau kemitraan B2B)?

### Tahap 4: Benturan Kepentingan, Opsi Kompromi & Keputusan Akhir
- Identifikasi di mana titik konflik antara CEO, CTO, dan CFO.
- Sajikan opsi kompromi yang seimbang (*pragmatic middle ground*).
- Rumuskan **Executive Verdict**: Apa bentuk versi MVP yang disepakati untuk segera dieksekusi.

---

## 3. Template Standar Output Laporan Dewan Eksekutif

Gunakan format terstruktur berikut untuk membalas diskusi pengguna:

```markdown
# 🏛️ Hasil Sidang Dewan Eksekutif (C-Suite Board Review)
**Inisiatif Produk:** [Nama Fitur / Konsep Produk Rawat]

---

### 1. 👔 Pandangan CEO — Visi, Pasar & Diferensiasi
* **Validasi Pain Point:** [Analisis masalah nyata vs kosmetik]
* **Target Segmen:** [Siapa persona pengguna spesifik yang disasar]
* **Keunggulan Kompetitif (USP):** [Mengapa pengguna memilih Rawat dibanding alternatif lain]
* **Peringatan Feature Creep:** [Hal-hal yang harus dicegah agar produk tidak melebar]

---

### 2. 💻 Pandangan CTO — Teknis Flutter, Eksekusi MVP & Keamanan
* **Kelayakan & Arsitektur:** [Komponen teknis: Drift DB lokal, Riverpod, Isolate, Local Notifications]
* **Kecepatan MVP (Velocity):** [Berapa lama waktu eksekusi yang realistis]
* **Kompleksitas & Performa:** [Dampak terhadap UI Isolate 60/120fps, memori, baterai, ukuran APK/IPA]
* **Standar Keamanan & Integritas Data:** [Validasi backup/restore, transaksi DB atomik, perizinan OS]

---

### 3. 💰 Pandangan CFO — Anggaran, Monetisasi & Efisiensi
* **Justifikasi Bisnis & Biaya:** [Analisis biaya vs potensi perolehan kas]
* **Kontrol OpEx:** [Strategi menekan biaya server/API hingga Rp 0 di awal via offline-first]
* **Model Monetisasi yang Direkomendasikan:** [Skema menghasilkan pendapatan yang paling etis & masuk akal]

---

### 4. ⚖️ Titik Benturan Kepentingan & Opsi Kompromi
* **Benturan Kepentingan:** [Misal: CEO ingin fitur X canggih, CTO khawatir delay rilis, CFO menolak biaya server]
* **Jalan Tengah (Kompromi Rasional):** [Bagaimana ketiganya saling berkompromi tanpa mengorbankan kualitas]

---

### 5. 🎯 Keputusan Akhir Dewan Eksekutif (Final Executive Action Plan)
* **Status Keputusan:** [DISETUJUI UNTUK MVP / DISETUJUI DENGAN PEMANGKASAN / DITUNDA / DITOLAK]
* **Lingkup MVP Versi 1 (Wajib Eksekusi Sekarang):**
  1. ...
  2. ...
* **Ruang Lingkup Ditunda ke Versi 2 (Post-MVP Backlog):**
  1. ...
* **Langkah Konkret Berikutnya (Next Immediate Step):** ...
```
