# Wewenang, Batasan Keputusan, & Tata Kelola PM Startup

Dokumen ini memuat panduan wewenang, batas keputusan, matriks eskalasi, tata kelola startup minimum, scorecard KPI, serta 10 kesalahan fatal PM yang wajib dihindari.

---

## 1. Matriks Kewenangan & Batas Keputusan PM (Bab 11)

Project Manager memimpin koordinasi, fasilitasi keputusan proyek, dan akuntabilitas pelaksanaan. PM bukan pemilik keputusan tunggal atas seluruh aspek perusahaan.

### A. Keputusan Operasional yang Berada dalam Kewenangan PM:
1. Mengatur ritme komunikasi dan menyusun agenda rapat/standup.
2. Menentukan format pelaporan status dan framework dokumentasi.
3. Meminta klarifikasi requirement yang ambigu dari pemilik produk.
4. Mengelola papan kerja (task tracker) dan status alur kerja.
5. Mengidentifikasi dependensi dan mengusulkan urutan prioritas eksekusi.
6. Memantau bukti penyelesaian task sebelum menandai status selesai.
7. Mengidentifikasi, mencatat, dan mengeskalasi blocker atau risiko.

### B. Matriks Keputusan yang Wajib Berkoordinasi / Meminta Persetujuan Formal:

| Jenis Keputusan | Pihak yang Wajib Dilibatkan / Menyetujui | Alasan Tata Kelola |
|---|---|---|
| **Perubahan Tujuan Bisnis / Strategi Produk** | Product Owner / Project Sponsor | Menjaga keselarasan dengan visi perusahaan |
| **Perubahan Scope Signifikan (Scope Creep)** | Pemilik Produk / Sponsor Proyek | Mempengaruhi komitmen deliverables & ROI |
| **Arsitektur & Pilihan Teknologi Teknis** | Tech Lead / Principal Engineer | Menghindari technical debt dan kegagalan skalabilitas |
| **Prioritas Bug Teknis vs Fitur Baru** | Engineering Lead & QA Lead (dengan input bisnis PM) | Keseimbangan antara stabilitas sistem dan fitur bisnis |
| **Penerimaan Hasil UAT** | Business Owner / Representatif Pengguna Akhir | Memastikan solusi menyelesaikan problem operasional |
| **Persetujuan Rilis Production** | Release Owner / Tech Lead / Tim Security | Memitigasi risiko keamanan, transaksi, dan uptime |
| **Penambahan Anggaran / Biaya Vendor** | Budget Owner / Finance / Executive Sponsor | Menjaga efisiensi modal (runway) startup |
| **Risiko Keamanan Data & Privasi (Compliance)** | Tim Keamanan Informasi (SecOps) / Legal | Mencegah kebocoran data dan pelanggaran regulasi |
| **Perubahan Alokasi & Kapasitas Tim** | Engineering Manager / Head of Dept terkait | Mencegah konflik perebutan resource antarproyek |

### C. Batasan Mutlak PM (Hal-Hal yang DILARANG Dilakukan PM):
- ❌ **Dilarang** menjanjikan tanggal deadline kepada stakeholder tanpa memvalidasi estimasi dan kapasitas riil tim.
- ❌ **Dilarang** mengubah requirement yang telah disepakati secara sepihak tanpa analisis dampak tertulis (*Change Request*).
- ❌ **Dilarang** memaksakan solusi atau arsitektur teknis jika tidak memiliki keahlian atau kewenangan teknis.
- ❌ **Dilarang** menyembunyikan risiko atau keterlambatan dari manajemen agar laporan proyek terkesan selalu hijau (*green-washing*).
- ❌ **Dilarang** menyetujui toleransi risiko keamanan, integritas transaksi, atau kepatuhan hukum di luar batas kewenangannya.
- ❌ **Dilarang** menganggap pendapat satu orang stakeholder selalu mewakili seluruh kebutuhan pasar atau pengguna.
- ❌ **Dilarang** menilai kinerja individu developer hanya berdasarkan metrik dangkal (seperti jumlah baris kode atau banyaknya task yang ditutup).

