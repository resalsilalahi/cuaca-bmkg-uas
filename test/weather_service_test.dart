import 'package:cuaca_bmkg/services/weather_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'test_data.dart';

WeatherService serviceWith(http.Response res) =>
    WeatherService(client: MockClient((_) async => res));

void main() {
  const code = '31.71.03.1001';

  test('status 200 menghasilkan WeatherData', () async {
    final data = await serviceWith(http.Response(sampleBody(), 200)).fetchForecast(code);
    expect(data.lokasi.desa, 'Kemayoran');
    expect(data.forecasts.length, 2);
  });

  test('status 404 menghasilkan pesan kode wilayah tidak ditemukan', () async {
    await expectLater(
      serviceWith(http.Response('', 404)).fetchForecast('00.00.00.0000'),
      throwsA(predicate((e) => e is WeatherException && e.message.contains('tidak ditemukan'))),
    );
  });

  test('status 429 menghasilkan pesan batas akses', () async {
    await expectLater(
      serviceWith(http.Response('', 429)).fetchForecast(code),
      throwsA(predicate((e) => e is WeatherException && e.message.contains('Terlalu banyak'))),
    );
  });

  test('body bukan JSON menghasilkan WeatherException', () async {
    await expectLater(
      serviceWith(http.Response('bukan json', 200)).fetchForecast(code),
      throwsA(predicate((e) => e is WeatherException && e.message.contains('bukan JSON'))),
    );
  });

  test('struktur JSON tanpa data menghasilkan WeatherException', () async {
    await expectLater(
      serviceWith(http.Response('{"data": []}', 200)).fetchForecast(code),
      throwsA(isA<WeatherException>()),
    );
  });
}
