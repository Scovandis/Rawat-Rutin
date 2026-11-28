# Template Dokumen Wajib Project Management Startup

Dokumen ini memuat template standar siap pakai yang wajib digunakan oleh Project Manager (PM) sesuai SOP Playbook Startup.

---

## 1. Project Brief (Gate 1 & Gate 2)

```markdown
# Project Brief: [Nama Proyek]

**ID Proyek:** PRJ-[XXX]  
**Project Owner / Sponsor:** [Nama & Role, e.g. Budi (Head of Product)]  
**Project Manager:** [Nama PM]  
**Tanggal Pengajuan:** YYYY-MM-DD  
**Status Persetujuan:** Draft / Menunggu Review / Disetujui / Ditolak  
**Tingkat Risiko:** Rendah / Menengah / Tinggi  

---

### 1. Latar Belakang & Bukti Masalah
- **Siapa yang mengalami masalah?** [Pengguna akhir / Tim Operasional / Mitra]
- **Apa masalah spesifiknya?** [Deskripsi konkret problem yang dihadapi]
- **Bukti & Data Masalah:** [Data transaksi, laporan bug, feedback CS, waktu proses saat ini]
- **Bagaimana masalah diselesaikan saat ini (workaround)?** [Proses manual saat ini]
- **Mengapa solusi saat ini tidak memadai?** [Bottleneck, error rate tinggi, dll.]
- **Mengapa harus diselesaikan sekarang (Cost of Delay)?** [Konsekuensi jika tidak dikerjakan]

### 2. Tujuan Bisnis & Indikator Keberhasilan (Success Metrics)
- **Tujuan Bisnis:** [Dampak terhadap revenue / efisiensi waktu / retensi / compliance]
- **Metrik Keberhasilan (Target KPI/OKRs):**
  1. [Metrik 1, e.g., Waktu rekonsiliasi berkurang dari 30 menit menjadi < 5 menit]
  2. [Metrik 2, e.g., Sukses rate transaksi pembayaran meningkat hingga >= 99.5%]

### 3. Target Pengguna & Persona
- [Persona pengguna yang terdampak langsung dan tidak langsung]

### 4. Solusi yang Diusulkan & Alternatif
- **Solusi yang Diusulkan:** [Ringkasan fitur/sistem yang akan dibangun]
- **Alternatif yang Dipertimbangkan:**
  - *Alternatif A:* [Deskripsi singkat & alasan tidak dipilih]
  - *Alternatif B:* [Deskripsi singkat & alasan tidak dipilih]

### 5. Ruang Lingkup Proyek (Scope Definition)
- **In Scope (Termasuk):**
  - [Fitur / Deliverable 1]
  - [Fitur / Deliverable 2]
- **Out of Scope (Tidak Termasuk):**
  - [Pekerjaan yang ditunda / tidak dikerjakan pada fase ini]

### 6. Deliverables Utama
1. [Deliverable 1, e.g., Modul Backend API + Dokumentasi OpenAPI]
2. [Deliverable 2, e.g., UI Dashboard Operasional + QA Automation Suite]
3. [Deliverable 3, e.g., Standard Operating Procedure untuk Tim Ops]

### 7. Rencana Milestone & Estimasi Waktu
| Milestone | Deliverable Kunci | Target Selesai | PIC / Owner |
|---|---|---|---|
| M1: Discovery & Tech Design | PRD & Architecture RFC disetujui | YYYY-MM-DD | @TechLead / @PM |
| M2: Core Implementation | API & UI selesai di staging | YYYY-MM-DD | @Engineering |
| M3: QA & UAT | UAT sign-off & zero critical bug | YYYY-MM-DD | @QA / @BusinessOwner |
| M4: Production Release | Deployment & smoke test sukses | YYYY-MM-DD | @ReleaseOwner |

### 8. Dependensi & Asumsi
- **Dependensi Kritis:** [Pihak ketiga / tim lain / lisensi / akses infrastruktur]
- **Asumsi:** [Asumsi bisnis / teknis yang belum sepenuhnya divalidasi]

### 9. Risiko Utama & Rencana Mitigasi
- [Risiko 1 & Rencana Pencegahan]
- [Risiko 2 & Rencana Pencegahan]

### 10. Keputusan yang Diperlukan & Persetujuan (Gate 1 Sign-Off)
- [ ] Persetujuan Validasi Masalah & Tujuan Bisnis: **[Nama Approver]** (YYYY-MM-DD)
- [ ] Persetujuan Kelayakan Teknis Awal: **[Tech Lead]** (YYYY-MM-DD)
```

