import 'package:flutter/material.dart';

import '../utils/helpers.dart';

/// Ditampilkan saat data yang tampil berasal dari penyimpanan lokal, bukan dari API.
class CacheBanner extends StatelessWidget {
  final DateTime savedAt; // UTC
  const CacheBanner({super.key, required this.savedAt});

  @override
  Widget build(BuildContext context) {
    final w = toWib(savedAt);
    return Card(
      elevation: 0,
      color: Theme.of(context).colorScheme.tertiaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(children: [
          const Icon(Icons.cloud_off),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Tidak dapat memperbarui data. Menampilkan data tersimpan '
                  'dari ${tanggal(w)} ${jam(w)} WIB.',
            ),
          ),
        ]),
      ),
    );
  }
}
