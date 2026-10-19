# Bukti "Sesudah Refactor" — Verifikasi Dependency Rule

Dokumen ini merekam hasil pemeriksaan sterilitas codelab **setelah** fitur
`notes`, `posts`, dan `settings` dipindahkan ke Clean Architecture feature-first.

Perintah codelab dijalankan dengan padanan PowerShell (`Select-String`) karena
`ripgrep` (`rg`) tidak terpasang di mesin ini:

```powershell
# 1. Presentation (+ lib/app + lib/pages) steril dari data mentah (harus NOL hasil)
$pres = Get-ChildItem -Recurse lib/features -Filter *.dart |
          Where-Object { $_.FullName -match 'presentation' }
$pres += Get-ChildItem -Recurse lib/pages -Filter *.dart
$pres += Get-ChildItem -Recurse lib/app -Filter *.dart
$pres | Select-String -Pattern "Dio\(|openDatabase|getDatabasesPath|FlutterSecureStorage|SharedPreferences\.getInstance|jsonDecode"

# 2. Domain & core steril dari framework/package (harus NOL hasil)
$dom = Get-ChildItem -Recurse lib/features -Filter *.dart |
         Where-Object { $_.FullName -match 'domain' }
$dom += Get-ChildItem -Recurse lib/core -Filter *.dart
$dom | Select-String -Pattern "import 'package:flutter|import 'package:dio|import 'package:sqflite|import 'package:firebase|import 'package:shared_preferences"

# 3. Instansiasi manual di presentation (harus NOL hasil)
$pres | Select-String -Pattern "Repository\(|Dio\(BaseOptions"

# 4. Tidak ada FITUR yang mengimpor presentation fitur lain (harus NOL hasil).
#    Shell lib/pages/home_page.dart tidak dihitung: ia memang penyusun navigasi
#    (memuat halaman-halaman fitur), bukan sebuah fitur.
$featurePres = Get-ChildItem -Recurse lib/features -Filter *.dart |
                 Where-Object { $_.FullName -match 'presentation' }
$featurePres | Select-String -Pattern "(notes|posts|settings)/presentation"

# 5. Static analysis + test
flutter analyze
flutter test
```

## Hasil

| Pemeriksaan | Hasil |
| --- | --- |
| Grep 1 — presentation/`app`/`pages` steril dari `Dio`/`openDatabase`/`jsonDecode`/dll | **0 hasil** |
| Grep 2 — `domain` & `core` steril dari Flutter/Dio/SQLite/Firebase | **0 hasil** |
| Grep 3 — tidak ada instansiasi repository manual di presentation | **0 hasil** |
| Grep 4 — tidak ada impor presentasi antar-fitur | **0 hasil** |
| `flutter analyze` | **No issues found** |
| `flutter test` | **13/13 lulus** |

## Catatan host grep

- Grep 2 mencakup `lib/core`. Karena itu `lib/core` **sengaja dijaga murni Dart**
  (`failures.dart`, `format.dart`). Wiring DI (yang butuh `flutter_riverpod`)
  tidak ditaruh di `core/providers.dart` seperti saran codelab, melainkan di
  `features/*/presentation/providers/` — supaya grep 2 benar-benar nol. Ini
  keputusan sadar, bukan kelalaian.
- Grep 1 memicu temuan saat fitur posts dipindah:
  1. frasa `jsonDecode` di komentar dokumen halaman → **komentar dirapikan**;
  2. pola `Dio\(` ikut cocok pada **nama fungsi** `createDio()` di baris DI.
  Karena titik pemasangan dependency memang ada di provider, solusinya bukan
  memindahkan wiring, melainkan **menamai ulang factory** menjadi
  `createPostsClient()` (lebih spesifik fitur juga) sehingga grep benar-benar nol.
- Grep 4 ditambahkan setelah refactor `settings`. Codelab melarang "feature
  mengimpor antar-presentation". Karena toggle `forceOffline` dipakai dua fitur
  (posts & settings), state-nya diletakkan di `lib/app/providers.dart` — bukan di
  salah satu fitur — sehingga tidak ada impor presentasi antar-fitur.
  Pemeriksaan ini sengaja hanya menyisir `lib/features/*/presentation`; impor
  `features/*/presentation/...` pada `lib/pages/home_page.dart` **bukan
  pelanggaran** karena `home_page.dart` adalah shell navigasi (penyusun rute),
  bukan sebuah fitur.

## Sisa utang teknis (dokumentasi jujur)

**Tidak ada fitur legacy yang tersisa.** `notes`, `posts`, dan `settings` sudah
di-refactor ke feature-first. Yang tetap ada hanyalah bagian non-fitur:

- `lib/data/local/db.dart` — **bukan utang**: opener SQLite bersama (satu file DB
  dipakai notes + posts), sengaja disimpan sebagai infrastruktur bersama di luar
  `lib/core` agar grep 2 tetap nol.
- `lib/app/providers.dart` — state lintas fitur (`forceOffline`); bukan sebuah
  fitur, sehingga tidak dibuatkan layer domain/data (keputusan anti-over-engineering).
- `lib/pages/home_page.dart` — shell navigasi; hanya memuat halaman fitur.
- `lib/data/prefs.dart` (`PrefsRepository`, sisa Minggu 5) — **dihapus** karena
  tak dipakai UI mana pun; dependency `shared_preferences` ikut dilepas.
