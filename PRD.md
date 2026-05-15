# Product Requirements Document (PRD) — TaskFlow Mobile

## 1. Nama Produk

**TaskFlow Mobile**

## 2. Deskripsi Produk

TaskFlow Mobile adalah aplikasi mobile berbasis Flutter untuk mengelola proyek dan tugas. Aplikasi ini terhubung dengan TaskFlow API yang sudah dibangun menggunakan ASP.NET Core, PostgreSQL, dan JWT Authentication.

Aplikasi mobile ini memungkinkan pengguna untuk melakukan register, login, melihat daftar project, membuat project baru, melihat detail project, serta mengelola task yang berelasi dengan project.

Aplikasi ini dibuat untuk memenuhi kebutuhan tugas pengembangan frontend mobile menggunakan Flutter, integrasi REST API, autentikasi JWT, state management, navigasi antar layar, serta build artifact berupa APK Android.

## 3. Tujuan Produk

Tujuan utama TaskFlow Mobile adalah menyediakan aplikasi mobile yang intuitif untuk mengakses fitur utama TaskFlow API.

Tujuan khusus:

- Menyediakan halaman register dan login.
- Menangani token JWT dari backend.
- Mengakses endpoint API yang diproteksi menggunakan Bearer Token.
- Menampilkan daftar project.
- Membuat, mengubah, dan menghapus project.
- Menampilkan detail project beserta task di dalamnya.
- Membuat, mengubah status, dan menghapus task.
- Memberikan feedback visual kepada pengguna seperti loading, success message, error message, snackbar, dan empty state.
- Menyediakan UI/UX yang sesuai dengan pedoman mobile Android/iOS.
- Menghasilkan file APK yang dapat diinstal pada perangkat Android.
- Menyediakan repository mobile yang rapi, terdokumentasi, dan siap diuji.

## 4. Target Pengguna

Target pengguna aplikasi ini adalah:

- Mahasiswa atau tim kecil yang ingin mengelola daftar project dan task melalui perangkat mobile.
- Pengguna yang membutuhkan sistem sederhana untuk tracking pekerjaan.
- Dosen/asisten penguji yang akan menilai implementasi frontend mobile Flutter yang terhubung dengan backend API.

## 5. Ruang Lingkup Produk

### 5.1 Termasuk dalam Scope

- Autentikasi pengguna:
  - Register
  - Login
  - Logout
  - Penyimpanan JWT token
- State management menggunakan Provider, Riverpod, BLoC, atau GetX.
- Navigasi antar layar.
- Integrasi REST API menggunakan `http` package atau Dio.
- Dashboard project.
- CRUD project.
- Detail project.
- CRUD task.
- Update status task.
- Feedback UI.
- UI/UX mobile yang intuitif.
- Dokumentasi penggunaan melalui README.md.
- Build APK Android.

### 5.2 Tidak Termasuk dalam Scope

- Role admin/user.
- Upload file.
- Real-time collaboration.
- Notification system.
- Offline mode.
- Push notification.
- Integrasi kalender.
- Manajemen profil pengguna secara lengkap.
- Build iOS wajib.
- Multi workspace atau multi team.

## 6. Backend API

Frontend mobile akan menggunakan TaskFlow API yang sudah dideploy.

### 6.1 Base API URL

```text
https://sarastya-backend-production.up.railway.app
```

### 6.2 Swagger API

```text
https://sarastya-backend-production.up.railway.app/swagger
```

### 6.3 Konfigurasi Base URL

Aplikasi Flutter harus menyimpan base URL backend secara terpusat, misalnya pada file:

```text
lib/core/constants/api_constants.dart
```

Contoh:

```dart
class ApiConstants {
  static const String baseUrl = 'https://sarastya-backend-production.up.railway.app';
}
```

Jika backend dipindah dari Railway ke platform lain, perubahan cukup dilakukan pada konfigurasi base URL tersebut.

