---
name: flutter-senior
description: >-
  Standar arsitektur dan kualitas kode Senior Flutter Developer berbasis Feature-First
  Clean Architecture. Mengatur struktur folder standar (core & features: data, domain,
  presentation), aturan ketergantungan satu arah (Pure Dart Domain), isolasi penuh
  antar-fitur, pemisahan logika bisnis dari Widget, immutability (freezed/equatable),
  penanganan error eksplisit tanpa silent catch (Result sealed class / Either fpdart),
  strict linting (analysis_options.yaml), navigasi deklaratif type-safe (go_router),
  serta pemisahan environment & build flavors (dev, staging, prod). Gunakan saat
  merancang arsitektur project Flutter, membuat fitur baru, merefaktor kode, atau
  melakukan audit/code review aplikasi Flutter.
---

# FLUTTER-SENIOR — Playbook Arsitektur Feature-First & Engineering Standards

Skill ini adalah standar acuan utama **Senior Flutter Developer** dalam merancang, membangun, merefaktor, dan meninjau (*code review*) aplikasi Flutter berskala produksi yang modular, *testable*, *type-safe*, dan mudah dirawat jangka panjang.

---

## 1. Struktur Folder Standar Senior (Feature-First)

Seluruh kode sumber di dalam `lib/` wajib diorganisasikan berdasarkan **fitur bisnis (*Feature-First*)**, dengan pemisahan lapisan **Clean Architecture** (`data`, `domain`, `presentation`) di dalam masing-masing fitur:

```plaintext
lib/
├── core/                         # Komponen lintas fitur (shared across app)
│   ├── constants/                # Kunci storage, konstanta durasi, API endpoints
│   ├── database/                 # Inisialisasi DB lokal (Drift/Isar) & migrasi
│   ├── error/                    # Custom Exceptions, Failure classes, & Result type
│   ├── router/                   # Konfigurasi navigasi (GoRouter) & route guards
│   ├── services/                 # Wrapper service (LocalNotifications, Permission)
│   ├── theme/                    # ThemeData, ColorScheme, Typography, Spacing tokens
│   └── widgets/                  # Komponen UI reusable lintas fitur (PrimaryButton, HealthBar)
│
├── features/                     # Isolasi penuh per fitur bisnis
│   ├── maintenance/              # Contoh fitur utama: Perawatan Barang
│   │   ├── data/
│   │   │   ├── datasources/      # Query spesifik ke DB lokal / remote API
│   │   │   ├── models/           # DTO / Entity mapping (JSON / DB table)
│   │   │   └── repositories/     # Implementasi kontrak repository dari domain
│   │   ├── domain/
│   │   │   ├── entities/         # Pure Dart objects (bebas dari package luar/UI/DB)
│   │   │   ├── repositories/     # Abstract interface class (kontrak repository)
│   │   │   └── usecases/         # Logika bisnis spesifik (misal: ResetItemCycle)
│   │   └── presentation/
│   │       ├── providers/        # State management (Riverpod Notifier / Bloc / Cubit)
│   │       ├── screens/          # Halaman penuh (DashboardScreen, DetailScreen)
│   │       └── widgets/          # Widget khusus fitur ini (MaintenanceCard)
│   │
│   └── settings/                 # Fitur pengaturan, backup, & tema
│       ├── data/
│       ├── domain/
│       └── presentation/
│
├── l10n/                         # File lokalisasi bahasa (.arb)
└── main.dart                     # Inisialisasi binding, env config, error handling, & ProviderScope
```

### Panduan Penempatan File
- **`core/widgets/` vs `features/<fitur>/presentation/widgets/`**: Taruh komponen di `core/widgets/` **hanya** jika komponen bersifat generik/design-system dan dipakai oleh >= 2 fitur berbeda. Jika spesifik domain fitur, wajib tetap di dalam `features/<fitur>/presentation/widgets/`.
- **`main.dart`**: Hanya berisi bootstrap aplikasi (`WidgetsFlutterBinding.ensureInitialized()`, pembacaan konfigurasi *flavor/environment*, global error boundary `FlutterError.onError` & `PlatformDispatcher.instance.onError`, serta root `ProviderScope` / `MultiBlocProvider`).

---

## 2. Aturan Arsitektur (Architectural Rules)

### 2.1 Aturan Ketergantungan Satu Arah (*Dependency Rule*)
Aliran dependensi wajib mengarah ke dalam menuju **Domain**:

```plaintext
Presentation  ───►  Domain (Pure Dart)  ◄───  Data
```

