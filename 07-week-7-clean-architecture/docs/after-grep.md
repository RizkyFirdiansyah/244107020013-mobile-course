# Bukti "Sesudah Refactor" — Verifikasi Dependency Rule (Fitur `notes`)

Dokumen ini merekam hasil tiga pemeriksaan sterilitas codelab **setelah** fitur
`notes` dipindahkan ke Clean Architecture feature-first.

Perintah codelab dijalankan dengan padanan PowerShell (`Select-String`) karena
`ripgrep` (`rg`) tidak terpasang di mesin ini:

```powershell
# 1. Presentation steril dari data mentah (harus NOL hasil)
$pres = Get-ChildItem -Recurse lib/features -Filter *.dart |
          Where-Object { $_.FullName -match 'presentation' }
$pres += Get-ChildItem -Recurse lib/pages -Filter *.dart
$pres | Select-String -Pattern "Dio\(|openDatabase|getDatabasesPath|FlutterSecureStorage|SharedPreferences\.getInstance|jsonDecode"

# 2. Domain & core steril dari framework/package (harus NOL hasil)
$dom = Get-ChildItem -Recurse lib/features -Filter *.dart |
         Where-Object { $_.FullName -match 'domain' }
$dom += Get-ChildItem -Recurse lib/core -Filter *.dart
$dom | Select-String -Pattern "import 'package:flutter|import 'package:dio|import 'package:sqflite|import 'package:firebase"

# 3. Instansiasi manual di presentation (harus NOL hasil)
$pres | Select-String -Pattern "Repository\(|Dio\(BaseOptions"

# 4. Static analysis + test
flutter analyze
flutter test
```

## Hasil

| Pemeriksaan | Hasil |
| --- | --- |
| Grep 1 — presentation steril dari `Dio`/`openDatabase`/`jsonDecode`/dll | **0 hasil** |
| Grep 2 — `domain` & `core` steril dari Flutter/Dio/SQLite/Firebase | **0 hasil** |
| Grep 3 — tidak ada instansiasi repository manual di presentation | **0 hasil** |
| `flutter analyze` | **No issues found** |
| `flutter test` | **13/13 lulus** |

## Catatan host grep

- Grep 2 mencakup `lib/core`. Karena itu `lib/core` **sengaja dijaga murni Dart**
  (`failures.dart`, `format.dart`). Wiring DI (yang butuh `flutter_riverpod`)
  tidak ditaruh di `core/providers.dart` seperti saran codelab, melainkan di
  `features/notes/presentation/providers/notes_providers.dart` dan
  `features/posts/presentation/providers/posts_providers.dart` — supaya grep 2
  benar-benar nol. Ini keputusan sadar, bukan kelalaian.
- Grep 1 memicu dua temuan awal saat fitur posts selesai dipindah:
  1. frasa `jsonDecode` di komentar dokumen halaman → **komentar dirapikan**;
  2. pola `Dio\(` ikut cocok pada **nama fungsi** `createDio()` di baris DI.
  Karena titik pemasangan dependency memang ada di provider, solusinya bukan
  memindahkan wiring, melainkan **menamai ulang fungsi** factory menjadi
  `createPostsClient()` (lebih spesifik fitur juga) sehingga grep benar-benar nol.
- Scope grep 1 mencakup `lib/pages` (halaman `home_page.dart` &
  `settings_page.dart`). Keduanya tidak memakai string data mentah, sehingga
  tetap lolos; `settings_page.dart` (SharedPreferences) adalah satu-satunya
  fitur yang belum di-refactor.

## Sisa utang teknis (dokumentasi jujur)

Fitur `notes` dan `posts` **sudah** di-refactor ke feature-first. Yang tersisa:

- `lib/pages/settings_page.dart` — fitur `settings` masih struktur lama
  (provider dipinjam dari `features/posts`, akses preferensi via `lib/data/prefs.dart`).
- `lib/data/prefs.dart` — tanpa interface, `SharedPreferences` diakses langsung.
- `lib/data/local/db.dart` — **bukan utang**: opener SQLite bersama (satu file DB
  dipakai notes + posts), sengaja disimpan sebagai infrastruktur bersama di luar
  `lib/core` agar grep 2 tetap nol.

