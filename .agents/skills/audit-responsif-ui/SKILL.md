---
name: audit-responsif-ui
description: Audit dan perbaikan responsivitas UI aplikasi Flutter (Widgets & Screens). Menangani pengujian layar kecil (HP 320dp/360dp), font scaling ekstrem (TextScaler 130%-200%), RenderFlex overflow, keyboard overlap (viewInsets), rotasi landscape, dan adaptasi tablet. Menyediakan analisis statis pola widget berisiko, pengujian via Flutter Widget Preview / Widget Test maupun langsung di perangkat via ADB (wm size, wm density, font_scale), resep perbaikan Flutter teruji, serta format laporan matematis terstandarisasi. Gunakan saat user mengetik "/audit-responsif-ui", meminta audit responsivitas layar, atau menguji UI pada berbagai ukuran layar.
---

# SKILL: AUDIT RESPONSIF UI — Playbook Audit & Perbaikan Tampilan Flutter

Skill ini adalah standar operasional dan panduan eksekusi untuk menganalisis, menguji, dan memperbaiki ketahanan responsivitas antarmuka (UI/UX) pada aplikasi **Flutter**.

Tujuan utama skill ini adalah menjamin UI **bebas `RenderFlex overflowed`, tidak pernah pecah, tidak terpotong (*clipped*), tidak saling tumpang tindih (*overlap*), dan tidak terkubur oleh keyboard**, terutama pada kondisi ekstrem (layar sempit `320x568`, skala teks aksesibilitas `1.3x`–`2.0x`, orientasi *landscape*, dan *tablet*).

---

## 1. Parameter Eksekusi

Saat skill ini diaktifkan (misalnya via `/audit-responsif-ui [parameter]`), tentukan atau konfirmasikan 4 dimensi parameter berikut:

| Parameter | Pilihan | Default | Deskripsi |
| :--- | :--- | :--- | :--- |
| **Mode** | `analisa` \| `perbaiki` | `analisa` | `analisa`: Hanya memetakan masalah, menghitung ruang layout, dan membuat laporan.<br>`perbaiki`: Langsung mengedit kode Widget Dart, verifikasi `flutter analyze` & test. |
| **Cakupan Layar** | `all` \| `<NamaScreen/Widget>` | `all` | Menentukan layar/komponen target di `lib/features/*/presentation/` atau `lib/core/widgets/`. |
| **Ukuran Target** | `320dp` \| `360dp` \| `font_large` \| `keyboard` \| `landscape` \| `tablet` | `320dp, font_large, keyboard` | Kondisi constraint spesifik yang ingin diuji. |
| **Jenis Uji** | `statis` \| `preview_test` \| `perangkat` | `statis` | `statis`: Analisis statis pohon Widget Dart.<br>`preview_test`: Uji multi-ukuran via `@Preview` / `WidgetTester`.<br>`perangkat`: Simulasi langsung di HP/emulator via ADB. |

---

## 2. Langkah Analisis (Audit Methodology — Flutter)

### A. Peta Proyek (Project Mapping)
1. **Identifikasi Struktur Layar**: Periksa seluruh `screens/` dan `widgets/` di `lib/features/` serta komponen bersama di `lib/core/widgets/`.
2. **Adaptabilitas Layar & Breakpoints**:
   - Cek penggunaan `LayoutBuilder`, `MediaQuery.sizeOf(context)`, atau `SliverGridDelegateWithMaxCrossAxisExtent` (dibanding `crossAxisCount` statis yang sempit di HP 320dp atau terlalu lebar di tablet).
3. **Keyboard & Safe Area**:
   - Cek apakah `Scaffold` mempertahankan `resizeToAvoidBottomInset: true` (default) dan apakah *BottomSheet*/Dialog memperhitungkan `MediaQuery.viewInsetsOf(context).bottom`.
   - Cek penggunaan `SafeArea` pada layar tanpa `AppBar` atau pada *sticky bottom bar* agar tidak tertutup *notch/Dynamic Island* maupun *home gesture bar*.

---

### B. Daftar Pola Kode Berisiko di Flutter (Static Code Inspection)

Gunakan pencarian regex/grep pada folder `lib/` untuk menemukan potensi cacat tampilan:

