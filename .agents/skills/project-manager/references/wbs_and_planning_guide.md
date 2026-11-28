# Work Breakdown Structure (WBS) & Planning Guide

Panduan operasional dalam menyusun dekomposisi pekerjaan, pemetaan dependensi, estimasi waktu, dan jalur kritis (Critical Path).

---

## 1. Prinsip Utama Work Breakdown Structure (WBS)

WBS adalah dekomposisi hierarkis dari total cakupan pekerjaan yang harus dilaksanakan oleh tim proyek untuk mencapai tujuan proyek dan menghasilkan deliverable yang disepakati.

### Aturan Emas WBS:
1. **The 100% Rule:** WBS harus mencakup 100% pekerjaan yang didefinisikan dalam scope proyek (termasuk dokumentasi, QA, dan deployment), tidak lebih dan tidak kurang.
2. **Mutually Exclusive:** Setiap elemen pekerjaan di level yang sama tidak boleh saling tumpang tindih (*no duplicate work*).
3. **Fokus pada Deliverable (Bukan Aktivitas Semata):** Ujung dari setiap cabang hierarki adalah hasil kerja konkret yang dapat diverifikasi (*tangible outcome*).
4. **Aturan 8/80 (Ukuran Task):** Sebuah work package (task terendah) idealnya memiliki estimasi durasi tidak kurang dari 8 jam dan tidak lebih dari 80 jam kerja. Jika lebih dari 80 jam, pecah lagi menjadi subtask.

---

## 2. Struktur Dekomposisi WBS

```text
Level 1: Proyek Utama (e.g., Aplikasi Rental Mobil v1.0)
  ├── Level 2: Fase / Modul (e.g., Fase 1: Modul Autentikasi & Profil)
  │     ├── Level 3: Deliverable / Feature (e.g., Registrasi User & Verifikasi KYC)
  │     │     ├── Level 4: Work Package / Task (e.g., Endpoint upload KTP)
  │     │     └── Level 4: Work Package / Task (e.g., Integrasi OCR AI)
  └── Level 2: Fase / Modul (e.g., Fase 2: Katalog & Booking Mobil)
        ├── Level 3: Deliverable / Feature (e.g., Pencarian & Filter Armada)
        └── Level 3: Deliverable / Feature (e.g., Alur Pemesanan & Pembayaran)
```

---

## 3. Jalur Kritis (Critical Path Method - CPM) & Dependensi

Memahami dependensi antar-task adalah kunci dalam mencegah keterlambatan tak terduga.

### 4 Jenis Ketergantungan (Task Dependencies):
- **Finish-to-Start (FS):** Task B tidak bisa dimulai sebelum Task A selesai. *(Paling umum: Misal, Slicing UI menunggu Desain Figma selesai).*
- **Start-to-Start (SS):** Task B bisa dimulai bersamaan ketika Task A dimulai. *(Misal, Pembuatan test case dimulai bersamaan dengan koding backend).*
- **Finish-to-Finish (FF):** Task B tidak bisa selesai sebelum Task A selesai. *(Misal, Dokumentasi API selesai bersamaan dengan finalisasi API).*
- **Start-to-Finish (SF):** Task B tidak bisa selesai sebelum Task A dimulai. *(Jarang digunakan).*

### Mengidentifikasi Critical Path:
- **Jalur Kritis (Critical Path):** Urutan task berurutan terpanjang dari awal proyek hingga selesai yang memiliki zero float (slack time = 0).
- **Aturan PM:** Keterlambatan satu hari saja pada task yang berada di Jalur Kritis akan memundurkan tanggal rilis proyek secara keseluruhan satu hari.
- **Fokus Pengawasan:** Berikan 80% perhatian monitoring pada task-task yang berada di Critical Path.

---

## 4. Teknik Estimasi Durasi & Effort

### A. Metode T-Shirt Sizing & Story Points (Agile)
Cocok untuk fase inisiasi dan perencanaan sprint:

| Size | Story Points | Estimasi Jam Kerja | Karakteristik |
| :---: | :---: | :---: | :--- |
| **XS** | 1 | 2 - 4 Jam | Task sepele, minim ketidakpastian (misal: perbaikan label teks). |
| **S** | 2 - 3 | 4 - 8 Jam | Perubahan kecil, pola implementasi sudah jelas. |
| **M** | 5 | 2 - 3 Hari | Fitur standar dengan integrasi komponen yang sudah ada. |
| **L** | 8 | 4 - 6 Hari | Fitur kompleks, ada dependensi ke modul lain, butuh testing menyeluruh. |
| **XL** | 13+ | > 7 Hari | Terlalu besar! **Wajib dipecah (breakdown)** menjadi beberapa task terpisah. |

---

### B. Metode PERT (Program Evaluation and Review Technique)
Cocok untuk estimasi dengan tingkat ketidakpastian teknis yang tinggi (menggunakan 3 titik estimasi):

$$\text{Expected Duration } (E) = \frac{O + 4M + P}{6}$$

- **$O$ (Optimistic):** Estimasi waktu tercepat jika semua berjalan sempurna tanpa hambatan.
- **$M$ (Most Likely):** Estimasi waktu paling realistis dalam kondisi kerja normal.
- **$P$ (Pessimistic):** Estimasi waktu terburuk jika terjadi hambatan teknis berat.

#### Contoh Kasus:
- Integrasi Payment Gateway:
  - $O = 2$ hari
  - $M = 4$ hari
  - $P = 10$ hari
  - $E = \frac{2 + (4 \times 4) + 10}{6} = \frac{28}{6} \approx 4.7 \text{ hari}$

---

## 5. Manajemen Buffer (Penyangga Waktu)

Jangan pernah merencanakan jadwal dengan asumsi efisiensi 100%. Terapkan penyangga waktu strategis:

1. **Project Buffer:** Tambahkan buffer sebesar 15% - 20% dari total estimasi proyek di akhir jadwal sebelum komitmen tanggal go-live eksternal.
2. **Feeding Buffer:** Tambahkan buffer kecil pada jalur non-kritis yang bermuara ke jalur kritis untuk mencegah keterlambatan jalur non-kritis menggeser jalur kritis.
3. **Capacity Buffer:** Hitung kapasitas kerja efektif engineer di angka 75% - 80% (sekitar 6 jam kerja fokus per hari dari total 8 jam), menyisakan 2 jam untuk standup, review PR, rapat koordinasi, dan gangguan tak terduga.
