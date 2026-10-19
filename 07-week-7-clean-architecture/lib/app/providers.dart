/// Provider lintas fitur (composition / shared app state).
///
/// Berada di `lib/app/` — **bukan** di `lib/features/*` — supaya tidak ada
/// fitur yang harus mengimpor presentation fitur lain (larangan codelab:
/// "fitur berkomunikasi via rute, bukan import"), dan bukan di `lib/core`
/// agar `lib/core` tetap murni Dart (lihat verifikasi grep #2).
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Toggle simulasi offline yang deterministik, agar demo dan testing tidak
/// bergantung pada kondisi jaringan sungguhan.
///
/// Toggle ini dikonsumsi halaman Pengaturan (menampilkan/mengubah) dan halaman
/// Posts (memutuskan apakah refresh boleh berjalan) — keduanya konsumen, bukan
/// pemilik, sehingga state-nya tidak diletakkan di salah satu fitur.
class ForceOfflineNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void toggle() => state = !state;
}

final forceOfflineProvider = NotifierProvider<ForceOfflineNotifier, bool>(
  ForceOfflineNotifier.new,
);