## 7. Teknologi yang Digunakan

### 7.1 Frontend Mobile

- Flutter
- Dart
- Material Design
- Provider / Riverpod / BLoC / GetX untuk state management
- `http` package atau Dio untuk komunikasi API
- SharedPreferences atau Flutter Secure Storage untuk penyimpanan token
- Android APK build

### 7.2 Backend API

- ASP.NET Core 8
- PostgreSQL
- JWT Bearer Authentication
- Swagger/OpenAPI
- Deployment backend di Railway atau hosting pengganti

## 8. Arsitektur Flutter

Aplikasi menggunakan pendekatan modular berbasis feature dan layer.

Rencana struktur folder:

```text
lib/
  core/
    constants/
      api_constants.dart
    errors/
      app_exception.dart
    network/
      api_client.dart
    storage/
      token_storage.dart
    utils/
      date_formatter.dart

  features/
    auth/
      data/
        auth_service.dart
      presentation/
        login_screen.dart
        register_screen.dart
      provider/
        auth_provider.dart

    projects/
      data/
        project_service.dart
      models/
        project_model.dart
      presentation/
        project_list_screen.dart
        project_detail_screen.dart
        project_form_screen.dart
      provider/
        project_provider.dart
      widgets/
        project_card.dart

    tasks/
      data/
        task_service.dart
      models/
        task_model.dart
      presentation/
        task_form_screen.dart
      provider/
        task_provider.dart
      widgets/
        task_card.dart
        task_status_badge.dart

  shared/
    widgets/
      app_button.dart
      app_text_field.dart
      loading_view.dart
      empty_state.dart
      error_view.dart

  app.dart
  main.dart
```

Penjelasan singkat:

- `core/` berisi konfigurasi, API client, token storage, error handling, dan utility.
- `features/auth/` berisi fitur register, login, logout, dan auth state.
- `features/projects/` berisi fitur CRUD project.
- `features/tasks/` berisi fitur CRUD task.
- `shared/widgets/` berisi komponen UI reusable.
- `main.dart` sebagai entry point aplikasi.
- `app.dart` berisi konfigurasi MaterialApp, theme, dan routing.

## 9. Kebutuhan Fungsional

### 9.1 Register

Pengguna dapat membuat akun baru.

Endpoint:

```http
POST /api/auth/register
```

Request body:

```json
{
  "email": "user@example.com",
  "password": "Password123!"
}
```

Acceptance criteria:

- User dapat mengisi email dan password.
- Email wajib diisi.
- Password minimal 8 karakter.
- Jika register berhasil, token disimpan.
- Setelah register berhasil, user diarahkan ke dashboard project.
- Jika register gagal, aplikasi menampilkan pesan error yang mudah dipahami.
- Tombol submit menampilkan loading state saat request berjalan.

### 9.2 Login

Pengguna dapat masuk menggunakan akun yang sudah dibuat.

Endpoint:

```http
POST /api/auth/login
```

Request body:

```json
{
  "email": "user@example.com",
  "password": "Password123!"
}
```

Acceptance criteria:

- User dapat mengisi email dan password.
- Email wajib diisi.
- Password wajib diisi.
- Jika login berhasil, token JWT disimpan.
- Jika login gagal, aplikasi menampilkan pesan error.
- Setelah login berhasil, user diarahkan ke dashboard project.
- Tombol submit menampilkan loading state saat request berjalan.

### 9.3 Logout

Pengguna dapat keluar dari aplikasi.

Acceptance criteria:

- Token dihapus dari penyimpanan lokal.
- Data user pada state management dibersihkan.
- User diarahkan kembali ke halaman login.
- Halaman protected tidak dapat diakses setelah logout.

### 9.4 Auth Check

Saat aplikasi dibuka, aplikasi harus mengecek apakah token tersimpan.

Acceptance criteria:

