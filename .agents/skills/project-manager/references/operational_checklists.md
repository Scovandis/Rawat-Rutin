# Checklist Operasional Project Manager Startup

Dokumen ini memuat checklist harian, mingguan, pra-proyek, pra-rilis, dan penutupan proyek yang wajib divalidasi oleh PM.

---

## 1. Checklist Harian (Daily Operational Check)
Tujuan: Memastikan status pekerjaan transparan, mendeteksi hambatan sejak dini, dan menjaga flow eksekusi tim tanpa menciptakan micromanagement.

- [ ] **Review Perubahan Status:** Memeriksa task tracker apakah ada status yang berubah secara tidak wajar atau tanpa bukti penyelesaian.
- [ ] **Validasi Milestone Terdekat:** Memastikan pekerjaan di jalur kritis (critical path) berjalan sesuai timeline komitmen.
- [ ] **Identifikasi & Tangani Blocker:** Menindaklanjuti task yang berstatus *Blocked* dengan segera menghubungi PIC dan mencari solusi.
- [ ] **Tinjau Kebutuhan Keputusan Stakeholder:** Memeriksa apakah ada keputusan tertunda dari Product Owner/Tech Lead yang menghambat tim.
- [ ] **Pantau Dependensi Lintas Tim / Vendor:** Mengecek status integrasi pihak ketiga atau persetujuan departemen lain.
- [ ] **Catat Perubahan Prioritas:** Mendokumentasikan permintaan baru sebelum masuk ke antrean tim.
- [ ] **Eskalasi Cepat:** Melakukan eskalasi ke level pimpinan jika blocker tidak dapat diurai di level operasional tim dalam batas waktu aman.
- [ ] **Update Data Tracker:** Memastikan board kerja mencerminkan kondisi lapangan sebenarnya.

---

## 2. Checklist Mingguan (Weekly Project Review)
Tujuan: Mengukur deviasi terhadap baseline, mengontrol risiko, dan menyelaraskan ekspektasi stakeholder bisnis.

- [ ] **Review Progres terhadap Baseline:** Membandingkan realisasi deliverable dengan rencana jadwal awal.
- [ ] **Perbarui Jadwal & Forecast:** Menyesuaikan perkiraan tanggal rilis jika ada fakta baru tanpa menutupi keterlambatan.
- [ ] **Tinjau Risk Register & Issues:** Mengevaluasi efektivitas rencana mitigasi risiko dan mengupdate skor risiko.
- [ ] **Analisis Kapasitas Tim (Team Load):** Memeriksa beban kerja anggota tim, antrean review PR, dan antrean QA untuk mencegah burnout.
- [ ] **Evaluasi Antrean QA & Integrasi:** Memastikan tidak terjadi penumpukan task yang belum diuji di akhir siklus.
- [ ] **Tinjau Change Requests:** Memastikan setiap perubahan scope memiliki analisis dampak triple constraints yang disetujui.
- [ ] **Update Decision Log:** Memastikan semua keputusan penting minggu ini tercatat rapi beserta alasannya.
- [ ] **Kirim Laporan Stakeholder:** Menyampaikan ringkasan progres berbasis fakta ke pimpinan dan pemilik bisnis.
- [ ] **Sinkronisasi Prioritas Minggu Depan:** Menetapkan fokus pekerjaan sprint/minggu berikutnya bersama tim.
- [ ] **Refleksi Perbaikan Proses:** Mengidentifikasi satu hal kecil yang bisa diperbaiki dalam alur kerja minggu ini.

---

## 3. Checklist Sebelum Proyek Dimulai (Gate 1 & Gate 2 Readiness)
Tujuan: Mencegah proyek berjalan tanpa arah bisnis yang jelas dan memastikan tim siap tempur sebelum alokasi sumber daya penuh.

### Gate 1: Problem Validation
- [ ] Masalah tervalidasi dengan data atau bukti riil (bukan asumsi sepihak).
- [ ] Alasan bisnis dan tujuan keberhasilan (Success Metrics/KPI) terdefinisi secara terukur.
- [ ] Pengguna atau persona yang terdampak telah dipetakan dengan jelas.
- [ ] Solusi yang diusulkan telah dibandingkan dengan minimal 1-2 alternatif solusi lain.
- [ ] Pemilik keputusan bisnis (Business Sponsor / Product Owner) menandatangani validasi masalah.