1. **Presentation hanya memanggil Domain**:
   - State Management (`Riverpod Notifier` / `Bloc` / `Cubit`) hanya berinteraksi dengan `UseCase` dan merender `Entity` dari layer `domain/`.
   - Presentation **dilarang** memanggil `DataSource` atau mengimpor class `Model`/DTO dari `data/`.
2. **Domain adalah 100% Pure Dart**:
   - **Dilarang keras** mengimpor `package:flutter/material.dart`, `package:flutter/widgets.dart`, atau library infrastruktur/database (`drift`, `isar`, `sqflite`, `dio`, `http`, `shared_preferences`) di dalam folder `domain/`.
   - Hanya diperbolehkan menggunakan tipe bawaan Dart serta utilitas fungsional/value-equality murni (seperti `equatable`, `freezed_annotation`, `fpdart`, atau `meta`).
3. **Data mengimplementasikan Kontrak Domain**:
   - Layer `data/repositories/` mengimplementasikan `abstract interface class` dari `domain/repositories/`.
   - Bertugas menangkap `Exception` teknis (SQLite/Drift error, IOException, Timeout), memetakan data mentah (`Model` / tabel DB / JSON) menjadi `Entity` bersih, dan mengembalikannya dalam bentuk `Result` / `Either`.

### 2.2 Larangan Impor Antar-Fitur Secara Langsung (*Strict Feature Isolation*)
- Fitur `features/settings/` **dilarang keras** mengimpor file internal langsung dari `features/maintenance/data/` atau `features/maintenance/presentation/`.
- Jika membutuhkan komunikasi atau berbagi data antar-fitur:
  1. Ekstrak kontrak/service bersama ke `core/`, **atau**
  2. Berkomunikasi melalui kontrak/provider publik di tingkat `domain/` (misalnya memanggil `UseCase` atau membaca *read-only domain stream/provider*).

### 2.3 Pemisahan Logika Bisnis dari Widget (*Dumb UI Principle*)
- File di dalam `screens/` atau `widgets/` **dilarang keras** mengandung:
  - Perhitungan tanggal/jatuh tempo (misal kalkulasi sisa hari perawatan),
  - Logika diskon, rumus bisnis, atau validasi berlapis,
  - Pemanggilan query database, HTTP client, atau akses storage lokal.
- **Tugas tunggal Widget**:
  1. Merender *immutable state* yang disuplai oleh State Management (`ref.watch(...)` / `BlocBuilder`).
  2. Meneruskan aksi/interaksi pengguna (*events/intents*) ke State Management (`ref.read(...).onResetCycle()` / `context.read<...>().add(...)`).

---

## 3. Standar Kode & Kualitas (Engineering Rules)

### 3.1 Immutability sebagai Default
Semua `Entity` dan `State` wajib bersifat **immutable** (`final` fields, `const` constructor) menggunakan `freezed` atau `equatable` untuk menjamin perubahan state selalu terprediksi dan bebas dari bug mutasi objek tak sengaja.

```dart
// Contoh Entity murni di domain/entities/maintenance_item.dart
import 'package:equatable/equatable.dart';

class MaintenanceItem extends Equatable {
  const MaintenanceItem({
    required this.id,
    required this.name,
    required this.intervalDays,
    required this.lastServicedAt,
  });

  final String id;
  final String name;
  final int intervalDays;
  final DateTime lastServicedAt;

  @override
  List<Object?> get props => [id, name, intervalDays, lastServicedAt];
}
```

### 3.2 Penanganan Error Eksplisit (*No Silent Catches*)
- **Dilarang keras** menulis blok `try-catch` kosong (`catch (_) {}`) atau sekadar `print(e)`.
- Gunakan `Either<Failure, T>` (`fpdart`) atau Dart 3 `sealed class Result<T>` dari layer `Data` → `Domain` → `Presentation` agar compiler memaksa UI menangani skenario sukses dan gagal secara eksplisit (*exhaustive pattern matching*).

```dart
// core/error/failures.dart
sealed class Failure {
  const Failure(this.message, {this.cause});
  final String message;
  final Object? cause;
}

final class DatabaseFailure extends Failure {
  const DatabaseFailure(super.message, {super.cause});
}

final class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

// core/error/result.dart
sealed class Result<T> {
  const Result();
}

final class Success<T> extends Result<T> {
  const Success(this.data);
  final T data;
}

final class Error<T> extends Result<T> {
  const Error(this.failure);
  final Failure failure;
}
```