- Jika token tersedia, user diarahkan ke dashboard project.
- Jika token tidak tersedia, user diarahkan ke login.
- Jika token invalid atau expired, aplikasi menghapus token dan mengarahkan user ke login.

### 9.5 Dashboard Project

Pengguna dapat melihat daftar project.

Endpoint:

```http
GET /api/projects
```

Acceptance criteria:

- Menampilkan daftar project dari backend.
- Menampilkan loading state saat data dimuat.
- Menampilkan empty state jika belum ada project.
- Menampilkan error message jika request gagal.
- Setiap project memiliki tombol atau aksi untuk melihat detail.
- Setiap project memiliki aksi edit dan delete.
- Pull-to-refresh tersedia untuk memuat ulang data.

### 9.6 Create Project

Pengguna dapat membuat project baru.

Endpoint:

```http
POST /api/projects
```

Request body:

```json
{
  "name": "Project Name",
  "description": "Project description",
  "startDate": "2026-05-14T12:00:00Z",
  "endDate": "2026-06-14T12:00:00Z"
}
```

Acceptance criteria:

- Field name wajib diisi.
- Field description opsional.
- Field startDate wajib atau menggunakan default tanggal hari ini.
- Field endDate opsional.
- Format tanggal dikirim dalam format ISO string dengan timezone, contoh `2026-05-14T12:00:00Z`.
- Jika berhasil, project baru muncul di daftar project.
- Jika gagal, aplikasi menampilkan pesan error.
- Form reset setelah project berhasil dibuat.
- Tampilkan feedback sukses menggunakan snackbar atau dialog.

### 9.7 Project Detail

Pengguna dapat melihat detail project.

Endpoint:

```http
GET /api/projects/{id}
```

Acceptance criteria:

- Menampilkan nama project.
- Menampilkan deskripsi project.
- Menampilkan tanggal mulai dan tanggal selesai.
- Menampilkan daftar task yang berelasi dengan project.
- Menampilkan empty state jika project belum punya task.
- Menampilkan error message jika project tidak ditemukan atau request gagal.
- Menyediakan tombol untuk menambah task.

### 9.8 Update Project

Pengguna dapat mengubah data project.

Endpoint:

```http
PUT /api/projects/{id}
```

Request body:

```json
{
  "name": "Updated Project Name",
  "description": "Updated project description",
  "startDate": "2026-05-14T12:00:00Z",
  "endDate": "2026-06-14T12:00:00Z"
}
```

Acceptance criteria:

- User dapat mengubah name, description, startDate, dan endDate.
- Field name tetap wajib.
- Setelah berhasil update, data di UI ikut berubah.
- Jika gagal, aplikasi menampilkan pesan error.
- Tombol submit menampilkan loading state saat request berjalan.

### 9.9 Delete Project

Pengguna dapat menghapus project.

Endpoint:

```http
DELETE /api/projects/{id}
```

Acceptance criteria:

- Aplikasi menampilkan confirmation dialog sebelum menghapus.
- Jika berhasil, project hilang dari daftar.
- Jika gagal, aplikasi menampilkan pesan error.
- Jika project dihapus, task yang berelasi akan ikut terhapus melalui backend.

### 9.10 Get Tasks

Pengguna dapat melihat daftar task.

Endpoint:

```http
GET /api/tasks
```

Acceptance criteria:

- Menampilkan daftar task.
- Menampilkan loading state saat data dimuat.
- Menampilkan empty state jika belum ada task.
- Menampilkan error message jika request gagal.
- Task dapat ditampilkan pada project detail sesuai relasi project.

### 9.11 Create Task

Pengguna dapat membuat task di dalam project.

Endpoint:

```http
POST /api/tasks
```

Request body:

```json
{
  "projectId": "project-id",
  "title": "Task title",
  "content": "Task content",
  "status": "Todo",
  "priority": 1,
  "dueDate": "2026-05-20T12:00:00Z"
}
```

Acceptance criteria:

