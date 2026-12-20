# AniVerse – Portal Informasi dan Database Anime (Flutter)

Aplikasi AniVerse dibuat berdasarkan proposal Kelompok III (Albert Marcell, Gleen Hensu,
Chatherine Aliensky) dengan materi mata kuliah Pemrograman Aplikasi Bergerak I.

## Cara menjalankan

```bash
flutter pub get
flutter run            # Android (emulator/HP) atau Windows
```

Akun bawaan (dibuat otomatis saat pertama kali dijalankan):

| Role   | Email                | Password  |
|--------|----------------------|-----------|
| Admin  | admin@aniverse.com   | admin123  |
| Member | member@aniverse.com  | member123 |

Fitur auto-fill MyAnimeList membutuhkan koneksi internet (Jikan API).

## Pemetaan fitur proposal (FR) ke kode

| Kebutuhan | File |
|---|---|
| FR1–FR3 Registrasi, login, logout | `screens/sign_up_screen.dart`, `screens/sign_in_screen.dart`, `screens/profile_screen.dart` |
| FR4 Home (8 anime terbaru) | `screens/home_screen.dart` (GridView) |
| FR5 List anime + ranking | `screens/anime_list_screen.dart` (ListView horizontal) |
| FR6 Detail anime | `screens/anime_detail_screen.dart` |
| FR7–FR10 Tambah/edit/hapus anime (admin) | `screens/anime_form_screen.dart`, `widgets/anime_actions.dart` |
| FR8 Auto-fill via Jikan API | `services/jikan_service.dart` |
| FR11–FR13 Favorit | `screens/favorite_screen.dart`, tabel `favorites` |
| FR14–FR15 Profil & ubah password | `screens/profile_screen.dart` |
| FR16–FR18 Kelola user & hak akses (admin) | `screens/admin_users_screen.dart` |

## Pemetaan materi kuliah

| Materi | Penerapan |
|---|---|
| Widget Dasar 1–4 (Stateless/Stateful, Container, Row/Column, Stack, Card, dll.) | Seluruh halaman, `widgets/` |
| ListView | List Anime (horizontal), Favorit, Kelola User |
| GridView | Trending Anime di Home |
| Navigasi dan Routing | Named route di `main.dart` + `Navigator.push`/`MaterialPageRoute` ke detail & form |
| Menangani Masukan Pengguna | `Form`, `TextFormField`, controller + `dispose`, `errorText`, Checkbox, DatePicker |
| Interaksi Pengguna | `InkWell` (tap, double tap = favorit, long press = menu), `GestureDetector` (double tap poster), `Dismissible` |
| Penyimpanan Data Lokal | SharedPreferences (`isSignIn`, sesi, `profile_image_path`) + SQLite (`users`, `animes`, `favorites`) |
| Integrasi Kamera dan Gambar | `image_picker` dengan Modal Bottom Sheet Gallery/Camera untuk poster & foto profil |

## Role-Based Access Control

Kolom `is_admin` pada tabel `users`. Admin melihat tombol Tambah/Edit/Hapus anime dan
menu "Kelola User"; member tidak.
