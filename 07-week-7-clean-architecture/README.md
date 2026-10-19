# Laporan Praktikum Mingguan: Minggu 07 — Clean Architecture (Feature-First)

> Project **week5_offline_notes** yang di-refactor menjadi Clean Architecture
> feature-first. Perilaku aplikasi tetap identik; yang berubah adalah **arah
> panah dependensi** dan pemisahan layer, bukan kedalaman folder.

---

## 1. Tujuan

- Menerapkan prinsip SOLID dan separation of concerns di Flutter.
- Membedakan struktur feature-first vs layer-first beserta trade-off-nya.
- Menerapkan tiga layer (presentation, domain, data) dengan **dependency rule**
  (dependensi hanya mengarah ke dalam).
- Membedakan **entity** vs **model**, serta peran repository interface,
  repository impl, use case, dan dependency injection.
- Menguji use case dengan **repository palsu** tanpa database/jaringan sungguhan.

---

## 2. Arah dependensi (diagram layer)

```
   presentation  ──►  domain  ◄──  data
 (widget,        (entity,        (model, repository impl,
  provider,       repository      SQLite, Dio,
  router)         interface,      secure storage)
                  use case,
                  failure)

  Ketergantungan hanya mengarah ke dalam.
  domain tidak tahu Flutter, Dio, SQLite, maupun Firebase.
```

---

## 3. Struktur fitur `notes` (target codelab)

```text
lib/
├── core/
│   ├── failures.dart        # Failure domain (murni Dart)
│   └── format.dart          # formatDateTime + parseNoteId (murni Dart)
├── features/
│   ├── notes/
│   │   ├── domain/
│   │   │   ├── entities/note.dart
│   │   │   ├── repositories/note_repository.dart   # interface!
│   │   │   └── usecases/get_notes.dart
│   │   │       usecases/sync_notes.dart
│   │   ├── data/
│   │   │   ├── models/note_model.dart
│   │   │   └── repositories/note_repository_impl.dart
│   │   └── presentation/
│   │       ├── providers/notes_providers.dart      # satu-satunya tempat DI
│   │       ├── pages/notes_page.dart
│   │       ├── pages/note_detail_page.dart
│   │       └── widgets/note_tile.dart
│   └── posts/
│       ├── domain/
│       │   ├── entities/post.dart
│       │   ├── repositories/post_repository.dart   # interface!
│       │   └── usecases/refresh_posts.dart
│       ├── data/
│       │   ├── models/post_model.dart
│       │   ├── api_client.dart
│       │   └── repositories/post_repository_impl.dart
│       └── presentation/
│           ├── providers/posts_providers.dart      # DI + toggle offline
│           └── pages/posts_page.dart
├── data/
│   ├── local/                # infrastruktur SQLite bersama (notes + posts)
│   └── prefs.dart            # LEGACY (fitur settings, menunggu migrasi)
├── pages/
│   ├── home_page.dart        # shell navigasi
│   └── settings_page.dart    # LEGACY (fitur settings, menunggu migrasi)
├── routes.dart               # GoRouter + konstanta rute
└── main.dart
```

---

## 4. Fitur utama aplikasi

- **Catatan (notes)**: CRUD lokal SQLite, penanda `dirty`, tombol sinkron,
  detail `/note/:id` — **sudah di-refactor ke Clean Architecture**.
- **Posts (cache-first)**: `GET /posts` JSONPlaceholder dengan cache `cached_posts`
  dan `forceOfflineProvider` (deterministik untuk demo offline) —
  **sudah di-refactor ke Clean Architecture**.
- **Pengaturan (settings)**: toggle `forceOffline` — masih struktur lama
  (`lib/pages/settings_page.dart` + `lib/data/prefs.dart`) menjadi
  **utang teknis terdokumentasi** (lihat `docs/after-grep.md`).

---

## 5. Stack teknologi

- Flutter (Dart ^3.13.2)
- `flutter_riverpod` — manajemen state + DI
- `go_router` — navigasi deklaratif
- `sqflite` (+ `sqflite_common_ffi` untuk Windows, `sqflite_common_ffi_web` untuk web)
- `dio` — HTTP client
- `shared_preferences` — preferensi key-value

---

## 6. Cara menjalankan

```bash
flutter pub get
flutter run -d windows      # atau: -d chrome / emulator Android
flutter analyze
flutter test
```

---

## 7. Hasil yang dicapai

### Verifikasi dependency rule (3 grep)

Perintah dan hasil lengkap ada di [`docs/after-grep.md`](docs/after-grep.md).

