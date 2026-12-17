import 'package:shared_preferences/shared_preferences.dart';

class CachedForecast {
  final String body; // JSON mentah dari BMKG
  final DateTime savedAt; // waktu penyimpanan (UTC)
  const CachedForecast(this.body, this.savedAt);
}

/// Menyimpan respons JSON terakhir per kode wilayah di perangkat.
class ForecastCache {
  static String _kBody(String adm4) => 'forecast_body_$adm4';
  static String _kTime(String adm4) => 'forecast_time_$adm4';

  Future<void> save(String adm4, String body) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kBody(adm4), body);
    await prefs.setString(_kTime(adm4), DateTime.now().toUtc().toIso8601String());
  }

  Future<CachedForecast?> load(String adm4) async {
    final prefs = await SharedPreferences.getInstance();
    final body = prefs.getString(_kBody(adm4));
    final time = prefs.getString(_kTime(adm4));
    if (body == null || time == null) return null;
    final savedAt = DateTime.tryParse(time);
    if (savedAt == null) return null;
    return CachedForecast(body, savedAt);
  }
}