### Gate 2: Project Readiness (Planning Sign-Off)
- [ ] Batasan **In Scope** dan **Out of Scope** disepakati tertulis.
- [ ] Requirement fungsional, nonfungsional, dan skenario edge cases telah dirinci.
- [ ] Acceptance criteria untuk setiap deliverable utama dapat diuji dan diverifikasi.
- [ ] Estimasi waktu dan kapasitas tim telah divalidasi bersama pelaksana teknis (Engineering & QA).
- [ ] Jadwal, milestone, dependensi kritis, dan jalur kritis (Critical Path) telah dipetakan.
- [ ] Buffer waktu untuk ketidakpastian teknis dan integrasi telah diperhitungkan.
- [ ] Risiko utama telah diidentifikasi beserta rencana mitigasinya di Risk Register.
- [ ] Rencana pengujian (QA), UAT, dan kriteria rilis telah disiapkan.
- [ ] Environment kerja, akses API, dan data testing yang dibutuhkan sudah tersedia.
- [ ] Baseline proyek (Scope, Schedule, Resource, Quality target) telah didokumentasikan.

---

## 4. Checklist Sebelum Rilis (Gate 3: Release Approval)
Tujuan: Memastikan hasil pekerjaan memenuhi standar kualitas tertinggi, aman dari risiko fatal, dan memiliki rencana pemulihan jika terjadi insiden.

- [ ] **Acceptance Criteria Terpenuhi:** Seluruh kriteria penerimaan pada task telah diverifikasi di lingkungan staging.
- [ ] **QA Sign-off:** Proses pengujian regresi dan pengujian fungsional selesai sesuai standar yang disepakati.
- [ ] **Zero Critical Bug:** Tidak ada bug dengan severity Kritis atau Tinggi yang belum diselesaikan (kecuali ada persetujuan risiko formal dari pemangku kepentingan berwenang).
- [ ] **UAT Sign-off:** UAT disetujui dan ditandatangani oleh pemangku kepentingan bisnis atau perwakilan pengguna yang berwenang.
- [ ] **Audit Keamanan & Kepatuhan:** Tidak ada kerentanan keamanan atau pelanggaran privasi data pengguna (khusus fitur pembayaran/transaksi/data pribadi).
- [ ] **Kesiapan Infrastruktur & Database:** Skrip migrasi database sudah diuji di staging dan konfigurasi environment production siap.
- [ ] **Rencana Rollback & Backup:** Prosedur rollback cepat dan titik pemulihan data (backup point) telah disiapkan jika deploy gagal.
- [ ] **Monitoring & Alarms:** Dashboard pemantauan server, log error, dan alarm transaksi siap memantau traffic pascarilis.
- [ ] **Penetapan PIC Siaga (On-Call):** PIC teknis dan operasional yang bertugas memantau pascarilis telah ditentukan.
- [ ] **Komunikasi Rilis:** Catatan rilis (Release Notes) dan panduan pengguna/operasional telah dibagikan ke tim CS/Ops.
- [ ] **Formal Release Approval:** Persetujuan rilis resmi diperoleh dari pemilik rilis (Tech Lead / Head of Product / Release Owner).

---

## 5. Checklist Penutupan Proyek (Project Closure)
Tujuan: Menutup siklus proyek secara resmi, menilai capaian bisnis nyata, mentransfer tanggung jawab operasional, dan mendokumentasikan pelajaran berharga.

- [ ] **Penerimaan Deliverable Resmi:** Seluruh deliverable telah diterima secara resmi oleh sponsor proyek.
- [ ] **Rekonsiliasi Scope:** Scope yang tidak sempat diselesaikan dicatat dan dipindahkan ke backlog dengan persetujuan PO.
- [ ] **Evaluasi Capaian Bisnis Awal:** Mengukur metrik keberhasilan awal (hari ke-7 s.d. 30 setelah rilis).
- [ ] **Finalisasi Dokumentasi:** Dokumentasi teknis, user guide, dan repositori telah diperbarui secara lengkap.
- [ ] **Tindak Lanjut Isu Tersisa:** Seluruh bug minor atau debt teknis yang tersisa memiliki PIC dan jadwal penanganan.
- [ ] **Handoff Operasional:** Tanggung jawab operasional, support level 1/2, dan pemeliharaan rutin resmi dialihkan ke tim operasional.
- [ ] **Sesi Retrospektif (Post-Mortem):** Menyelenggarakan pertemuan retrospektif untuk mengevaluasi apa yang berjalan baik dan apa kendalanya.
- [ ] **Dokumentasi Lessons Learned:** Mencatat pelajaran berharga untuk perbaikan proses proyek startup berikutnya.
- [ ] **Pengarsipan Dokumen Proyek:** Seluruh Project Brief, Decision Log, Change Request, dan Closure Report diarsipkan di wiki tim.