| Pemeriksaan | Hasil |
|---|---|
| Presentation steril dari `Dio`/`openDatabase`/`jsonDecode`/dll | **0 hasil** |
| `domain` & `core` steril dari Flutter/Dio/SQLite/Firebase | **0 hasil** |
| Tidak ada instansiasi repository manual di presentation | **0 hasil** |
| `flutter analyze` | **No issues found** |
| `flutter test` | **13/13 lulus** |

### Peta pemindahan file

| File lama | Tujuan baru |
|---|---|
| `data/local/note.dart` | `domain/entities/note.dart` + `data/models/note_model.dart` |
| `data/repositories/note_repository.dart` | `domain/repositories/note_repository.dart` (interface) + `data/repositories/note_repository_impl.dart` |
| `data/sync.dart` (`syncNotes`) | `domain/usecases/sync_notes.dart` (use case `SyncNotes`) |
| `data/models/post.dart` | `features/posts/domain/entities/post.dart` + `features/posts/data/models/post_model.dart` |
| `data/api_client.dart` | `features/posts/data/api_client.dart` |
| `data/sync.dart` (posts + DI + toggle) | `features/posts/data/repositories/post_repository_impl.dart` + `features/posts/presentation/providers/posts_providers.dart` |
| `pages/notes_page.dart` (provider + DI) | `features/notes/presentation/providers/notes_providers.dart` |
| `pages/notes_page.dart` (widget) | `features/notes/presentation/pages/notes_page.dart` |
| `pages/note_detail_page.dart` | `features/notes/presentation/pages/note_detail_page.dart` |
| `widgets/note_tile.dart` | `features/notes/presentation/widgets/note_tile.dart` |
| `pages/posts_page.dart` | `features/posts/presentation/pages/posts_page.dart` |
| `main.dart` (HomePage + router) | `pages/home_page.dart` + `routes.dart` |

### Pengujian

- `test/get_notes_test.dart` — use case `GetNotes` (sukses + failure) dan
  `SyncNotes` (lewati bila 0 dirty; kirim bila ada dirty) dengan **repository palsu**
  yang `implements` interface domain (tanpa SQLite).
- `test/refresh_posts_test.dart` — use case `RefreshPosts` (fetch → cache, dan
  gagal jaringan tanpa menulis cache) dengan repository palsu (tanpa Dio/SQLite).
- `test/note_test.dart` — mapping model + provider dengan repository palsu.
- `test/format_test.dart` — fungsi murni `formatDateTime` & `parseNoteId`.

---

## 8. Bukti visual (before / after)

- **Before** (kode pra-refactor Minggu 5, perilaku yang sama):

  | Tampilan | Gambar |
  | :---: | :--- |
  | Daftar catatan | ![before notes list](./screenshots/before-notes-list.png) |
  | Setelah sinkron | ![before notes synced](./screenshots/before-notes-synced.png) |
  | Detail catatan | ![before note detail](./screenshots/before-note-detail.png) |

- **After** (kode refactor):

  | Tampilan | Gambar |
  | :---: | :--- |
  | Daftar catatan | ![after notes list](./screenshots/after-notes-list.png) |
  | Setelah sinkron | ![after notes synced](./screenshots/after-notes-synced.png) |
  | Detail catatan | ![after note detail](./screenshots/after-note-detail.png) |
  | `analyze` + `test` | ![after test output](./screenshots/after-test-output.png) |

> UI before/after identik — itulah bukti bahwa refactor hanya mengubah struktur,
> bukan perilaku.

---

## 9. Dokumentasi pendukung

- [`docs/00-before-grep.md`](docs/00-before-grep.md) — pemetaan file + bukti
  pelanggaran sebelum refactor.
- [`docs/after-grep.md`](docs/after-grep.md) — hasil 3 grep verifikasi sesudah refactor.
- [`docs/ai_challenge.md`](docs/ai_challenge.md) — prompt, output AI, tabel
  usulan-vs-keputusan-final, dan alasan teknis.

---

## 10. Refleksi singkat

- **Mengapa interface repository harus di `domain`?** Agar domain tidak bergantung
  pada implementasi. Bila ditaruh di `data`, domain akan mengimpor infrastruktur
  dan pengujian akan butuh SQLite sungguhan.
- **Kapan use case dibutuhkan?** Saat operasi menggabungkan >1 repository atau punya
  aturan bisnis (mis. `SyncNotes` yang melewati upload bila tidak ada dirty).
  CRUD satu-baris cukup repository → notifier.
- **Biaya over-engineering?** Satu use case per CRUD satu-baris menambah file dan
  kedalaman navigasi tanpa manfaat perilaku — mahal untuk tim kecil.
- **Yang saya tolak dari usulan AI?** Provider lintas-fitur di `lib/core` (melanggar
  grep sterilitas) dan use case per CRUD (over-engineering). Rinciannya di
  [`docs/ai_challenge.md`](docs/ai_challenge.md).
