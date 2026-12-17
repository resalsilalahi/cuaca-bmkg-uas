import 'package:cuaca_bmkg/services/forecast_cache.dart';
import 'package:cuaca_bmkg/services/forecast_repository.dart';
import 'package:cuaca_bmkg/services/weather_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_data.dart';

void main() {
  const code = '31.71.03.1001';

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('data segar dari API disimpan ke cache', () async {
    final repo = ForecastRepository(
      service: WeatherService(
        client: MockClient((_) async => http.Response(sampleBody(), 200)),
      ),
    );
    final loaded = await repo.load(code);
    expect(loaded.fromCache, isFalse);
    expect(await ForecastCache().load(code), isNotNull);
    repo.dispose();
  });

  test('saat API gagal (429), data tersimpan ditampilkan', () async {
    await ForecastCache().save(code, sampleBody());
    final repo = ForecastRepository(
      service: WeatherService(client: MockClient((_) async => http.Response('', 429))),
    );
    final loaded = await repo.load(code);
    expect(loaded.fromCache, isTrue);
    expect(loaded.data.lokasi.desa, 'Kemayoran');
    repo.dispose();
  });

  test('saat API gagal dan cache kosong, error diteruskan', () async {
    final repo = ForecastRepository(
      service: WeatherService(client: MockClient((_) async => http.Response('', 500))),
    );
    await expectLater(repo.load(code), throwsA(isA<WeatherException>()));
    repo.dispose();
  });
}