| Pola Kode Flutter | Lokasi Target | Alasan Risiko Tinggi |
| :--- | :--- | :--- |
| `Row(` berisi `Text(` tanpa `Expanded` / `Flexible` | `screens/`, `widgets/` | Pemicu nomor #1 **`RenderFlex overflowed by X pixels on the right`** saat teks panjang atau `TextScaler` diperbesar. |
| `SizedBox(height: ...)` / `Container(height: ...)` membungkus `Text` atau `Column` berisi teks | Card, Banner, Grid item | Tinggi kontainer dikunci mati. Saat font sistem disetel 150%–200%, teks akan mengalami *bottom overflow* atau terpotong kasar. |
| `width: [0-9]+` statis pada `ElevatedButton` / `FilledButton` / `Chip` | Tombol & Badge | Teks terjemahan atau font besar akan terpotong atau meluber dari tombol. Gunakan `constraints: BoxConstraints(minWidth: ...)` sebagai gantinya. |
| `Text(` dengan `maxLines:` tanpa `overflow: TextOverflow.ellipsis` | Seluruh Widget `Text` | Teks panjang terpotong buntung tanpa elipsis (`...`), membingungkan pengguna. |
| `Column(` dengan banyak anak tanpa `SingleChildScrollView` / `ListView` / `CustomScrollView` | Form Input, Dialog, Layar pendek / Landscape | Begitu keyboard muncul atau layar dirotasi *landscape*, ruang vertikal habis dan langsung memicu *yellow-black striped overflow*. |
| `GridView.count(crossAxisCount: 2, childAspectRatio: ...)` dengan rasio tinggi tetap | Dashboard / Katalog Kartu | `childAspectRatio` mengunci tinggi kartu sebagai rasio dari lebar layar. Di layar 320dp + font 150%, kartu menjadi terlalu pendek dan isinya *overflow* vertikal! |
| `IconButton` kustom / `GestureDetector` pada `Icon(size: 16..20)` tanpa padding minimum | Action Icons | Melanggar standar aksesibilitas area sentuh minimal `48x48 dp`. |

---

### C. Pola Kritis yang Wajib Dibaca Manual (*Human-Eye Verification*)

1. **Nama Barang + Chip Status Sebaris (`Row` Collision)**:
   - *Kasus*: Judul item perawatan berdampingan dengan `Chip` status jatuh tempo di dalam `Row`.
   - *Solusi*: Bungkus judul dalam `Expanded(child: Text(..., maxLines: 1, overflow: TextOverflow.ellipsis))`, biarkan `Chip` mengambil ukuran intrinsiknya dengan jarak `const SizedBox(width: 8)`.
2. **AppBar Title + Banyak `actions` Icons**:
   - *Kasus*: Tombol Back + Judul panjang + 3 `IconButton` di `AppBar.actions`.
   - *Cacat*: Di layar 320dp (`320 - 56 - (3 * 48) = 120dp` tersisa!), judul hanya muat beberapa huruf.
3. **Dua Kartu Ringkasan Sebaris (*Equal Height Summary Cards*)**:
   - *Kasus*: Dua `Card` di dalam `Row` diberi `SizedBox(height: 110)` agar sama tinggi.
   - *Cacat*: Pecah saat `TextScaler` 1.5x. Gunakan `IntrinsicHeight` (untuk baris tunggal non-list) atau biarkan tinggi dinamis dengan `constraints: const BoxConstraints(minHeight: 96)`.
4. **Modal BottomSheet Form Input Tertutup Keyboard**:
   - *Kasus*: `showModalBottomSheet` berisi `TextField` dan tombol Simpan tanpa `isScrollControlled: true` dan tanpa padding `MediaQuery.viewInsetsOf(context).bottom`.
   - *Cacat*: Input bawah & tombol Simpan tertutup penuh oleh keyboard virtual.

---

## 3. Format Laporan Standar

Setiap hasil audit wajib dilaporkan dengan struktur berikut:

