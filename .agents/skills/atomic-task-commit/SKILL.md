---
name: atomic-task-commit
description: >-
  Panduan pemecahan task (1 Task = 1 Tujuan Spesifik, Small Scope maksimal 1-2 jam,
  dan aturan One Icon One Commit) serta aturan Git Commit atomik berbasis Conventional Commits
  (feat, fix, refactor, chore) dengan opsional Task ID. Gunakan saat memecah pekerjaan fitur/tiket,
  merencanakan sprint atau backlog, mengubah banyak aset/ikon, melakukan commit perubahan kode,
  atau saat user mengetik "/atomic-task-commit".
---

# SKILL: ATOMIC TASK & COMMIT — Aturan Pemecahan Task dan Git Commit

Skill ini memastikan setiap pekerjaan dipecah menjadi unit task yang kecil, jelas, terisolasi, dan langsung dicatat ke riwayat Git secara atomik menggunakan standar **Conventional Commits** agar riwayat kode bersih dan mudah dilacak saat terjadi bug atau rollback.

---

## 1. Aturan Pemecahan Task (Task Breakdown Rules)

Sebelum mulai menulis atau mengubah kode, pastikan setiap tiket/task (Trello, Jira, GitHub Projects, Linear, maupun checklist kerja lokal) memenuhi tiga kriteria berikut:

1. **1 Task = 1 Tujuan Spesifik**
   - Dilarang menggabungkan dua tujuan yang berbeda dalam satu task atau satu eksekusi pengerjaan sekaligus.
   - *Contoh*: Task **"Membuat halaman Login"** wajib dipisah dari **"Mengubah ikon tombol Home"**.

2. **Aturan `"One Icon, One Commit"` (Khusus Aset & Ikon)**
   - Jika diminta mengubah banyak ikon atau aset sekaligus, pecah menjadi beberapa task kecil berdasarkan halaman atau komponennya.
   - *Contoh*:
     - Task 1: *Update icon header navigation*
     - Task 2: *Update icon footer social media*

3. **Ukuran Kecil (*Small Scope*)**
   - Setiap task harus dapat diselesaikan dalam estimasi maksimal **1–2 jam**.
   - Jika suatu task diperkirakan memakan waktu lebih dari 2 jam atau menyentuh terlalu banyak modul sekaligus, **pecah terlebih dahulu** menjadi beberapa sub-task yang independen sebelum mulai ngoding.

---

## 2. Alur Eksekusi & Aturan Git Commit (Commit Rules)

Ikuti siklus berikut untuk setiap sub-task agar riwayat Git merefleksikan tiap perubahan secara presisi:

### A. Commit Langsung Setelah Selesai 1 Task
- Begitu satu unit task kecil (misalnya pergantian ikon satu komponen atau penambahan satu fungsi/komponen fitur) selesai dikerjakan dan **sudah diuji berjalan baik** (compile/lint/unit test/verifikasi UI), **langsung lakukan commit**.
- **Jangan menunggu hingga akhir hari** atau menumpuk beberapa task selesai menjadi satu commit raksasa.
- Selalu stage file secara eksplisit (`git add <file-terkait>`) agar file perubahan task lain atau file eksperimen tidak ikut terbawa ke commit tersebut.

### B. Standar Penamaan Commit (*Conventional Commits*)
Awali setiap pesan commit dengan tipe perubahan yang sesuai:

| Tipe | Kegunaan | Contoh Pesan Commit |
| :--- | :--- | :--- |
| `feat:` | Penambahan fitur atau komponen fungsional baru | `feat: add dark mode toggle button` |
| `fix:` | Perbaikan bug atau cacat perilaku | `fix: prevent double submit on payment screen` |
| `refactor:` | Perapihan/restrukturisasi kode tanpa mengubah perilaku | `refactor: extract currency formatter helper` |
| `chore:` | Tugas administratif, konfigurasi, atau pergantian aset/ikon | `chore: update navigation bar icons` |

### C. Hubungkan dengan Task ID (Opsional tapi Disarankan)
Jika memakai tracker tiket (Jira, GitHub Projects, ClickUp, Trello, dll.), cantumkan nomor/ID task di awal pesan commit:
- Format: `[TASK-ID] <tipe>: <ringkasan singkat>`
- Contoh: `[TASK-123] chore: update home icon`

---

## 3. Contoh Skenario Penerapan (Do & Don't)

Misalkan permintaan user adalah **mengubah ikon di menu utama sekaligus menambahkan fitur pop-up notifikasi**:

- ❌ **Cara Salah (Digabung dalam 1 task & 1 commit):**
  - Mengerjakan ubah ikon + buat pop-up notifikasi sekaligus, lalu membuat 1 commit besar:  
    `"update icon and add notification popup"`
  - *Dampak*: Riwayat kode sulit ditelusuri bila muncul regresi pada salah satu bagian, serta menyulitkan rollback/cherry-pick parsial.

- ✔️ **Cara Benar (Dipecah & Atomic):**
  1. **Task 1**: *"Update ikon menu utama"* -> selesaikan & verifikasi -> langsung commit:  
     `chore: update main menu icons`
  2. **Task 2**: *"Buat fitur pop-up notifikasi"* -> selesaikan & verifikasi -> langsung commit:  
     `feat: add notification popup component`

---

## 4. Checklist Validasi Cepat Sebelum Commit

1. Apakah perubahan kali ini hanya mewakili **1 tujuan spesifik**?
2. Untuk perubahan ikon/aset massal, apakah sudah dipecah per halaman/komponen (**One Icon, One Commit**)?
3. Apakah perubahan sudah diuji/diverifikasi lulus (`test` / `compile` / cek UI)?
4. Apakah hanya file milik task ini yang masuk staging (`git diff --cached --stat`)?
5. Apakah pesan commit memakai awalan `feat:`, `fix:`, `refactor:`, atau `chore:` (serta `[TASK-ID]` bila tersedia)?
