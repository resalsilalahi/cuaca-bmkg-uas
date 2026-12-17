import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/weather_model.dart';

class WeatherException implements Exception {
  final String message;
  WeatherException(this.message);
  @override
  String toString() => message;
}

class WeatherService {
  // Endpoint perlu diverifikasi dengan membuka URL-nya di browser sebelum pengumpulan.
  // Lihat README.md bagian "Catatan endpoint".
  static const _host = 'api.bmkg.go.id';
  static const _path = '/publik/prakiraan-cuaca';

  final http.Client _client;
  WeatherService({http.Client? client}) : _client = client ?? http.Client();

  void close() => _client.close();

  /// Mengambil body JSON mentah dari API. Status selain 200 diubah menjadi WeatherException.
  Future<String> fetchRaw(String adm4) async {
    final uri = Uri.https(_host, _path, {'adm4': adm4});

    final http.Response res;
    try {
      res = await _client.get(uri).timeout(const Duration(seconds: 15));
    } on TimeoutException {
      throw WeatherException('Server BMKG tidak merespons. Coba lagi nanti.');
    } on SocketException {
      throw WeatherException('Tidak ada koneksi internet.');
    } on http.ClientException {
      throw WeatherException('Gagal terhubung ke server BMKG.');
    }

    switch (res.statusCode) {
      case 200:
        return utf8.decode(res.bodyBytes, allowMalformed: true);
      case 404:
        throw WeatherException('Kode wilayah "$adm4" tidak ditemukan.');
      case 429:
        throw WeatherException('Terlalu banyak permintaan (maks. 60/menit). Tunggu sebentar.');
      default:
        throw WeatherException('Server BMKG mengembalikan status ${res.statusCode}.');
    }
  }

  /// Mengubah body JSON menjadi WeatherData. Dipisah agar juga bisa dipakai untuk data cache.
  static WeatherData parse(String body) {
    try {
      final json = jsonDecode(body) as Map<String, dynamic>;
      final data = WeatherData.fromJson(json);
      if (data.forecasts.isEmpty) {
        throw WeatherException('Data prakiraan kosong untuk wilayah ini.');
      }
      return data;
    } on WeatherException {
      rethrow;
    } on FormatException {
      throw WeatherException('Respons server bukan JSON yang valid.');
    } on TypeError {
      throw WeatherException('Struktur data dari BMKG tidak sesuai harapan.');
    } on StateError {
      throw WeatherException('Data prakiraan tidak tersedia untuk wilayah ini.');
    }
  }

  Future<WeatherData> fetchForecast(String adm4) async => parse(await fetchRaw(adm4));
}
