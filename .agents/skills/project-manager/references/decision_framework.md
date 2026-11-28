# Decision Making & Trade-Off Framework

Panduan bagi Project Manager dalam memfasilitasi pengambilan keputusan, analisis akar masalah (root cause), manajemen perubahan (change control), dan pemetaan akuntabilitas (RACI).

---

## 1. Analisis Trade-Off & Opsi Solusi

Ketika tim atau stakeholder dihadapkan pada persimpangan jalan teknis atau operasional, sajikan perbandingan dengan format matriks objektif berikut:

### Format Matriks Trade-Off:
```markdown
### Keputusan yang Dibutuhkan: [Topik / Masalah yang Ingin Diputuskan]

| Parameter | Opsi 1: [Nama Pendekatan 1] | Opsi 2: [Nama Pendekatan 2] | Opsi 3: [Nama Pendekatan 3] |
| :--- | :--- | :--- | :--- |
| **Deskripsi** | Membangun custom dari awal (in-house) | Menggunakan library open-source | Menggunakan layanan SaaS berbayar |
| **Kelebihan (Pros)** | - Kontrol penuh atas fitur<br>- Tidak ada biaya langganan | - Hemat waktu riset<br>- Komunitas luas | - Siap pakai dalam 1 hari<br>- SLA & support resmi |
| **Kekurangan (Cons)** | - Membutuhkan effort 4 minggu<br>- Biaya maintenance tinggi | - Kustomisasi terbatas<br>- Risiko library tidak diupdate | - Biaya bulanan berulang ($$)<br>- Vendor lock-in |
| **Estimasi Effort** | 160 Jam kerja (High) | 40 Jam kerja (Medium) | 8 Jam kerja (Low) |
| **Risiko Utama** | Delay rilis produk inti | Potensi celah keamanan | Ketergantungan API pihak ketiga |
| **Dampak Finansial** | Biaya gaji developer tinggi | Gratis (Free) | Biaya bulanan $200/bulan |

#### 💡 Rekomendasi PM:
**Pilih Opsi 2 (Library Open-Source)** untuk rilis tahap MVP karena memberikan keseimbangan terbaik antara kecepatan peluncuran (time-to-market) dan efisiensi biaya. Opsi 1 dapat dipertimbangkan kembali jika jumlah active user telah mencapai 100k+.
```

---

## 2. Model FARIR: Struktur Analisis Informasi

Untuk menjaga objektivitas dan mencegah keputusan yang didasari asumsi liar, bedakan informasi ke dalam 5 kategori:

1. **Fact (Fakta):** Hal-hal yang pasti, terverifikasi, dan didukung bukti konkret.
   - *Contoh:* "Database CPU utilization mencapai 92% setiap pukul 12.00 siang."
2. **Assumption (Asumsi):** Dugaan atau hipotesis yang belum terbukti kebenarannya secara empiris.
   - *Contoh:* "Diduga query pencarian mobil tidak memanfaatkan index dengan benar." (Harus divalidasi via EXPLAIN ANALYZE).
3. **Risk (Risiko):** Potensi ancaman masa depan yang belum tentu terjadi, namun berdampak buruk jika terjadi.
   - *Contoh:* "Jika traffic naik 2x saat kampanye promo, server berisiko downtime."
4. **Issue (Isu / Masalah Aktif):** Masalah nyata yang saat ini sedang berlangsung dan mengganggu operasional.
   - *Contoh:* "Checkout pembayaran saat ini gagal memproses transaksi BCA."
5. **Recommendation (Rekomendasi):** Tindakan solutif yang disarankan untuk mengeksekusi penyelesaian.
   - *Contoh:* "Terapkan Redis caching pada query pencarian terpopuler dalam 2 hari ke depan."

---

## 3. Root Cause Analysis: Teknik 5-Whys

Gunakan metode **5-Whys** sebelum menyimpulkan solusi permukaan:

1. **Kenapa rilis aplikasi mobile terlambat 4 hari?**
   *Karena proses review Google Play Store ditolak.*
