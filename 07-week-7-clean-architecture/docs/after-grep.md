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
| `flutter test` | **5/5 lulus** |

## Catatan host grep

- Grep 2 mencakup `lib/core`. Karena itu `lib/core` **sengaja dijaga murni Dart**
  (`failures.dart`). Wiring DI (yang butuh `flutter_riverpod`) tidak ditaruh di
  `core/providers.dart` seperti saran codelab, melainkan di
  `features/notes/presentation/providers/notes_providers.dart` — supaya grep 2
  benar-benar nol. Ini keputusan sadar, bukan kelalaian.
- Scope grep 1 mencakup `lib/pages` (halaman legacy `posts_page.dart` &
  `settings_page.dart`). Keduanya belum memakai string data mentah, sehingga
  tetap lolos; migrasi penuh keduanya masuk agenda "fitur kedua".

## Sisa utang teknis (dokumentasi jujur)

Fitur `posts` dan `settings` **belum** di-refactor ke feature-first (menunggu
keputusan fitur kedua). File yang masih legacy: `lib/data/api_client.dart`,
`lib/data/models/post.dart`, `lib/data/sync.dart`, `lib/data/prefs.dart`,
`lib/data/local/db.dart` (opener SQLite bersama — infrastruktur), serta
`lib/pages/posts_page.dart` dan `lib/pages/settings_page.dart`.