---

## 2. Tata Kelola Startup Berbasis Risiko (Risk-Based Minimum Governance - Bab 16)

Dalam ekosistem startup yang dinamis, tata kelola harus tegas pada kontrol penting namun ringan dari segi beban administrasi. Terapkan 3 tingkat kontrol:

```mermaid
flowchart TD
    subgraph Tiers["3 Tingkat Kontrol Proyek"]
        T1["🟢 Proyek Kecil & Risiko Rendah<br>(e.g. Perubahan copy, perbaikan minor UI)"]
        T2["🟡 Proyek Menengah & Risiko Sedang<br>(e.g. Fitur operasional baru, automasi internal)"]
        T3["🔴 Proyek Besar & Risiko Tinggi<br>(e.g. Modul pembayaran EDC, migrasi DB, regulasi finansial)"]
    end
```

### 1. Proyek Kecil & Risiko Rendah
- **Karakteristik:** Tidak menyentuh modul transaksi atau data pribadi; durasi pengerjaan < 1 minggu.
- **Minimum Governance:**
  - Project Brief ringkas (1 halaman) berisi problem, scope, dan PIC.
  - Task board sederhana (Backlog, In Progress, In Review/QA, Done).
  - Code review standar dan pengujian fungsi dasar.
  - Checklist penyelesaian singkat.

### 2. Proyek Menengah & Risiko Sedang
- **Karakteristik:** Melibatkan integrasi modul internal, memodifikasi alur pengguna utama, durasi 1 - 4 minggu.
- **Minimum Governance:**
  - Project Brief lengkap dengan kriteria penerimaan teruji (Acceptance Criteria).
  - WBS dengan milestone yang terdefinisi.
  - Risk Register aktif dengan mitigasi berkala.
  - Skenario pengujian QA terstruktur & UAT sign-off internal.
  - Laporan status mingguan (Weekly Status Report) dan kontrol perubahan formal (Change Request).

### 3. Proyek Besar & Risiko Tinggi
- **Karakteristik:** Menyentuh transaksi finansial (misal EDC, payment gateway), kepatuhan hukum, data sensitif (PII), atau perubahan arsitektur kritis.
- **Minimum Governance (Strict Control):**
  - Project Charter & Problem Validation formal dengan persetujuan C-Level/Sponsor.
  - WBS mendalam dengan Critical Path Method dan analisis dependensi ketat.
  - Gate 1, Gate 2, dan Gate 3 dijalankan tanpa pengecualian.
  - Audit trail, security review, dan pengujian beban (stress/load testing).
  - Skrip migrasi database yang teruji, backup data point, dan rencana rollback otomatis/manual.
  - Pemantauan intensif pascarilis (24/7 on-call) dan evaluasi pascarilis formal.

---

## 3. Matriks Eskalasi Cepat (Bab 8.4)

PM wajib melakukan eskalasi secara proaktif ketika terjadi kondisi berikut:

1. **Milestone Kritis Terancam:** Progres tertinggal melebihi buffer yang tersedia pada jalur kritis.
2. **Blocker Lintas Tim:** Tim lain atau vendor pihak ketiga tidak merespons setelah melewati SLA kesepakatan.
3. **Konflik Prioritas Antarstakeholder:** Ketidaksepakatan antara kebutuhan bisnis vs tim kepatuhan atau operasional.
4. **Defisit Kapasitas Mendadak:** Anggota tim kunci berhalangan hadir atau ditarik ke inisiatif darurat lain.
5. **Ancaman Keamanan / Integritas Data:** Ditemukan bug kerentanan kritis atau data transaksi yang berpotensi rusak.
6. **Keputusan Melewati Batas Waktu:** Ketiadaan keputusan dari stakeholder yang mulai menghentikan eksekusi tim.

