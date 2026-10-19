import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers.dart';

/// Halaman pengaturan.
///
/// Isinya hanya satu toggle `forceOffline` **in-memory** (tanpa penyimpanan
/// eksternal) oleh karena itu fitur ini **tidak dibuatkan layer domain/data**.
/// Membuat entity + repository interface + implementasi hanya untuk boolean di
/// memori adalah over-engineering (lihat `docs/ai_challenge.md`). Toggle
/// lintas fitur ini ditempatkan di `lib/app/providers.dart`, bukan di fitur
/// tertentu, agar tidak terjadi impor antar-presentation.
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final forceOffline = ref.watch(forceOfflineProvider);
    return ListView(
      children: [
        SwitchListTile(
          title: const Text('Paksa mode offline'),
          subtitle: const Text(
            'Mencegah refresh jaringan agar demo dapat diuji tanpa Wi-Fi.',
          ),
          value: forceOffline,
          onChanged: (_) => ref.read(forceOfflineProvider.notifier).toggle(),
        ),
      ],
    );
  }
}
