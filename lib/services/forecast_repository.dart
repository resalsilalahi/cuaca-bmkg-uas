import '../models/weather_model.dart';
import 'forecast_cache.dart';
import 'weather_service.dart';

/// Hasil pemuatan: data segar dari API, atau data tersimpan jika API gagal.
class LoadedForecast {
  final WeatherData data;
  final DateTime? cachedAt; // null berarti data segar dari API
  const LoadedForecast(this.data, this.cachedAt);

  bool get fromCache => cachedAt != null;
}

/// Mengambil data dari API lalu menyimpannya. Jika API gagal, memakai data tersimpan.
class ForecastRepository {
  final WeatherService _service;
  final ForecastCache _cache;

  ForecastRepository({WeatherService? service, ForecastCache? cache})
      : _service = service ?? WeatherService(),
        _cache = cache ?? ForecastCache();

  Future<LoadedForecast> load(String adm4) async {

    try {
      final body = await _service.fetchRaw(adm4);
      final data = WeatherService.parse(body);
      await _cache.save(adm4, body);
      return LoadedForecast(data, null);
    } on WeatherException {
      final cached = await _cache.load(adm4);
      if (cached == null) rethrow;
      return LoadedForecast(WeatherService.parse(cached.body), cached.savedAt);
    }
  }

  void dispose() => _service.close();
}