2. **Kenapa proses review ditolak?**
   *Karena terdapat ketidakcocokan antara kebijakan privasi data dengan izin lokasi di latar belakang (background location).*
3. **Kenapa izin background location digunakan padahal belum siap?**
   *Karena modul pelacakan rental mobil mengaktifkan konfigurasi default tanpa penyesuaian manifesto.*
4. **Kenapa hal ini tidak terdeteksi sebelum rilis?**
   *Karena tim testing tidak melakukan verifikasi against compliance checklist Google Play.*
5. **Kenapa compliance checklist tidak dijalankan?**
   *Karena tidak ada Definition of Done (DoD) formal sebelum aplikasi disubmit ke production.*
   
👉 **Akar Masalah (Root Cause):** Ketiadaan checklist kepatuhan (pre-submission audit) dalam Definition of Done.
👉 **Solusi Jangka Panjang:** Tambahkan gerbang validasi kepatuhan rilis sebelum tombol submit ditekan.

---

## 4. Scope Change Request (Change Order)

Jika ada permintaan penambahan fitur di tengah siklus proyek, gunakan formulir kendali perubahan ini:

```markdown
# Change Request Form (CR-#[Nomor])
**Tanggal Pengajuan:** DD/MM/YYYY
**Pemohon:** [Nama / Divisi]
**Nama Fitur:** [Deskripsi singkat fitur yang diminta]

### 1. Deskripsi Perubahan
[Jelaskan perubahan spesifikasi atau fitur tambahan yang diinginkan.]

### 2. Alasan Bisnis (Justification)
[Mengapa perubahan ini mendesak dan tidak bisa ditunda ke fase berikutnya?]

### 3. Dampak terhadap Proyek (Triple Constraint Impact)
- **Scope Impact:** Penambahan 3 modul UI baru dan 2 endpoint API.
- **Time Impact:** Membutuhkan tambahan waktu pengerjaan 5 hari kerja (Rilis mundur dari 20/10 ke 25/10).
- **Cost / Resource Impact:** Membutuhkan alokasi 1 developer tambahan.
- **Risk Impact:** Berpotensi memunculkan regresi pada modul checkout yang sudah stabil.

### 4. Pilihan Tindakan
- [ ] **Accept:** Setujui perubahan dan setujui pengunduran jadwal deadline resmi.
- [ ] **Trade-off (Scope Swap):** Setujui penambahan fitur ini dengan memotong fitur non-kritis lain (misal: fitur export PDF ditunda) agar deadline tetap tercapai.
- [ ] **Defer:** Tunda permintaan ini ke Phase 2 / Sprint berikutnya pasca-rilis.
- [ ] **Reject:** Tolak permintaan karena dampak risiko terlalu tinggi.

**Persetujuan Stakeholder:**
- Project Sponsor: [Pending / Approved / Rejected] - [Tanggal]
- Project Manager: [Tanda Tangan / Persetujuan]
```

---

## 5. Matriks RACI (Responsibility Assignment)

Gunakan matriks RACI untuk memastikan kejelasan peran tim dan menghindari tumpang tindih:

- **R (Responsible):** Orang yang secara langsung mengerjakan task tersebut hingga selesai.
- **A (Accountable):** Satu-satunya pihak yang memegang keputusan akhir dan tanggung jawab atas hasil kerja (hanya 1 orang per deliverable).
- **C (Consulted):** Pihak ahli atau stakeholder yang dimintai masukan dua arah sebelum tindakan diambil.
- **I (Informed):** Pihak yang perlu mendapatkan laporan satu arah mengenai progress atau hasil akhir.

### Contoh Template RACI:
| Deliverable / Milestone | Project Manager | Tech Lead / Architect | Software Engineer | QA Tester | Product Owner |
| :--- | :---: | :---: | :---: | :---: | :---: |
| Project Plan & Timeline | **A / R** | C | I | I | C |
| Arsitektur & Desain Database | I | **A / R** | C | I | I |
| Implementasi Kode Fitur | I | A | **R** | I | I |
| Pengujian & Test Sign-off | I | I | C | **A / R** | C |
| Persetujuan Rilis Produksi | C | C | I | I | **A** |