---

## 2. Task Specification (Eksekusi Task & DoR)

```markdown
# Task Specification: [TASK-XXX] [Judul Pekerjaan]

- **ID Task:** TASK-[XXX]
- **Judul:** [Judul ringkas dan representatif]
- **PIC Utama:** [@Username / Nama] *(Wajib, tidak boleh kosong)*
- **Prioritas:** P1 (Critical) / P2 (High) / P3 (Medium) / P4 (Low)
- **Estimasi Usaha:** [e.g., 2 Hari / 5 Story Points / 8 Jam]
- **Target Penyelesaian (Due Date):** YYYY-MM-DD
- **Status:** Backlog / Ready / In Progress / In Review / In QA / Blocked / Done

---

### 1. Deskripsi & Alasan Bisnis
- **Deskripsi:** [Jelaskan apa yang harus dikerjakan secara fungsional]
- **Alasan Bisnis / User Story:** 
  > *Sebagai [tipe pengguna], saya ingin [tindakan] sehingga [manfaat/nilai bisnis].*

### 2. Dependensi
- **Blocked by:** [TASK-YYY] (Harus selesai sebelum task ini dimulai)
- **Blocks:** [TASK-ZZZ] (Tertahan sampai task ini selesai)

### 3. Acceptance Criteria (Dapat Diuji & Diverifikasi)
- [ ] **Kriteria 1:** Given [kondisi awal], When [tindakan], Then [hasil yang diharapkan].
- [ ] **Kriteria 2:** Sistem mampu menangani [edge case / skenario error] dengan menampilkan pesan yang informatif.
- [ ] **Kriteria 3:** Tidak ada data ganda akibat network retry atau request berulang.

### 4. Skenario Negatif & Edge Cases
- Kasus koneksi terputus / timeout.
- Validasi input tidak valid atau parameter kosong.
- Penanganan concurrency / race conditions.

### 5. Persyaratan Nonfungsional & Kualitas
- Respon API < [200ms] pada beban puncak.
- Log audit tersedia untuk transaksi kritis tanpa membocorkan data sensitif (PII).

### 6. Bukti Penyelesaian (Definition of Done Verification)
*(Harus melampirkan minimal salah satu bukti sebelum status diubah ke Done)*
- [ ] Link Pull Request (PR) yang sudah diapprove & dimerge.
- [ ] Link build staging yang sukses & passing unit tests.
- [ ] Bukti test result / QA sign-off (screenshot/log/automation report).
- [ ] Verifikasi acceptance criteria terpenuhi di environment staging.
```

---

## 3. Risk Register (Pemantauan Risiko & Isu)

```markdown
# Risk & Issue Register: [Nama Proyek]

**Terakhir Diperbarui:** YYYY-MM-DD | **PM Pengelola:** [Nama PM]

### Matriks Skoring:
- **Likelihood (L):** 1 (Sangat Jarang) s.d. 5 (Hampir Pasti)
- **Impact (I):** 1 (Sangat Ringan) s.d. 5 (Kritis/Bencana)
- **Skor Risiko:** $L \times I$ | **Tingkat:** 🔴 Kritis (15-25), 🟠 Tinggi (10-14), 🟡 Sedang (5-9), 🟢 Rendah (1-4)

| ID | Tipe | Deskripsi Risiko / Hambatan | Penyebab / Trigger | L | I | Skor | Tingkat | Rencana Mitigasi / Tindakan | PIC | Status |
|:---|:---:|:---|:---|:---:|:---:|:---:|:---:|:---|:---:|:---:|
| R-01 | Risk | Vendor payment gateway lambat verifikasi sandbox | SLA vendor 5 hari kerja | 4 | 4 | 16 | 🔴 Kritis | Siapkan mock response server lokal untuk unblock dev frontend | @Backend | Open |
| R-02 | Risk | Perubahan requirement mendadak dari stakeholder bisnis | Ekspektasi fitur tambahan | 3 | 3 | 9 | 🟡 Sedang | Terapkan Change Request form; lindungi sprint berjalan | @PM | Open |
| I-01 | Issue | Build staging crash akibat incompatible dependency | Upgrade library X v2.0 | 5 | 4 | 20 | 🔴 Kritis | Revert commit upgrade; kunci dependency version | @DevOps | In Progress |
```

---

## 4. Weekly Status Report (Transparan & Berbasis Bukti)

