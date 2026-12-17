import 'package:cuaca_bmkg/models/weather_model.dart';
import 'package:cuaca_bmkg/utils/helpers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_data.dart';

void main() {
  final forecasts = WeatherData.fromJson(sampleJson()).forecasts;

  test('saran menyebut payung jika ada prakiraan hujan', () {
    expect(saranCuaca(forecasts).text, contains('payung'));
  });

  test('saran menyatakan aman jika tidak ada hujan dan tidak panas', () {
    expect(saranCuaca([forecasts.first]).text, contains('aman'));
  });

  test('ikon hujan memakai Icons.umbrella', () {
    expect(ikonCuaca('Hujan Ringan', malam: false), Icons.umbrella);
  });

  test('toWib menggeser waktu UTC 7 jam ke depan', () {
    expect(toWib(DateTime.utc(2026, 10, 21, 0)).hour, 7);
  });
}
