import 'package:flutter/material.dart';

import '../services/forecast_repository.dart';
import '../services/location_storage.dart';
import '../utils/helpers.dart';
import '../widgets/cache_banner.dart';
import '../widgets/current_weather_card.dart';
import '../widgets/forecast_sections.dart';
import '../widgets/state_views.dart';
import 'detail_screen.dart';
import 'location_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _repo = ForecastRepository();
  final _storage = LocationStorage();

  String _code = LocationStorage.defaultCode;
  late Future<LoadedForecast> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  @override
  void dispose() {
    _repo.dispose();
    super.dispose();
  }

  /// Membaca lokasi terpilih (jika tidak diberikan), lalu memuat data dari API atau cache.
  Future<LoadedForecast> _load({String? code}) async {
    _code = code ?? await _storage.getSelected();
    return _repo.load(_code);
  }

  void _reload() {
    setState(() {
      _future = _load(code: _code);
    });
  }

  Future<void> _pullRefresh() async {
    _reload();
    try {
      await _future;
    } catch (_) {
      // Error ditampilkan oleh FutureBuilder.
    }
  }

  Future<void> _pickLocation() async {
    final code = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => LocationScreen(currentCode: _code)),
    );
    if (code != null) {
      await _storage.setSelected(code);
      if (!mounted) return;
      setState(() {
        _future = _load(code: code);
      });
    }
  }

  void _openDetail() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => DetailScreen(code: _code)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cuaca BMKG'),
        actions: [
          IconButton(
            tooltip: 'Detail prakiraan',
            onPressed: _openDetail,
            icon: const Icon(Icons.bar_chart),
          ),
          IconButton(
            tooltip: 'Muat ulang',
            onPressed: _reload,
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: 'Ganti lokasi',
            onPressed: _pickLocation,
            icon: const Icon(Icons.edit_location_alt),
          ),
        ],
      ),
      // Saat memuat ulang, data lama tetap tampil (tidak diganti layar loading).
      body: FutureBuilder<LoadedForecast>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return ErrorView(
              message: snapshot.error.toString(),
              onRetry: _reload,
            );
          }
          if (!snapshot.hasData) return const LoadingView();
          return _buildContent(snapshot.data!);
        },
      ),
    );
  }

  Widget _buildContent(LoadedForecast loaded) {
    final data = loaded.data;
    final now = data.current;
    final next = data.next24h;
    final analisis = data.diperbarui == null ? null : toWib(data.diperbarui!);

    return RefreshIndicator(
      onRefresh: _pullRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          if (loaded.fromCache) ...[
            CacheBanner(savedAt: loaded.cachedAt!),
            const SizedBox(height: 12),
          ],
          CurrentWeatherCard(lokasi: data.lokasi, f: now),
          const SizedBox(height: 12),
          AdviceCard(next: next),
          const SizedBox(height: 20),
          Text('24 Jam ke Depan', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          HourlyList(items: next),
          const SizedBox(height: 20),
          Text('Prakiraan 3 Hari', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          DailyList(days: data.days),
          const SizedBox(height: 16),
          Center(
            child: Text(
              'Sumber data: BMKG (Badan Meteorologi, Klimatologi, dan Geofisika)'
                  '${analisis != null ? '\nData dianalisis ${tanggal(analisis)} ${jam(analisis)} WIB' : ''}',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}
