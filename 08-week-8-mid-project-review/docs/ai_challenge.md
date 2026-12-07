# AI Challenge — Clean Architecture (Minggu 7)

Dokumen ini menyimpan **prompt**, **output awal AI**, **tabel usulan-vs-keputusan-final**,
serta hasil verifikasi sesuai tanggung jawab teknis codelab.

---

## 1. Prompt yang diberikan

Prompt disesuaikan dari "AI Prompt Challenge" codelab untuk project `week5_offline_notes`
(catatan lokal + cache posts + toggle offline):

```
Project Flutter saya: week5_offline_notes (CRUD catatan SQLite, cache-first posts via
Dio, toggle force-offline). Kondisi kini: folder lib/{data, pages, widgets},
repository tercampur dengan implementasi, provider + DI didefinisikan di file page,
model Note menggabungkan entity + mapping toMap/fromMap.
Tugas:
1. Usulkan struktur feature-first Clean Architecture (presentation/domain/data)
   untuk fitur notes (dan opsional posts).
2. Untuk tiap file lama, sebutkan tujuan barunya (pindah/pecah/hapus).
3. Tandai bagian yang over-engineering bila diterapkan ke CRUD sederhana,
   dan kapan use case benar-benar dibutuhkan vs repository langsung.
4. Tunjukkan wiring DI dengan Riverpod (tanpa package DI tambahan).
Jelaskan trade-off setiap keputusan.
```

## 2. Output awal AI (ringkasan)

AI menyarankan:

1. **Struktur feature-first**: `lib/core/{failures,format}.dart` +
   `lib/features/notes/{domain,data,presentation}/` + `lib/routes.dart`.
2. **Peta pemindahan**:
   - `data/local/note.dart` → pecah jadi `domain/entities/note.dart` (murni) dan
     `data/models/note_model.dart` (mapping).
   - `data/repositories/note_repository.dart` → pecah jadi interface di
     `domain/repositories/` dan implementasi `NoteRepositoryImpl` di `data/repositories/`.
   - `data/sync.dart` → fungsi `syncNotes` diangkat jadi use case `SyncNotes` di domain;
     `dioProvider`/`forceOfflineProvider` tetap sebagai provider (tidak di domain).
   - provider DI pindah dari `pages/notes_page.dart` ke
     `features/notes/presentation/providers/notes_providers.dart`.
   - `main.dart` → pisahkan `HomePage` ke `pages/home_page.dart`, router ke `routes.dart`.
3. **Use case**: sarankan `GetNotes`, `AddNote`, `DeleteNote`, `SyncNotes`.
4. **DI**: wiring lewat Riverpod `Provider`, tanpa `get_it`.

## 3. Tabel usulan-vs-keputusan-final

| # | Usulan AI | Keputusan final | Alasan teknis |
|---|---|---|---|
| 1 | `lib/core/providers.dart` untuk provider lintas-fitur | **Ditolak / disesuaikan** → `lib/core` dijaga murni Dart; DI ditaruh di `features/*/presentation/providers/` | Grep verifikasi #2 memeriksa `lib/core` dan mem-flag `import 'package:flutter...'`. `flutter_riverpod` ikut ter-flag, sehingga menaruh provider di `core` membuat grep gagal. Ini sesuai prinsip "domain/core tidak tahu framework". |
| 2 | Use case per operasi CRUD (`AddNote`, `DeleteNote`, `GetNoteById`) | **Ditolak** | CRUD satu-baris = over-engineering. Hanya `GetNotes` (subjek pengujian wajib codelab) dan `SyncNotes` (punya aturan bisnis: lewati bila tidak ada dirty) yang jadi use case. Aksi lain: repository → notifier, dengan justifikasi tertulis. |
| 3 | Use case `SyncNotes` yang melakukan count + upload + mark sendiri | **Disesuaikan** | Aturan "hanya sync bila ada dirty" tetap di domain (use case); detail **upload** (delay simulasi/jaringan) tetap di `data` lewat `pushDirtyNotes()`, agar domain bebas infrastruktur. |
| 4 | Seluruh operasi memakai record `({hasil, failure})` | **Diterima** | Sukses/gagal eksplisit tanpa melempar exception ke presentation; ala `Either<Failure,T>` tanpa menambah dependency. |
| 5 | Pindah `db.dart` (opener SQLite) ke `lib/core` | **Ditolak** | `db.dart` mengimpor `sqflite`, sehingga melanggrep grep #2 untuk `lib/core`. Karena satu file DB dipakai beberapa fitur, ia tetap sebagai **infrastruktur bersama** di `lib/data/local/db.dart` (bukan domain/presentation). |
| 6 | Tambah `HomePage` sendiri di folder `features/shell` | **Disesuaikan** | Shell navigasi hanya memuat halaman fitur; ditaruh di `pages/home_page.dart` agar `routes.dart` tidak perlu mengimpor `main.dart` (menghindari import sirkular). |
| 7 | (fitur kedua) beri layer domain/data untuk `posts` | **Diterima** | `posts` punya sumber data eksternal (Dio + cache SQLite), jadi interface + impl + **satu** use case (`RefreshPosts`) memang wajar. Jumlah use case tetap dijaga minimal (hanya yang punya logika gabungan). |
| 8 | Beri layer domain/data untuk toggle `settings` | **Ditolak** | Toggle `forceOffline` hanya boolean *in-memory* tanpa sumber data eksternal → fitur dibuat **presentation-only**; entity + repository untuk sebuah boolean = over-engineering. |
| 9 | Taruh `forceOfflineProvider` di salah satu fitur | **Disesuaikan** | Dipakai dua fitur (posts & settings); bila ditaruh di salah satunya akan terjadi impor presentasi antar-fitur (dilarang codelab). Solusi: `lib/app/providers.dart`. |