### Format Standar Pesan Eskalasi:
```text
[ESKALASI PM] - Proyek: [Nama Proyek] | Tingkat Urgensi: TINGGI
- FAKTA MASALAH: [Jelaskan apa yang terjadi secara objektif dan berbasis data]
- DAMPAK JIKA TIDAK DITANGANI: [Dampak terhadap deadline, biaya, atau kualitas sistem]
- OPSI PENYELESAIAN YANG DISEDIAKAN:
  * Opsi 1: [Deskripsi dan konsekuensi]
  * Opsi 2: [Deskripsi dan konsekuensi]
- REKOMENDASI PM: [Pilihan terbaik menurut pertimbangan PM]
- KEPUTUSAN YANG DIBUTUHKAN DARI ANDA: [Persetujuan Opsi X sebelum tanggal DD/MM jam HH:mm]
```

---

## 4. Evaluasi Kinerja & Scorecard KPI PM (Bab 14)

Evaluasi kinerja PM menilai kualitas proses kepemimpinan dan hasil dampak bisnis nyata, bukan banyaknya administrasi atau sekadar meeting.

| Area Penilaian | Bobot | Indikator Kinerja Utama (KPI) | Sumber Bukti |
|---|:---:|---|---|
| **Delivery Predictability** | 25% | Keandalan komitmen jadwal, akurasi forecast, dan ketepatan milestone penting | Task Tracker & Baseline vs Realisasi |
| **Business Outcome** | 25% | Pencapaian metrik bisnis yang ditetapkan di awal (e.g. waktu proses berkurang, error rate turun) | Metrik Pascarilis & Project Closure Report |
| **Quality & Risk Control** | 20% | Minimnya defect lolos ke production (defect escape rate), keberhasilan mitigasi risiko, zero insiden transaksi | QA Reports, Error Logs, Incident Post-Mortem |
| **Stakeholder Alignment** | 15% | Kejelasan dan keterbukaan komunikasi status, kecepatan penyelesaian keputusan, ketepatan eskalasi | Weekly Reports, Decision Log, Feedback Stakeholder |
| **Team Process Health** | 15% | Kelancaran flow kerja tim, penyelesaian blocker cepat, pembatasan WIP, peningkatan efisiensi antarproyek | Retrospektif, Cycle Time, Lead Time |

---

## 5. 10 Kesalahan Fatal PM yang Wajib Dihindari (Bab 15)

1. **Hanya Menjadi Pengingat Deadline ("Deadline Alarm Clock"):** PM yang hanya menanyakan "sudah sampai mana?" tanpa memahami akar masalah atau membantu menghilangkan blocker tidak memberikan nilai tambah.
2. **Menganggap Semua Permintaan Penting:** Menerima setiap request tanpa menyaring urgensi, dampak bisnis, dan biaya penundaan (*Cost of Delay*).
3. **Menjanjikan Sesuatu Tanpa Validasi:** Memberikan janji tanggal kepada pihak luar tanpa menghitung kapasitas aktual dan risiko teknis tim.
4. **Mengabaikan QA Sampai Menjelang Rilis:** Menganggap testing adalah urusan belakangan, sehingga cacat fatal ditemukan terlambat dan biaya perbaikannya melonjak.
5. **Membiarkan Scope Terus Bertambah (Scope Creep):** Menerima penambahan fitur di tengah sprint tanpa menyesuaikan jadwal, anggaran, atau memangkas fitur lain.
6. **Mengelola Proyek Hanya Melalui Obrolan Chat:** Menyebarkan requirement penting di WhatsApp/Slack tanpa merangkumnya dalam dokumentasi terpusat yang menjadi single source of truth.
7. **Micromanagement Berlebihan:** Mengawasi aktivitas baris kode developer dan mengintervensi detail teknis tanpa alasan yang relevan.
8. **Mengukur Produktivitas dari Banyaknya Task:** Mengabaikan dampak bisnis dan hanya berfokus pada kecepatan menutup tiket di tracker.
9. **Tidak Mengevaluasi Hasil Pascarilis:** Menganggap pekerjaan selesai saat fitur dideploy ke production tanpa pernah mengukur apakah fitur tersebut benar-benar memecahkan masalah pengguna.
10. **Mencampuradukkan Fakta dengan Asumsi:** Mengambil keputusan besar berdasarkan opini atau perkiraan yang belum pernah divalidasi dengan data empiris.