- Field projectId wajib.
- Field title wajib.
- Field content opsional.
- Field status wajib dengan nilai `Todo`, `Doing`, atau `Done`.
- Field priority berupa angka.
- Field dueDate opsional.
- Jika berhasil, task muncul di detail project.
- Jika gagal, aplikasi menampilkan pesan error.
- Form reset setelah task berhasil dibuat.
- Tampilkan feedback sukses menggunakan snackbar atau dialog.

### 9.12 Update Task

Pengguna dapat mengubah task.

Endpoint:

```http
PUT /api/tasks/{id}
```

Request body:

```json
{
  "projectId": "project-id",
  "title": "Updated task title",
  "content": "Updated task content",
  "status": "Done",
  "priority": 2,
  "dueDate": "2026-05-21T12:00:00Z"
}
```

Acceptance criteria:

- User dapat mengubah title, content, status, priority, dan dueDate.
- User dapat mengubah status task dari `Todo` ke `Doing` atau `Done`.
- Setelah berhasil update, UI menampilkan data terbaru.
- Jika gagal, aplikasi menampilkan pesan error.

### 9.13 Delete Task

Pengguna dapat menghapus task.

Endpoint:

```http
DELETE /api/tasks/{id}
```

Acceptance criteria:

- Aplikasi menampilkan confirmation dialog sebelum menghapus.
- Jika berhasil, task hilang dari daftar.
- Jika gagal, aplikasi menampilkan pesan error.

## 10. Kebutuhan Non-Fungsional

### 10.1 UI/UX Mobile

Aplikasi harus memiliki UI/UX yang intuitif dan sesuai dengan pedoman mobile.

Kriteria:

- Menggunakan Material Design.
- Navigasi mudah dipahami.
- Form input mudah digunakan pada layar mobile.
- Tombol memiliki ukuran yang nyaman untuk disentuh.
- Warna dan typography konsisten.
- Halaman tidak terasa terlalu padat.
- Gunakan snackbar/dialog untuk feedback.
- Gunakan empty state ketika data kosong.
- Gunakan loading indicator ketika request berlangsung.

### 10.2 Platform-Specific Design

Aplikasi harus mempertimbangkan karakteristik platform Android/iOS.

Kriteria:

- Menggunakan SafeArea agar tampilan tidak tertutup status bar/notch.
- Menggunakan keyboard type yang sesuai, seperti email keyboard untuk input email.
- Menggunakan date picker untuk input tanggal.
- Menggunakan confirmation dialog untuk aksi berisiko seperti delete.
- Menggunakan pull-to-refresh untuk list data.

### 10.3 Performance

- Request API dilakukan seperlunya.
- Loading state ditampilkan saat proses fetch.
- Tidak melakukan fetch berulang tanpa kebutuhan.
- Komponen dibuat sederhana dan reusable.
- State disimpan secara efisien di Provider/Riverpod/BLoC/GetX.
- Hindari rebuild widget yang tidak perlu.

### 10.4 Error Handling

Aplikasi harus menangani error dengan baik.

Contoh:

- 400 Bad Request: tampilkan pesan validasi.
- 401 Unauthorized: logout otomatis dan redirect ke login.
- 404 Not Found: tampilkan pesan data tidak ditemukan.
- 500 Server Error: tampilkan pesan umum seperti "Terjadi kesalahan pada server."
- Network error: tampilkan pesan "Tidak dapat terhubung ke server."

Aplikasi tidak boleh menampilkan detail error sensitif kepada user.

### 10.5 Keamanan

- Token JWT disimpan menggunakan SharedPreferences atau Flutter Secure Storage.
- Request ke endpoint protected harus mengirim header:

```http
Authorization: Bearer <token>
```

- Jangan hardcode token di source code.
- Validasi input dilakukan di frontend dan backend.
- Error sensitif dari backend tidak ditampilkan mentah-mentah di UI.
- Logout harus menghapus token dari penyimpanan lokal.

