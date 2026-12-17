# Cuaca BMKG

Aplikasi prakiraan cuaca tingkat kelurahan/desa berbasis data terbuka BMKG, dibuat dengan Flutter dan bahasa Dart. Aplikasi ini dikembangkan sebagai Tugas UTS dan dilanjutkan sebagai Tugas UAS mata kuliah Pemrograman Mobile.

- **Nama**: Reisyal Pandapotan Silalahi
- **NIM**: 240605110039
- **Kelas**: Mobile Programming B
- **Jurusan**: Teknik Informatika, Fakultas Sains dan Teknologi, UIN Maulana Malik Ibrahim Malang
- **Periode**: Ganjil 2026/2027

## Deskripsi singkat

Banyak aplikasi cuaca hanya menampilkan prakiraan untuk tingkat kota atau kabupaten, padahal kondisi cuaca dapat berbeda antarwilayah. Cuaca BMKG menampilkan prakiraan untuk setiap kelurahan atau desa menggunakan data terbuka BMKG. Pengguna dapat melihat cuaca saat ini, prakiraan 24 jam, prakiraan 3 hari, dan saran aktivitas, serta berpindah antarlokasi.

## Fitur utama

- Cuaca saat ini: suhu, kondisi, kelembapan, kecepatan dan arah angin, tutupan awan, dan jarak pandang.
- Prakiraan 24 jam ke depan (8 slot per 3 jam) yang dapat digeser.
- Prakiraan 3 hari dengan ringkasan harian; ketuk untuk melihat rincian per 3 jam.
- Saran cuaca otomatis berdasarkan prakiraan 24 jam (hujan, petir, kabut, dan panas).
- Pemilihan lokasi dengan kode wilayah tingkat IV (adm4), divalidasi lewat API sebelum disimpan.
- Lokasi favorit dan lokasi terakhir yang dipilih disimpan di perangkat.
- Pull-to-refresh, tombol muat ulang, dan pesan error dengan tombol "Coba Lagi".
- Atribusi sumber data BMKG.

## Halaman dan fitur baru (UAS)

1. **Halaman Detail Prakiraan** (`lib/screens/detail_screen.dart`)
    - Dibuka dari ikon grafik di AppBar halaman utama.
    - Memilih hari dengan chip, lalu menampilkan grafik suhu per 3 jam dan rincian kelembapan, angin, awan, serta jarak pandang.
    - Mengambil datanya dengan `FutureBuilder` dan menampilkan kondisi loading, sukses, dan error.
2. **Cadangan data terakhir (cache offline)** (`lib/services/forecast_cache.dart` dan `lib/services/forecast_repository.dart`)
    - Respons API yang berhasil disimpan per kode wilayah.
    - Jika API tidak dapat diakses, data terakhir ditampilkan dengan keterangan waktu penyimpanannya dalam WIB (`lib/widgets/cache_banner.dart`).
3. **Grafik suhu** (`lib/widgets/temp_chart.dart`) digambar dengan `CustomPainter` tanpa package tambahan.
4. **Perbaikan dari UTS**
    - Pemuatan ulang tidak lagi mengganti seluruh halaman dengan layar loading, karena data lama tetap tampil.
    - Waktu analisis data ditampilkan dalam WIB melalui fungsi `toWib()`.

## Teknologi dan package

| Package | Versi | Fungsi |
|---|---|---|
| `http` | ^1.2.0 | Permintaan HTTP GET ke API BMKG |
| `shared_preferences` | ^2.2.0 | Menyimpan lokasi, lokasi terpilih, dan cache prakiraan |
| `flutter_lints` | ^4.0.0 | Aturan analisis kode (dev dependency) |

Pustaka bawaan yang digunakan: `dart:convert`, `dart:async`, `dart:io`, dan Material 3 dari Flutter.

## Struktur folder

```
lib/
  main.dart
  models/weather_model.dart            # model data dan konversi JSON
  services/weather_service.dart        # permintaan HTTP dan penanganan error
  services/forecast_cache.dart         # penyimpanan respons terakhir per lokasi
  services/forecast_repository.dart    # pengambilan data dengan cadangan cache
  services/location_storage.dart       # lokasi favorit dan lokasi terpilih
  screens/home_screen.dart             # halaman utama
  screens/location_screen.dart         # halaman pilih dan tambah lokasi
  screens/detail_screen.dart           # halaman Detail Prakiraan (UAS)
  widgets/                             # kartu cuaca, saran, daftar, grafik, status
  utils/helpers.dart                   # format waktu, ikon, saran, konversi WIB
test/
  test_data.dart
  weather_model_test.dart
  weather_service_test.dart
  forecast_repository_test.dart
  helpers_test.dart
```

## Cara menjalankan

Prasyarat: Flutter SDK dengan Dart 3.3 atau lebih baru, serta emulator Android atau perangkat fisik.

```bash
git clone https://github.com/resalsilalahi/cuaca-bmkg-uas.git
cd <nama-repositori>
flutter pub get
flutter run
```

Menjalankan pengujian otomatis:

```bash
flutter test
```

Pengujian ini mencakup 14 kasus uji untuk model data, layanan HTTP, repositori dengan cache, dan fungsi pembantu.

## Catatan

- **Lokasi default** aplikasi adalah Kelurahan Kemayoran (kode 31.71.03.1001). Untuk berpindah lokasi, buka ikon lokasi di AppBar lalu masukkan kode wilayah tingkat IV yang valid, atau pilih dari daftar lokasi tersimpan.
- **Contoh kode wilayah**: 31.71.01.1001 (Gambir, Jakarta Pusat) dan 31.71.03.1001 (Kemayoran, Jakarta Pusat).
- **Endpoint API** yang digunakan adalah `https://api.bmkg.go.id/publik/prakiraan-cuaca?adm4={kode}`. Batas akses resmi adalah 60 permintaan per menit per IP.

## Sumber data dan atribusi

Data prakiraan cuaca berasal dari BMKG (Badan Meteorologi, Klimatologi, dan Geofisika) melalui layanan Data Prakiraan Cuaca Terbuka: https://data.bmkg.go.id/prakiraan-cuaca/

Dasar kode wilayah mengacu pada Keputusan Menteri Dalam Negeri Nomor 100.1.1-6117 Tahun 2022.