```markdown
# 📋 LAPORAN AUDIT RESPONSIVITAS UI FLUTTER: [Nama Screen / Seluruh Aplikasi]

## 1. Kesimpulan Eksekutif
[Ringkasan 2–3 kalimat mengenai kelayakan tampilan, skor adaptabilitas layar, dan risiko `RenderFlex overflow` yang ditemukan.]

## 2. Hal yang Sudah Baik
- [Poin apresiasi penggunaan `Expanded`/`Flexible`, `SafeArea`, scrolling, atau `LayoutBuilder` yang sudah rapi.]

## 3. Temuan Masalah (Diurutkan dari Dampak Terbesar)

### [STATUS] [SEVERITY: P1/P2/P3] [Judul Temuan]
- **Status Validasi**: `[BERISIKO]` (analisis statis) ATAU `[TERBUKTI]` (terbukti via Widget Test / Widget Preview / ADB).
- **Lokasi Kode**: [nama_file.dart#L10-L25](file:///path/to/nama_file.dart#L10-L25)
- **Kondisi Terpicu**: Layar 320dp / Font 150% (`TextScaler.linear(1.5)`) / Keyboard Terbuka / Landscape.
- **Hitungan Lebar/Tinggi Kasar (Math Proof)**:
  $$\text{Lebar Layar (320dp)} - \text{Padding Horizontal (32dp)} - \text{Chip Status (104dp)} = \text{Sisa Ruang (184dp)}$$
  `Text` tanpa `Expanded` meminta `240dp` saat font 130% $\implies$ **`RenderFlex overflowed by 56 pixels on the right`**.
- **Rekomendasi Solusi**: [Solusi kode Widget Flutter yang ringkas dan konkret].
```

---

## 4. Resep Perbaikan Flutter Teruji (Battle-Tested Recipes)

### Resep 1: Baris Teks Elastis + Badge/Nominal Kanan (`Row` Anti-Overflow)
```dart
Row(
  children: [
    Expanded(
      child: Text(
        item.name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.titleMedium,
      ),
    ),
    const SizedBox(width: 8),
    Chip(label: Text(item.statusLabel)),
  ],
)
```

### Resep 2: BottomSheet Form Anti-Terkubur Keyboard
```dart
showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, bottomInset + 16),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Field input & Primary CTA
          ],
        ),
      ),
    );
  },
);
```

### Resep 3: Kartu Statistik Berjajar Tanpa Tinggi Kaku
```dart
IntrinsicHeight(
  child: Row(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(child: SummaryCard(title: 'Perlu Servis', count: '3')),
      const SizedBox(width: 12),
      Expanded(child: SummaryCard(title: 'Kondisi Aman', count: '12')),
    ],
  ),
)
```

### Resep 4: Verifikasi Otomatis via `@Preview` & `flutter test` (Tanpa Emulator Berat!)
Tambahkan `@Preview` ekstrem atau *widget test* ukuran kecil + font besar untuk membuktikan bebas `RenderFlex overflow`:
```dart
// Di Widget Preview (Flutter 3.50+):
@Preview(
  name: 'Stress Test 320dp + Font 150%',
  group: 'Responsive Audit',
  size: Size(320, 568),
  textScaleFactor: 1.5,
)
Widget smallScreenLargeFontPreview() => homeScreenPreview();
```
Atau di `test/` menggunakan `WidgetTester`:
```dart
testWidgets('Tidak overflow pada layar 320x568 dengan font 1.5x', (tester) async {
  tester.view.physicalSize = const Size(320, 568);
  tester.view.devicePixelRatio = 1.0;
  tester.platformDispatcher.textScaleFactorTestValue = 1.5;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
    tester.platformDispatcher.clearTextScaleFactorTestValue();
  });

  await tester.pumpWidget(const MyApp());
  expect(tester.takeException(), isNull);
});
```

---

## 5. Playbook Pengujian Perangkat Fisik Android (ADB Device Testing)

Jika melakukan validasi langsung di HP Android fisik:

```bash
# 1. Simulasikan layar sempit 320dp
adb shell wm size 720x1560
adb shell wm density 320

# 2. Uji skala font besar (150%)
adb shell settings put system font_scale 1.5

# 3. Ambil screenshot bukti
adb shell screencap -p /sdcard/screen_audit.png
adb pull /sdcard/screen_audit.png ./screen_audit.png

# 4. WAJIB RESET KEMBALI SETELAH TES SELESAI
adb shell wm size reset
adb shell wm density reset
adb shell settings put system font_scale 1.0
```