## 4. Verifikasi AI (checklist codelab)

- **Interface di `domain`, implementasi di `data`?** Ya —
  `domain/repositories/note_repository.dart` (abstract) &
  `data/repositories/note_repository_impl.dart`.
- **`domain` bebas import Flutter/Dio/SQLite/Firebase?** Ya, dibuktikan dengan grep
  (lihat `after-grep.md`) — 0 hasil untuk `lib/features/*/domain` dan `lib/core`.
- **AI membuat use case untuk tiap CRUD satu-baris?** Tidak untuk keputusan final —
  hanya `GetNotes` + `SyncNotes`. Alasan di tabel di atas.
- **Entity bebas mapping?** Ya — `toMap`/`fromMap`/`toEntity` hanya ada di `NoteModel`.
- **Wiring DI terpusat di provider, widget tidak `new Repository()`?** Ya — semua lewat
  `notes_providers.dart` dan `posts_providers.dart`; grep `Repository\(` di
  presentation = 0 hasil.
- **Refactor diuji ke fitur kedua?** Ya — `posts` (domain + data + presentation +
  use case `RefreshPosts`, diuji dengan repository palsu di `test/refresh_posts_test.dart`).
- **Ada fitur yang mengimpor presentation fitur lain?** Tidak — grep 4 = 0 hasil;
  state lintas fitur (`forceOffline`) ditempatkan di `lib/app/providers.dart`.
- **Sisa utang teknis?** Tidak ada fitur legacy; `lib/data/local/` hanya
  infrastruktur SQLite bersama (bukan utang), dan `settings` presentation-only
  adalah keputusan sadar anti-over-engineering.

## 5. Biaya over-engineering vs under-engineering

- **Over-engineering** (use case per CRUD satu-baris) untuk aplikasi seukuran ini
  menambah lapisan yang isinya delegate satu baris: lebih banyak file, navigasi kode
  lebih dalam, dan onboarding lebih lambat — tanpa manfaat perilaku.
- **Under-engineering** (UI memanggil `NoteRepositoryImpl`/`sqflite` langsung) akan
  membuat pengujian mustahil tanpa database sungguhan dan membuat penggantian sumber
  data (mis. tambah backend) menyentuh widget.
- **Kapan use case benar-benar dibutuhkan**: saat operasi menggabungkan >1 repository,
  punya aturan bisnis (validasi, sorting, keputusan sync), atau perlu diuji terpisah.
  Itulah alasan `SyncNotes` dan `GetNotes` dipertahankan, sisanya tidak.

## 6. Pemberitahuan kejujuran

Saya (Big Pickle, Big Pickle) menulis usulan dan mengimplementasikannya. Keputusan
final diambil setelah menilai trade-off, dan beberapa bagian **sengaja saya tolak**
di atas agar tidak menghasilkan over-engineering.