```markdown
# Weekly Status Report: [Nama Proyek]

**Periode:** Minggu ke-[X] (DD/MM/YYYY - DD/MM/YYYY)  
**Project Manager:** [Nama PM]  
**Project Owner:** [Nama Sponsor]  
**Overall Health:** 🟢 On Track | 🟡 At Risk | 🔴 Delayed / Critical  

---

### 1. Status Ringkas Eksekutif (2-3 Kalimat)
[Rangkuman padat dan faktual mengenai capaian minggu ini, kesehatan milestone terdekat, serta keputusan mendesak yang dibutuhkan dari stakeholder.]

### 2. Capaian Minggu Ini (Progress Selesai)
- [x] [Deliverable/Milestone A]: [Hasil konkret, e.g. Schema DB dan Endpoint Auth telah selesai dan lolos code review]
- [x] [Deliverable/Milestone B]: [UAT Modul Pembayaran Tahap 1 disetujui @BusinessOwner]

### 3. Target Minggu Depan (Next Milestones)
- [ ] [Target 1]: [Deskripsi deliverable & target tanggal]
- [ ] [Target 2]: [Deskripsi deliverable & target tanggal]

### 4. Deviasi terhadap Baseline Rencana
- **Status Jadwal:** [Tepat Waktu / Terlambat X hari]
- **Penyebab Deviasi:** [Jelaskan fakta penyebab, jangan menyalahkan asumsi]
- **Forecast Tanggal Selesai Baru:** YYYY-MM-DD *(jika terjadi pergeseran)*

### 5. Risiko & Hambatan Aktif (Blockers)
| ID | Deskripsi Hambatan | Dampak terhadap Jadwal/Scope | Rencana Solusi / Eskalasi | PIC | Target Selesai |
|---|---|---|---|---|---|
| B-01 | Akses API staging belum diberikan mitra | Frontend tertahan 2 hari | Eskalasi ke VP Kemitraan hari ini | @PM | YYYY-MM-DD |

### 6. Keputusan yang Dibutuhkan dari Stakeholder
1. **Keputusan 1:** [Deskripsi pilihan keputusan, dampak trade-off, dan batas waktu keputusan] - **Deadline: YYYY-MM-DD**
```

---

## 5. Change Request (Kontrol Perubahan Scope / Timeline)

```markdown
# Change Request Form: [CR-XXX] [Judul Perubahan]

**ID Perubahan:** CR-[XXX]  
**Nama Proyek:** [Nama Proyek]  
**Pemohon:** [Nama & Divisi Pemohon]  
**Tanggal Pengajuan:** YYYY-MM-DD  
**Status:** Diajukan / Dianalisis / Disetujui / Ditolak / Ditunda  

---

### 1. Deskripsi Perubahan
- **Apa yang ingin diubah?** [Detail perubahan fitur, scope, flow, atau arsitektur]
- **Alasan Perubahan:** [Mengapa perubahan ini diperlukan? Regulasi baru / insight user / error bisnis]
- **Nilai Bisnis yang Diharapkan:** [Manfaat penambahan atau perubahan ini]

### 2. Analisis Dampak (Triple Constraints Impact)
- **Dampak terhadap Scope:** [Fitur tambahan yang masuk atau fitur yang harus dikeluarkan]
- **Dampak terhadap Jadwal:** [Penambahan waktu pengerjaan, pergeseran milestone, delay X hari]
- **Dampak terhadap Kapasitas & Biaya:** [Kebutuhan jam kerja dev, server cost, pihak ketiga]
- **Dampak terhadap Kualitas & Risiko:** [Potensi regresi bug, risiko keamanan, kebutuhan re-testing]
- **Dependensi Baru:** [Apakah memunculkan dependensi ke tim lain atau sistem baru?]

### 3. Alternatif Solusi
- *Opsi 1 (Direkomendasikan PM):* [Deskripsi kompromi terbaik, e.g. rilis di Phase 2 setelah MVP]
- *Opsi 2:* [Deskripsi opsi trade-off, e.g. pangkas fitur Y untuk mengakomodasi fitur baru ini tanpa memundurkan deadline]

### 4. Rekomendasi PM
> [Rekomendasi objektif PM dengan mempertimbangkan kapasitas, timeline, dan komitmen rilis]

### 5. Lembar Keputusan & Persetujuan
- **Pihak yang Berwenang:** [Product Owner / Project Sponsor]
- **Keputusan:** [ ] Disetujui Penuh  |  [ ] Disetujui Bersyarat  |  [ ] Ditolak  |  [ ] Ditunda ke Fase Berikutnya
- **Catatan Keputusan:** [Alasan penetapan keputusan]
- **Tanda Tangan & Tanggal:** [Nama Pengambil Keputusan] (YYYY-MM-DD)
```

