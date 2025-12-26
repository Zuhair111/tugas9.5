# Panduan Menjalankan Aplikasi

Aplikasi ini terdiri dari dua komponen utama:
- **Backend**: Laravel API (folder `fileLaravelUts`)
- **Frontend**: Flutter Mobile App (folder `Responsi-flutter`)

## Prasyarat

### Backend (Laravel)
- PHP >= 8.2
- Composer
- SQLite (sudah dikonfigurasi)

### Frontend (Flutter)
- Flutter SDK >= 3.9.2
- Dart SDK
- Android Studio / Xcode (untuk emulator)
- Device Android/iOS atau Emulator

---

## Setup Backend (Laravel)

### 1. Masuk ke Direktori Backend
```bash
cd fileLaravelUts
```

### 2. Install Dependencies
```bash
composer install
```

### 3. Setup Database
Database sudah dikonfigurasi menggunakan SQLite. Jalankan migrasi:
```bash
php artisan migrate
```

### 4. (Opsional) Jalankan Seeder
Jika ada data awal yang perlu diisi:
```bash
php artisan db:seed
```

### 5. Jalankan Server
```bash
php artisan serve
```

Server akan berjalan di: `http://localhost:8000`

---

## Setup Frontend (Flutter)

### 1. Masuk ke Direktori Frontend
```bash
cd Responsi-flutter
```

### 2. Install Dependencies
```bash
flutter pub get
```

### 3. Konfigurasi API Endpoint
Pastikan API endpoint di aplikasi Flutter mengarah ke server Laravel:
- Buka file konfigurasi API (biasanya di `lib/config/` atau `lib/services/`)
- Sesuaikan base URL ke `http://localhost:8000` atau IP server

### 4. Jalankan Aplikasi

#### Untuk Android Emulator:
```bash
flutter run
```

#### Untuk Device Fisik:
1. Aktifkan USB Debugging di device Android
2. Hubungkan device ke komputer
3. Jalankan:
```bash
flutter run
```

#### Untuk iOS:
```bash
flutter run -d ios
```

---

## Cara Menjalankan Lengkap

### Windows (Laragon)

1. **Start Laravel Backend**
   ```bash
   cd c:\laragon\www\Tugas9.5\fileLaravelUts
   php artisan serve
   ```

2. **Start Flutter App** (di terminal baru)
   ```bash
   cd c:\laragon\www\Tugas9.5\Responsi-flutter
   flutter run
   ```

### Catatan Penting
- Pastikan Laravel server berjalan terlebih dahulu sebelum menjalankan Flutter app
- Jika menggunakan device fisik, pastikan device dan komputer terhubung dalam jaringan yang sama
- Untuk testing di device fisik, ganti `localhost` dengan IP address komputer (contoh: `http://192.168.1.100:8000`)

---

## Troubleshooting

### Laravel
- **Error: No application encryption key**: Jalankan `php artisan key:generate`
- **Database error**: Pastikan file `database/database.sqlite` ada
- **Port sudah digunakan**: Gunakan port lain dengan `php artisan serve --port=8001`

### Flutter
- **Dependencies error**: Jalankan `flutter clean` kemudian `flutter pub get`
- **Build error**: Jalankan `flutter doctor` untuk mengecek setup
- **Connection refused**: Pastikan API endpoint benar dan Laravel server berjalan

---

## Fitur Aplikasi
- User Authentication
- Posts/Content Management
- Comments
- Follow System
- Media Upload (Images/Videos)
- User Profile

---

## Teknologi yang Digunakan

### Backend
- Laravel 12.x
- Laravel Sanctum (Authentication)
- SQLite Database

### Frontend
- Flutter 3.9.2
- HTTP/Dio (API Client)
- Flutter Secure Storage
- Video Player
- Image Picker

---

## Struktur Direktori

```
Tugas9.5/
├── fileLaravelUts/          # Backend Laravel
│   ├── app/
│   ├── config/
│   ├── database/
│   ├── routes/
│   └── ...
└── Responsi-flutter/        # Frontend Flutter
    ├── lib/
    │   ├── config/
    │   ├── pages/
    │   ├── services/
    │   └── widgets/
    └── ...
```