### 10.6 Maintainability

- Struktur folder harus modular.
- API call dipisahkan dari widget UI.
- Auth state dipusatkan pada state management.
- Komponen UI dibuat reusable.
- Penamaan file, class, dan function harus jelas.
- Hindari duplikasi kode yang tidak perlu.
- Gunakan helper untuk format tanggal dan request API.

## 11. Desain UI/UX

### 11.1 Konsep Visual

Desain yang digunakan adalah modern, clean, dan mobile-friendly.

Karakter desain:

- Menggunakan Material 3.
- Warna utama biru/indigo.
- Background terang.
- Card layout untuk project dan task.
- Form sederhana dan mudah dipahami.
- Button dengan feedback visual.
- Badge status task:
  - Todo
  - Doing
  - Done
- Feedback visual untuk loading, sukses, error, dan empty state.

### 11.2 Halaman Utama

Halaman yang harus tersedia:

- Splash/Auth Check Screen
- Login Screen
- Register Screen
- Project List Screen
- Project Detail Screen
- Project Form Screen
- Task Form Screen

### 11.3 Komponen UI

Komponen yang dibutuhkan:

- Custom Button
- Custom Text Field
- Loading View
- Empty State
- Error View
- Project Card
- Task Card
- Status Badge
- Confirmation Dialog
- Date Picker Input

## 12. Navigation

Rencana navigasi:

```text
/login
/register
/projects
/projects/detail
/projects/form
/tasks/form
```

Detail:

- `/login` untuk login.
- `/register` untuk register.
- `/projects` untuk daftar project.
- `/projects/detail` untuk detail project dan task.
- `/projects/form` untuk create/update project.
- `/tasks/form` untuk create/update task.

Halaman protected:

```text
/projects
/projects/detail
/projects/form
/tasks/form
```

Jika user belum login, aplikasi harus mengarahkan user ke login.

## 13. State Management

State management menggunakan salah satu dari:

- Provider
- Riverpod
- BLoC
- GetX

Rekomendasi untuk project ini: **Provider**, karena sederhana, mudah dipahami, dan cukup untuk kebutuhan CRUD.

State yang perlu dikelola:

### Auth State

- token
- email/user
- isAuthenticated
- isLoading
- errorMessage
- login
- register
- logout
- checkAuth

### Project State

- list project
- selected project
- isLoading
- errorMessage
- fetch projects
- fetch project detail
- create project
- update project
- delete project

### Task State

- list task
- isLoading
- errorMessage
- create task
- update task
- delete task
- update status task

## 14. API Client

Aplikasi harus memiliki API client terpusat, misalnya:

```text
lib/core/network/api_client.dart
```

Fungsi API client:

- Menyimpan base URL.
- Menambahkan header `Content-Type: application/json`.
- Menambahkan header `Authorization: Bearer <token>` jika token tersedia.
- Mengubah response JSON menjadi Map/List.
- Menangani error response.
- Jika response 401, trigger logout atau menghapus token.
- Menangani network error dengan pesan yang ramah.

Contoh header untuk endpoint protected:

```http
Authorization: Bearer eyJhbGciOiJIUzI1NiIs...
```

## 15. Penyimpanan Token

Token JWT harus disimpan secara lokal agar user tetap login setelah aplikasi ditutup dan dibuka kembali.

Pilihan penyimpanan:

- SharedPreferences
- Flutter Secure Storage

Rekomendasi:

- Untuk tugas/demo: SharedPreferences cukup.
- Untuk praktik keamanan lebih baik: Flutter Secure Storage.

Token tidak boleh ditulis hardcode pada source code.

## 16. Build Artifact APK

Aplikasi wajib dapat menghasilkan APK Android yang bisa diinstal.

Command build APK:

```bash
flutter build apk --release
```

Output APK biasanya berada di:

