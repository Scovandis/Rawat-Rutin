# Project Status Reporting Templates

Kumpulan template laporan proyek standar untuk berbagai kebutuhan stakeholder, mulai dari laporan harian tim hingga laporan eksekutif.

---

## 1. Weekly Project Status Report (Standard)

Gunakan template ini untuk laporan mingguan kepada project sponsor dan stakeholder utama.

```markdown
# [Project Name] - Weekly Status Report
**Period:** Week [X] (DD/MM/YYYY - DD/MM/YYYY)
**Project Manager:** [Nama PM]
**Overall Health:** 🟢 On Track | 🟡 At Risk | 🔴 Critical

---

### Executive Summary
[Rangkuman 2-3 kalimat mengenai progres minggu ini, apakah milestone tercapai, dan fokus utama untuk minggu depan.]

---

### 1. Key Metrics & Progress
- **Target Deadline:** [DD/MM/YYYY]
- **Current Milestone:** [Milestone Name] (Target: [DD/MM/YYYY])
- **Overall Completion:** [XX]%
- **Budget / Resource Burn:** [XX]% (Dalam batas wajar / Overspent)

---

### 2. Deliverables Status
| Deliverable / Task | PIC | Target Date | Actual / Forecast | Status | Catatan |
| :--- | :--- | :--- | :--- | :---: | :--- |
| Desain Wireframe Checkout | @Desainer | 10/10/2026 | 10/10/2026 | ✅ Done | Disetujui tim produk |
| Integrasi Payment Gateway API | @Backend | 15/10/2026 | 18/10/2026 | 🟡 In Progress | Delay 3 hari akibat sandbox webhook |
| Implementasi Halaman Dashboard | @Frontend | 20/10/2026 | 20/10/2026 | ⏳ Planned | Menunggu API selesai |

---

### 3. Blockers & Issues (Current)
| ID | Issue Description | Root Cause | Impact | Action Required | Owner | Target Solved |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| ISS-01 | Webhook payment sering timeout di staging | Rate limit dari vendor staging | Testing terhambat | Minta whitelist IP ke support vendor | @Backend | 12/10/2026 |

---

### 4. Risks & Watchlist (Potential)
| ID | Risk Description | Probability (1-5) | Impact (1-5) | Score | Mitigation Plan | Owner |
| :--- | :--- | :---: | :---: | :---: | :--- | :--- |
| RSK-01 | Review App Store berpotensi ditolak karena guideline baru | 3 | 4 | 12 | Jalankan pre-submission audit di week 3 | @MobileLead |

---

### 5. Decisions Needed from Stakeholders
- [ ] **Keputusan #1:** Persetujuan pemindahan jadwal rilis beta dari 25 Okt ke 28 Okt untuk mengakomodasi regression test. (Dibutuhkan paling lambat: 14/10/2026).

---

### 6. Next Week Priorities (Upcoming Focus)
1. Selesaikan integrasi payment webhook dan verifikasi unit test.
2. Memulai slicing UI dashboard di mobile app.
3. Melakukan internal demo untuk fitur registrasi dan KYC.
```

---

## 2. Daily Standup / Quick Sync Update

Gunakan template ringkas ini untuk update harian di Slack/Teams atau catatan standup meeting.

```markdown
**[Project Name] Daily Sync - [DD/MM/YYYY]**

🟢 **Yesterday's Accomplishments:**
- [@Alex] Merged PR #104 (Schema migration user table).
- [@Budi] Completed Figma high-fidelity for booking flow.

🔵 **Today's Focus:**
- [@Alex] Implementasi endpoint POST /v1/rental/booking.
- [@Budi] Handover aset dan icon ke mobile dev.

🔴 **Blockers / Impediments:**
- [@Alex] Belum menerima API key untuk maps geocoding dari vendor. (@PM to follow up).

⚠️ **Notes / Attention:**
- Freeze code untuk staging release pukul 17.00 WIB hari ini.
```

---

## 3. Executive / Steering Committee Flash Report

Format ultra-ringkas satu halaman khusus untuk C-level dan Director.

```markdown
# [Project Name] - Executive Flash Report
**Date:** [DD/MM/YYYY] | **PM:** [Nama PM]
**Status:** 🟢 ON TRACK (Deviasi jadwal: 0 hari | Budget variance: -2%)

### 🎯 Key Highlights:
1. **Milestone 2 (Core Engine) tercapai 100%** sesuai jadwal per 05/10/2026.
2. User Acceptance Testing (UAT) gelombang pertama dimulai hari ini dengan 20 peserta beta.
3. Kesiapan peluncuran publik saat ini berada di angka **75%**.

### ⚠️ Top Strategic Risks:
- **Ketergantungan Izin Regulasi:** Dokumen sertifikasi keamanan saat ini sedang ditinjau auditor eksternal. Diperkirakan selesai dalam 5 hari kerja (tidak menggeser target rilis publik).

### 📝 Action / Decision Required from Leadership:
- Konfirmasi tanggal resmi peluncuran produk dan persetujuan alokasi anggaran kampanye marketing sebelum tanggal 18/10/2026.
```

---

## 4. Issue & Blocker Escalation Note

Gunakan format ini ketika terjadi hambatan kritis yang membutuhkan intervensi mendesak dari manajemen atau pihak luar tim.

```markdown
🚨 **ESCALATION NOTICE: [Nama Masalah / Proyek]**
**Date:** [DD/MM/YYYY HH:MM]
**Urgency:** HIGH / CRITICAL
**Impacted Milestone:** [Milestone yang terancam gagal]

### 1. Masalah yang Terjadi (The Blocker)
[Jelaskan apa masalahnya secara spesifik dan faktual].

### 2. Dampak terhadap Proyek (The Impact)
- Timeline: Berpotensi menunda go-live selama [X] hari/minggu.
- Biaya / Resource: Menahan pekerjaan [X] developer selama [Y] jam.

### 3. Upaya yang Sudah Dilakukan (What Was Tried)
- Tim teknis telah mencoba workaround X, namun terkendala Y.
- Komunikasi dengan vendor telah dilakukan per tanggal Z namun belum ada respon.

### 4. Bantuan / Keputusan yang Dibutuhkan (The Ask)
- Mohon [Nama Pejabat / Pihak Terkait] untuk menghubungi kontak C-Level vendor X guna mempercepat approval akun produksi.
```
