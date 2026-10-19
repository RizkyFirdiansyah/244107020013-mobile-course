# Bukti "Sebelum Refactor" — Pemeriksaan Pelanggaran Layer

Dokumen ini merekam kondisi **sebelum** refactor Clean Architecture (Praktikum 0 /
Pemetaan file ke layer). Isinya: pemetaan file → layer, hasil tiga grep verifikasi
codelab, dan daftar masalah struktural yang menjadi target refactor.

Snapshot git sebelum refactor: `chore: snapshot before clean architecture`.

> Catatan lingkungan: `ripgrep` (`rg`) tidak terpasang di mesin ini, sehingga
> perintah codelab dijalankan dengan padanan `Select-String` (PowerShell). Pola
> regex-nya dibuat identik dengan codelab.

---

## 1. Pemetaan file ke layer (kondisi awal)

| File | Layer saat ini | Masalah |
| --- | --- | --- |
| `lib/pages/notes_page.dart` | presentation | Mendefinisikan provider + DI (`NoteRepository()`) di dalam file page; memanggil repository konkret langsung tanpa use case. |
| `lib/pages/note_detail_page.dart` | presentation | Provider detail didefinisikan inline; memanggil repository konkret. |
| `lib/pages/posts_page.dart` | presentation | Memanggil `data/sync.dart` langsung (wiring bercampur dengan data). |
| `lib/pages/settings_page.dart` | presentation | Memakai provider yang didefinisikan di layer data (`data/sync.dart`). |
| `lib/widgets/note_tile.dart` | presentation (widget global) | Tidak di dalam folder fitur; bergantung pada model data `data/local/note.dart`. |
| `lib/data/repositories/note_repository.dart` | data (+kontrak tercampur) | Tidak ada `abstract` interface; interface dan implementasi jadi satu kelas konkret. |
| `lib/data/local/note.dart` | data | Entity dan mapping (`toMap`/`fromMap`) tercampur dalam satu kelas bisnis. |
| `lib/data/sync.dart` | data (campur DI + use case + cache) | `dioProvider`, `forceOfflineProvider` (DI) menyempil di data; logika `syncNotes` bercampur dengan cache. |
| `lib/data/prefs.dart` | data | Tanpa interface; akses `SharedPreferences` langsung. |
| `lib/data/api_client.dart` | data | OK: hanya dipakai repository/layer data. |
| `lib/main.dart` | composition root | Router + definisi halaman bercampur. |

## 2. Hasil tiga grep verifikasi codelab (kondisi awal)

Perintah codelab (dijalankan dengan padanan PowerShell):

```powershell
# 1. Presentation steril dari data mentah
Get-ChildItem -Recurse lib/pages,lib/widgets -Filter *.dart |
  Select-String -Pattern 'Dio\(|http\.|openDatabase|SharedPreferences\.getInstance|FlutterSecureStorage'

# 2. Logika bisnis di dalam UI
Get-ChildItem -Recurse lib/pages,lib/widgets -Filter *.dart |
  Select-String -Pattern 'DateFormat|jsonDecode|\.toIso8601String'

# 3. Instansiasi manual (DI bocor)
Get-ChildItem -Recurse lib/pages,lib/providers -Filter *.dart |
  Select-String -Pattern 'Repository\(|Dio\(BaseOptions'
```

### Grep 1 — presentation menyentuh jaringan/database langsung

**Hasil: kosong di `lib/pages` dan `lib/widgets`.**

Sisi baiknya, penulis sebelumnya sudah memusatkan akses data di provider, sehingga
pada level tekstual presentation tidak lagi memanggil `Dio()`, `openDatabase`, atau
`SharedPreferences` secara langsung. Namun ini bukan jaminan arah dependensi sudah
benar (lihat bagian 3).

### Grep 2 — logika bisnis/formatting di presentation

**Hasil di `lib/pages`/`lib/widgets`: kosong.**
**Kontrol di seluruh `lib`:**

```
lib/data/prefs.dart:19:      await prefs.setString(_lastOpenedKey, DateTime.now().toIso8601String());
lib/data/sync.dart:36:       return Post.fromJson(jsonDecode(payload) as Map<String, dynamic>);
lib/data/sync.dart:51:       'cached_at': DateTime.now().toIso8601String(),
lib/data/local/note.dart:20: 'updated_at': updatedAt.toIso8601String(),
```

Temuan berada di layer data, bukan UI. Artinya serialisasi tanggal/JSON menempel
pada model `Note` (`lib/data/local/note.dart`) — inilah campur-aduk entity & model
yang harus dipisah.

### Grep 3 — instansiasi manual (DI bocor)

**Hasil di `lib/pages`/`lib/providers`:**

```
lib/pages/notes_page.dart:10: (ref) => NoteRepository(),
```

Ini pelanggaran DI yang jelas: `notes_page.dart` (presentation) secara eksplisit
menginstansiasi repository konkret, dan **tidak ada `lib/providers`** sebagai lokasi
wiring terpusat.

## 3. Tiga pelanggaran klasik yang jadi target refactor

1. **Entity tercampur model.** `lib/data/local/note.dart` menyatukan objek bisnis
   `Note` dengan `toMap`/`fromMap` (detail penyimpanan SQLite) → pecah menjadi
   `domain/entities/note.dart` (murni) dan `data/models/note_model.dart` (mapping).
2. **Tidak ada interface repository.** `NoteRepository` adalah kelas konkret; domain
   bergantung pada implementasi, bukan abstraksi → pecah menjadi interface di
   `domain/repositories/` dan implementasi di `data/repositories/`.
3. **DI bocor ke presentation.** Repository diinstansiasi di file page dan provider
   tersebar (`data/sync.dart`, `data/repositories/note_repository.dart`,
   `notes_page.dart`) → pusatkan wiring di
   `features/notes/presentation/providers/notes_providers.dart`.

Setelah Praktikum 3, target ketiga pemeriksaan di atas adalah **nol hasil** di
presentation, dan domain steril dari Flutter/Dio/SQLite/Firebase.
