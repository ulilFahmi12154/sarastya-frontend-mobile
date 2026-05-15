# TaskFlow Mobile

TaskFlow Mobile adalah aplikasi Flutter untuk mengelola project dan task melalui REST API TaskFlow. Aplikasi ini mendukung register, login, penyimpanan JWT, logout, daftar project, detail project, serta CRUD project dan task.

## Teknologi

- Flutter
- Material 3
- Provider untuk state management
- http untuk REST client
- shared_preferences untuk penyimpanan JWT
- intl untuk format tanggal

## Backend API

Base URL:

```text
https://sarastya-backend-production.up.railway.app
```

Swagger:

```text
https://sarastya-backend-production.up.railway.app/swagger
```

Untuk mengubah base URL backend, edit:

```text
lib/core/constants/api_constants.dart
```

## Struktur Folder

```text
lib/
  core/
    constants/
    errors/
    network/
    storage/
    utils/
  features/
    auth/
    projects/
    tasks/
  shared/
    widgets/
  app.dart
  main.dart
```

## Instalasi Dependency

```bash
flutter pub get
```

## Menjalankan Aplikasi Lokal

```bash
flutter run
```

## Testing Flow Manual

1. Register akun baru.
2. Login memakai email dan password yang sama.
3. Create Project.
4. Buka detail project.
5. Create Task.
6. Ubah status task ke Todo, Doing, atau Done.
7. Edit dan delete task/project untuk memastikan flow CRUD berjalan.

## Build APK

Build APK release:

```bash
flutter build apk --release
```

Lokasi APK release:

```text
build/app/outputs/flutter-apk/app-release.apk
```

Untuk debug APK:

```bash
flutter build apk --debug
```

Lokasi APK debug:

```text
build/app/outputs/flutter-apk/app-debug.apk
```

Install APK release ke device Android via adb:

```bash
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

APK membutuhkan koneksi internet karena aplikasi terhubung ke backend API. Permission internet sudah ditambahkan di manifest Android release.

## Verifikasi Build

Terakhir diverifikasi:

```bash
flutter analyze
flutter build apk --debug
flutter build apk --release
```

Hasil build APK tidak disimpan di Git karena folder `build/` sudah masuk `.gitignore`.

## Catatan Keamanan JWT

JWT disimpan menggunakan shared_preferences agar implementasi sederhana dan sesuai requirement. Untuk aplikasi produksi, pertimbangkan secure storage, refresh token flow, expiry handling yang lebih lengkap, dan proteksi tambahan pada perangkat.

## Catatan Railway

Jika backend Railway expired, tidur, atau URL deploy berubah, ganti `baseUrl` di `lib/core/constants/api_constants.dart`, lalu build ulang APK.