```text
build/app/outputs/flutter-apk/app-release.apk
```

README harus menjelaskan cara membuat APK dan lokasi file hasil build.

Jika build debug diperlukan untuk testing cepat:

```bash
flutter build apk --debug
```

## 17. Dokumentasi README

Repository mobile wajib memiliki `README.md` yang berisi:

- Deskripsi singkat project.
- Teknologi yang digunakan.
- Struktur folder.
- Cara menjalankan lokal.
- Cara mengatur base URL backend.
- Cara menghubungkan mobile app ke backend.
- Cara build APK.
- Lokasi file APK hasil build.
- Link backend API.
- Link frontend web jika ada.
- Testing flow:
  - Register
  - Login
  - Create Project
  - Create Task
  - Logout
- Catatan keamanan JWT.

## 18. Git dan Repository

Repository GitHub harus rapi dan siap dibagikan.

Ketentuan:

- Menggunakan `.gitignore` Flutter.
- Tidak commit folder build.
- Tidak commit file konfigurasi lokal yang sensitif.
- Commit message menggunakan Conventional Commits.

Contoh commit:

```bash
feat: initialize taskflow mobile app
feat: add mobile auth flow
feat: add project management screens
feat: add task management screens
docs: add mobile setup guide
fix: handle mobile api error states
```

Repository perlu dibagikan ke:

```text
ngertos@gmail.com
```

## 19. Acceptance Criteria Keseluruhan

Frontend mobile dianggap selesai jika:

- Aplikasi dapat dijalankan dengan `flutter run`.
- Register user berhasil.
- Login user berhasil.
- Token JWT tersimpan.
- Auth check berjalan saat aplikasi dibuka.
- User dapat melihat daftar project.
- User dapat membuat project.
- User dapat melihat detail project.
- User dapat membuat task pada project.
- User dapat mengubah status task.
- User dapat menghapus project/task.
- UI memiliki loading state, success message, error message, dan empty state.
- UI sesuai dengan pedoman mobile.
- Aplikasi dapat menghasilkan APK release.
- README lengkap tersedia.
- Repository bersih dan tidak menyimpan file sensitif.

## 20. Risiko dan Mitigasi

| Risiko | Mitigasi |
|---|---|
| Backend API down | Tampilkan error message yang ramah |
| Token expired/invalid | Logout otomatis dan redirect ke login |
| Format tanggal tidak sesuai | Gunakan format ISO string dengan `Z` |
| Data kosong | Tampilkan empty state |
| Validasi gagal | Tampilkan pesan validasi |
| Build APK gagal | Dokumentasikan versi Flutter dan langkah build |
| API mengembalikan 500 | Tampilkan pesan umum tanpa detail sensitif |
| User menghapus data tidak sengaja | Berikan confirmation dialog sebelum delete |
| Perubahan URL backend | Simpan base URL secara terpusat agar mudah diganti |

## 21. Rencana Pengembangan MVP

Tahap MVP:

1. Setup Flutter project.
2. Setup dependency.
3. Setup struktur folder.
4. Setup API client.
5. Setup token storage.
6. Setup state management.
7. Buat splash/auth check screen.
8. Buat login/register screen.
9. Buat project list screen.
10. Buat project detail screen.
11. Tambahkan create/update/delete project.
12. Tambahkan create/update/delete task.
13. Tambahkan loading, success, error, dan empty state.
14. Tambahkan responsive mobile layout.
15. Tambahkan README.
16. Build APK release.

## 22. Pengembangan Lanjutan Opsional

Fitur opsional setelah MVP selesai:

- Filter task berdasarkan status.
- Search project/task.
- Statistik jumlah task Todo/Doing/Done.
- Dark mode.
- Sort project berdasarkan tanggal.
- Sort task berdasarkan prioritas.
- Dashboard ringkasan produktivitas.
- Flutter Secure Storage untuk token.
- iOS build jika tersedia perangkat Mac.