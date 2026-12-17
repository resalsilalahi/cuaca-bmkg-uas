import 'package:flutter/material.dart';

import '../models/weather_model.dart';
import '../services/forecast_repository.dart';
import '../utils/helpers.dart';
import '../widgets/cache_banner.dart';
import '../widgets/state_views.dart';
import '../widgets/temp_chart.dart';

/// Halaman baru UAS: detail prakiraan per hari, grafik suhu, dan rincian per 3 jam.
class DetailScreen extends StatefulWidget {
  final String code;
  const DetailScreen({super.key, required this.code});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  final _repo = ForecastRepository();
  late Future<LoadedForecast> _future;
  int _hari = 0;

  @override
  void initState() {
    super.initState();
    _future = _repo.load(widget.code);
  }

  @override
  void dispose() {
    _repo.dispose();
    super.dispose();
  }

  void _reload() {
    setState(() {
      _future = _repo.load(widget.code);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Prakiraan')),
      body: FutureBuilder<LoadedForecast>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return ErrorView(message: snapshot.error.toString(), onRetry: _reload);
          }
          if (!snapshot.hasData) return const LoadingView();
          return _content(snapshot.data!);
        },
      ),
    );
  }

  Widget _content(LoadedForecast loaded) {
    final days = loaded.data.days;
    final idx = _hari.clamp(0, days.length - 1);
    final day = days[idx];
    final lokasi = loaded.data.lokasi;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(lokasi.namaSingkat, style: Theme.of(context).textTheme.titleLarge),
        Text('${lokasi.kotkab}, ${lokasi.provinsi}'),
        const SizedBox(height: 12),
        if (loaded.fromCache) ...[
          CacheBanner(savedAt: loaded.cachedAt!),
          const SizedBox(height: 12),
        ],
        SizedBox(
          height: 40,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: days.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, i) => ChoiceChip(
              label: Text(labelHari(days[i].date, i)),
              selected: i == idx,
              onSelected: (_) => setState(() => _hari = i),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text('Suhu per 3 jam (${day.suhuMin.round()}° – ${day.suhuMax.round()}°)',
            style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        SizedBox(height: 180, child: TempChart(slots: day.slots)),
        const SizedBox(height: 16),
        Text('Rincian', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 4),
        for (final f in day.slots) _SlotTile(f: f),
        const SizedBox(height: 16),
        const Center(
          child: Text(
            'Sumber data: BMKG (Badan Meteorologi, Klimatologi, dan Geofisika)',
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }
}

class _SlotTile extends StatelessWidget {
  final Forecast f;
  const _SlotTile({required this.f});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(ikonCuaca(f.cuaca, malam: f.isNight)),
      title: Text('${jam(f.local)} • ${f.suhu.round()}°C • ${f.cuaca}'),
      subtitle: Text(
        'Lembap ${f.kelembapan}% • Angin ${f.angin.toStringAsFixed(1)} km/j dari '
            '${f.arahAngin} • Awan ${f.awan}% • Jarak pandang ${f.jarakPandang}',
      ),
    );
  }
}
