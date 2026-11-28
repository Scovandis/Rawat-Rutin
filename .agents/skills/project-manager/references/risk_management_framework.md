# Risk Management Framework

Panduan operasional untuk mengidentifikasi, menilai, memitigasi, dan memonitor risiko proyek.

---

## 1. Siklus Manajemen Risiko

Manajemen risiko dalam proyek bukanlah aktivitas sekali selesai di awal, melainkan proses berulang (*continuous lifecycle*):

```mermaid
flowchart LR
    ID["1. Identifikasi"] --> AS["2. Analisis & Skoring"]
    AS --> RP["3. Respon (Mitigasi & Plan B)"]
    RP --> MN["4. Monitoring & Review"]
    MN --> ID
```

---

## 2. Matriks Penilaian Risiko (5 × 5 Matrix)

Setiap risiko dinilai berdasarkan dua variabel:
- **Likelihood (Kemungkinan):** Seberapa besar probabilitas risiko tersebut terjadi (Skala 1 - 5).
- **Impact (Dampak):** Seberapa parah dampak negatifnya terhadap scope, waktu, biaya, atau reputasi (Skala 1 - 5).

$$\text{Risk Score} = \text{Likelihood} \times \text{Impact}$$

### Tabel Matriks Risiko:

| Likelihood \ Impact | 1 (Very Low) | 2 (Low) | 3 (Medium) | 4 (High) | 5 (Critical) |
| :--- | :---: | :---: | :---: | :---: | :---: |
| **5 (Almost Certain)** | 🟡 5 | 🟠 10 | 🔴 15 | 🔴 20 | 🔴 25 |
| **4 (Likely)** | 🟢 4 | 🟡 8 | 🟠 12 | 🔴 16 | 🔴 20 |
| **3 (Possible)** | 🟢 3 | 🟡 6 | 🟡 9 | 🟠 12 | 🔴 15 |
| **2 (Unlikely)** | 🟢 2 | 🟢 4 | 🟡 6 | 🟡 8 | 🟠 10 |
| **1 (Rare)** | 🟢 1 | 🟢 2 | 🟢 3 | 🟢 4 | 🟡 5 |

### Klasifikasi Severity & Batas Tindakan:

| Kategori Skor | Level Severity | Waktu Respon & Tindakan |
| :---: | :---: | :--- |
| **15 - 25** | 🔴 **Critical** | **Wajib tindakan darurat segera.** Informasikan stakeholder eksekutif; siapkan contingency plan aktif. |
| **10 - 14** | 🟠 **High** | **Mitigasi prioritas tinggi.** Tentukan owner khusus dan pantau setiap weekly sync. |
| **5 - 9** | 🟡 **Medium** | **Manajemen berkala.** Siapkan tindakan pencegahan dan review dalam bi-weekly review. |
| **1 - 4** | 🟢 **Low** | **Monitor / Accept.** Catat dalam log risiko tanpa perlu alokasi resource khusus. |

---

## 3. Strategi Respon Risiko (The 4 T's)

1. **Treat (Mitigate):** Mengambil langkah konkret sebelum risiko terjadi untuk menurunkan Likelihood atau Impact.
   - *Contoh:* Membuat prototype/Spike arsitektur di week 1 untuk menguji performa library baru sebelum integrasi penuh.
2. **Terminate (Avoid):** Mengubah rencana proyek untuk menghilangkan risiko sepenuhnya.
   - *Contoh:* Membatalkan penggunaan penyedia cloud yang belum tersertifikasi dan memilih penyedia yang sudah terpercaya.
3. **Transfer (Share):** Mengalihkan dampak risiko ke pihak ketiga.
   - *Contoh:* Menggunakan SaaS payment gateway berlisensi dibanding membangun sistem pemrosesan kartu kredit sendiri.
4. **Tolerate (Accept):** Menerima risiko dengan sengaja karena biaya mitigasi melebihi potensi kerugian, sembari menyiapkan *contingency plan*.
   - *Contoh:* Menerima risiko minor server load testing meleset 5% dengan menyiapkan auto-scaling buffer.

---

## 4. Format Dokumen: Risk Register

| Risk ID | Tanggal Ditemukan | Kategori | Deskripsi Risiko | Likelihood (1-5) | Impact (1-5) | Skor | Strategi | Mitigation Plan (Pencegahan) | Contingency Plan (Plan B) | Trigger Event | Owner | Status |
| :--- | :--- | :--- | :--- | :---: | :---: | :---: | :--- | :--- | :--- | :--- | :--- | :--- |
| **R-01** | 04/10/2026 | Technical | Third-party SDK lambat merilis update kompatibilitas OS baru | 4 | 4 | 16 | Mitigate | Lakukan isolasi modul SDK melalui interface abstraction | Fork modul lokal atau gunakan adapter alternatif sementara | Build gagal pada versi OS target | @TechLead | Open |
| **R-02** | 04/10/2026 | Resource | Lead backend engineer cuti panjang di fase kritis | 3 | 4 | 12 | Treat | Dokumentasi arsitektur lengkap & pair-programming transfer knowledge | Tunjuk senior engineer lain sebagai backup terverifikasi | Pengajuan cuti terkonfirmasi | @PM | Open |
| **R-03** | 04/10/2026 | Scope | Permintaan fitur laporan kustom bertambah dari divisi finance | 4 | 3 | 12 | Avoid | Sepakati In-Scope vs Out-of-Scope di awal bersama sponsor | Pindahkan ke Phase 2 (post-launch backlog) | Penambahan request tertulis | @ProductOwner | Managed |

---

## 5. Early Warning Indicators (Indikator Peringatan Dini)

Seorang PM harus mendeteksi sinyal masalah sebelum meledak menjadi blocker:

1. **Velocity / Burn-rate Deviasi > 20%:** Jika progress sprint tertinggal 20% di pertengahan iterasi.
2. **Task Stagnan > 3 Hari:** Task dengan status "In Progress" atau "Review" yang tidak mengalami commit atau update selama lebih dari 3 hari.
3. **Perubahan Spesifikasi Berulang:** Requirements yang sering diubah oleh stakeholder tanpa ada kejelasan dokumen Acceptance Criteria.
4. **Technical Debt yang Menumpuk:** Banyak bypass aturan kualitas atau unit test yang di-skip demi mengejar deadline semu.