Contoh konversi Exception ke `Failure` di Repository (`data/repositories/`):
```dart
@override
Future<Result<List<MaintenanceItem>>> getItems() async {
  try {
    final rows = await _localDataSource.fetchAllItems();
    return Success(rows.map((model) => model.toEntity()).toList(growable: false));
  } on LocalDatabaseException catch (e) {
    return Error(DatabaseFailure('Gagal memuat daftar perawatan.', cause: e));
  }
}
```

### 3.3 Strict Linting (`analysis_options.yaml`)
Aktifkan analisis statis ketat berbasis `very_good_analysis` atau `flutter_lints` dengan aturan tambahan wajib berikut di `analysis_options.yaml`:

```yaml
include: package:flutter_lints/flutter.yaml # atau package:very_good_analysis/analysis_options.yaml

analyzer:
  language:
    strict-casts: true
    strict-inference: true
    strict-raw-types: true
  errors:
    missing_required_param: error
    missing_return: error
    todo: ignore

linter:
  rules:
    - always_declare_return_types
    - always_use_package_imports
    - avoid_dynamic_calls
    - avoid_empty_else
    - avoid_print
    - cancel_subscriptions
    - close_sinks
    - prefer_const_constructors
    - prefer_const_constructors_in_immutables
    - prefer_const_declarations
    - prefer_const_literals_to_create_immutables
    - prefer_final_fields
    - prefer_final_in_for_each
    - prefer_final_locals
    - unawaited_futures
    - use_super_parameters
```

### 3.4 Navigasi Deklaratif (`go_router`)
- Seluruh konfigurasi rute wajib terpusat di `lib/core/router/` menggunakan `go_router` (direkomendasikan dengan *type-safe routes* atau konstanta path/name yang ketat serta *redirect/route guards*).
- **Dilarang** menumpuk navigasi imperatif `Navigator.push(context, MaterialPageRoute(...))` langsung di dalam callback tombol UI.
- Gunakan `context.goNamed(...)` atau `context.pushNamed(...)` (atau typed route `DetailRoute(id: item.id).go(context)`).

### 3.5 Environment & Build Flavors
Pisahkan konfigurasi lingkungan **`dev`**, **`staging`**, dan **`prod`** menggunakan `--dart-define` / `--dart-define-from-file` dan/atau **Flutter Flavors**:

```dart
// core/constants/app_env.dart
enum AppFlavor { dev, staging, prod }

abstract final class AppEnv {
  static const String _flavorName = String.fromEnvironment('FLAVOR', defaultValue: 'dev');
  static const String dbName = String.fromEnvironment('DB_NAME', defaultValue: 'rawat_dev.db');
  static const String apiBaseUrl = String.fromEnvironment('API_BASE_URL');

  static AppFlavor get flavor => switch (_flavorName) {
        'prod' => AppFlavor.prod,
        'staging' => AppFlavor.staging,
        _ => AppFlavor.dev,
      };

  static bool get isProd => flavor == AppFlavor.prod;
}
```
- Pastikan nama database lokal (`rawat_dev.db` vs `rawat.db`), kunci storage, dan *applicationId suffix* (`.dev`, `.staging`) terpisah agar data pengujian tidak pernah mengotori atau merusak database produksi.

---

## 4. Prosedur Audit & Checklist Verifikasi Otomatis

Setiap selesai membangun fitur baru atau melakukan *refactoring*, jalankan verifikasi berlapis berikut:

1. **Static Analysis & Linter Zero-Warning**:
   - Jalankan `flutter analyze` — wajib lulus dengan **0 error & 0 warning**.
2. **Audit Kemurnian Layer Domain (Pure Dart Check)**:
   - Pastikan tidak ada impor `package:flutter/` atau package database di dalam `lib/features/*/domain/`.
3. **Audit Isolasi Antar-Fitur (Cross-Feature Boundary Check)**:
   - Pastikan tidak ada fitur `lib/features/<fitur_A>/` yang mengimpor `lib/features/<fitur_B>/data/` atau `lib/features/<fitur_B>/presentation/`.
4. **Audit Kualitas Engineering**:
   - Pastikan tidak ada `print(` di `lib/` (gunakan logger terstruktur di `core/`).
   - Pastikan tidak ada `MaterialPageRoute` di `lib/features/*/presentation/` (gunakan `go_router`).
   - Pastikan tidak ada `catch` kosong tanpa pemetaan `Failure` / logging.
5. **Automated Testing**:
   - Jalankan `flutter test` — setiap `UseCase` dan `Repository`/`Notifier` baru wajib memiliki unit test terisolasi menggunakan *mock/fake repository*.