---

## 6. Decision Log (Pencatatan Keputusan Penting)

```markdown
# Project Decision Log: [Nama Proyek]

| ID | Tanggal | Topik Keputusan | Konteks & Alasan | Opsi yang Dipertimbangkan | Keputusan Akhir | Pengambil Keputusan | Dampak & Tindak Lanjut |
|:---|:---:|:---|:---|:---|:---|:---|:---|
| DEC-01 | YYYY-MM-DD | Pemilihan Protokol Komunikasi EDC | Perlu integrasi terminal pembayaran kasir | Opsi A: Serial USB<br>Opsi B: TCP/IP Ethernet | Opsi B (TCP/IP) | @TechLead & @HeadOfProduct | Driver TCP/IP diimplementasi di sprint 2; revisi task backend |
| DEC-02 | YYYY-MM-DD | Pemangkasan Scope Fase 1 | Waktu QA sisa 3 hari sebelum demo investor | Opsi A: Tunda rilis 1 minggu<br>Opsi B: Tunda fitur ekspor CSV | Opsi B (Tunda CSV) | @ProductOwner | Fitur ekspor CSV dipindah ke Backlog Fase 1.1 |
```

---

## 7. Project Closure & Evaluation Report (Gate 3 Closed)

```markdown
# Project Closure Report: [Nama Proyek]

**ID Proyek:** PRJ-[XXX]  
**Project Manager:** [Nama PM]  
**Project Owner / Sponsor:** [Nama Sponsor]  
**Tanggal Penutupan Resmi:** YYYY-MM-DD  
**Status Proyek:** Selesai Sukses / Selesai Sebagian / Dibatalkan  

---

### 1. Ringkasan Pencapaian terhadap Tujuan Awal
- **Tujuan Awal Proyek:** [Deskripsi tujuan awal]
- **Hasil Bisnis Awal yang Terukur:** [Capaian metrik keberhasilan, data penggunaan hari ke-1 s.d. 14]
- **Tingkat Keberhasilan:** [Tercapai Penuh / Tercapai Sebagian / Belum Terlihat]

### 2. Rekonsiliasi Deliverables
- **Deliverables yang Berhasil Diselesaikan:**
  - [x] [Deliverable 1] - Diterima oleh [@Stakeholder] pada YYYY-MM-DD
  - [x] [Deliverable 2] - Diterima oleh [@Stakeholder] pada YYYY-MM-DD
- **Scope yang Tidak Selesai / Ditunda:**
  - [-] [Fitur X] - Dialihkan ke Backlog Sprint Q1 dengan persetujuan [@PO]

### 3. Perbandingan Rencana (Baseline) vs Realisasi
| Aspek | Rencana (Baseline) | Realisasi Aktual | Variansi / Keterangan |
|---|---|---|---|
| **Tanggal Mulai** | YYYY-MM-DD | YYYY-MM-DD | On Schedule |
| **Tanggal Rilis** | YYYY-MM-DD | YYYY-MM-DD | Delay 4 hari karena issue sandbox payment |
| **Effort / Mandays** | 40 Mandays | 44 Mandays | Variansi +10% akibat bug fixing |
| **Defect Escapes** | 0 Bug Kritis | 0 Bug Kritis, 2 Bug Minor | Diterima oleh QA |

### 4. Serah Terima Operasional (Operational Handoff)
- [x] Dokumentasi teknis & arsitektur tersimpan di [Link Wiki/Repo].
- [x] SOP penggunaan operasional telah disosialisasikan ke tim CS/Ops.
- [x] PIC pemeliharaan rutin pascarilis dialihkan kepada [@Nama/Tim].

### 5. Lessons Learned (Retrospektif)
- **Apa yang berjalan sangat baik (What went well):**
  - [Poin positif alur kerja, komunikasi, atau teknologi]
- **Apa yang menjadi kendala / hambatan (What could be improved):**
  - [Bottleneck atau kendala yang sempat memperlambat tim]
- **Tindakan Perbaikan untuk Proyek Berikutnya (Actionable Takeaways):**
  - [Perbaikan proses SOP/testing/komunikasi untuk diterapkan di masa depan]

### 6. Tanda Tangan Penerimaan Akhir (Formal Sign-Off)
- **Project Sponsor:** [Nama & Jabatan] — Tanggal: YYYY-MM-DD
- **Project Manager:** [Nama PM] — Tanggal: YYYY-MM-DD
```
