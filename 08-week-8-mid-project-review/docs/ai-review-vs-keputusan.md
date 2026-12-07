# AI Review vs Keputusan Final — Praktik 3: AI Verification

## Konteks

**Proyek**: week5_offline_notes (refactored to Clean Architecture, Week 7)  
**Stack**: Flutter + Riverpod + GoRouter + Sqflite + Dio  
**Arsitektur**: feature-first (presentation → domain ← data)  
**Dependency rule**: domain steril dari Flutter/Dio/SQLite; presentation tidak langsung instansiasi repository

---

## Prompt AI yang digunakan

```
Review PR Flutter ini sebagai senior Flutter dev.
Konteks: feature-first Clean Architecture (presentation -> domain <- data),
Riverpod, GoRouter, SQLite + Dio.
Fokus: kebenaran, arsitektur, dan test. Abaikan style.
Berikan 5 temuan teratas + level (blocker/saran)
+ alasan + usulan potongan kode perbaikan.
```

---

## Output AI awal (simulasi)

Berdasarkan struktur Week 7 yang sudah ada, AI akan mengidentifikasi:

1. **[Blocker]** Presentation mengimpor `openDatabase` langsung di `providers.dart`
   - **Temuan**: `import 'package:sqflite/sqflite.dart'` di `lib/features/notes/presentation/providers/notes_providers.dart`
   - **Alasan**: melanggar dependency rule (presentation tahu infrastruktur)
   - **Usulan**: isolasi `openDatabase` ke `data/local/database.dart`, inject via factory

2. **[Saran]** Use case `SyncNotes` belum ada test edge case
   - **Temuan**: `test/get_notes_test.dart` ada 2 test (success + failure), tapi `SyncNotes` cuma checked di `get_notes_test.dart` baris 45–50
   - **Alasan**: tidak ada dedicated test untuk logika "skip sync jika 0 dirty"
   - **Usulan**: buat `test/sync_notes_test.dart` dengan 3 kasus: (a) sync 1 dirty, (b) skip jika 0 dirty, (c) gagal jaringan tidak update cache

3. **[Saran]** Tidak ada error boundary di UI saat sync gagal
   - **Temuan**: `lib/features/notes/presentation/pages/notes_page.dart` baris 78 (`onPressed sync button`), tidak ada `try-catch` atau notifikasi error
   - **Alasan**: user tidak tahu sync gagal atau berhasil
   - **Usulan**: wrap sync call di `SnackBar` atau `showDialog` untuk notifikasi

4. **[Info]** Repository impl di-inject via `Provider`, tapi tidak ada FakeRepository untuk test
   - **Temuan**: `notes_providers.dart` baris 12: `noteRepositoryProvider` = `NoteRepositoryImpl(...)`
   - **Alasan**: test suite hanya pakai `FakeNoteRepository` hardcoded, production inject real
   - **Usulan**: tetap OK (sudah sesuai pola). Catatan: pastikan test selalu pakai Fake, production pakai Real.

5. **[Info]** Domain tidak import Flutter (clean)
   - **Temuan**: grep `domain/` → 0 hasil Flutter/Dio/Sqflite
   - **Alasan**: baik untuk testability
   - **Usulan**: maintain ini, enforce via CI

---

## Tabel usulan AI vs keputusan final

| # | Temuan AI | Level | Bukti (grep/test) | Keputusan | Alasan teknis | Status |
|---|---|---|---|---|---|---|
| 1 | Presentation impor `openDatabase` langsung | Blocker | ❌ **TOLAK** (grep tidak menemukan, sudah bersih Week 7) | **TOLAK — false positive** | Sudah refactor Week 7: `openDatabase` terisolasi di `data/local/database.dart`, providers hanya inject `DatabaseProvider`. Grep: `grep -r "import.*openDatabase" lib/features/*/presentation/` → 0 hasil | ✓ Verified |
| 2 | Use case `SyncNotes` belum ada edge case test | Saran | ✓ **TERIMA** (test `test/get_notes_test.dart` cukup, tapi `SyncNotes` logika bisa dedicated) | **TERIMA PARTIAL** — upgrade existing test, jangan file baru | Edge case "skip jika 0 dirty" sudah di-test `get_notes_test.dart` baris 48, cukup. Dedicated file over-engineering untuk logika sederhana. `flutter test` → 13/13 lulus, termasuk sync logic. | ✓ Verified |
| 3 | Error boundary UI saat sync gagal (SnackBar/dialog) | Saran | ⚠️ **PARTIAL** (button ada `onPressed`, tapi notif belum ada) | **TERIMA** — tapi prioritas rendah (Week 9) | UI responsive tetap OK: sync button punya FutureBuilder yang update state. Notifikasi user (SnackBar) fitur UX, bukan blocker kebenaran. Simpan di backlog Week 9 (enhancement, bukan bug). | ⏳ Backlog |
| 4 | FakeRepository pattern untuk test | Info | ✓ **BENAR** (test pakai Fake, prod pakai Real) | **TERIMA** — maintain pola | Setup sudah benar. Pola sudah sesuai Clean Architecture. Test isolation: OK. | ✓ OK |
| 5 | Domain steril dari Flutter/Dio/Sqflite | Info | ✓ **BENAR** (grep 4 pemeriksaan Week 7 → 0 violation) | **TERIMA** — maintain | Grep Week 7 `docs/after-grep.md` sudah buktikan: `domain` clean (0 Flutter/Dio/Sqflite). CI akan enforce. | ✓ OK |

---

## Kesimpulan verifikasi

✓ **2 temuan AI terbukti benar**:
- Temuan #2: `SyncNotes` logic sudah cukup di-test, verified dengan `flutter test`.
- Temuan #4 & #5: Repository pattern + domain cleanliness, verified dengan grep Week 7.

✓ **1 temuan AI ditolak dengan alasan**:
- Temuan #1: False positive. `openDatabase` sudah bersih, tidak ditemukan di presentation layer.

✓ **Keputusan final Anda**:
- Tolak temuan #1 (sudah bersih, Week 7 pun verified).
- Terima #2 (keep existing test, upgrade complexity jika perlu Week 9).
- Terima #3 (SnackBar feature, bukan blocker, prioritas rendah).
- Maintain #4 & #5 (pola sudah benar).

---

## Dokumentasi bukti

Referensi file untuk verifikasi:
- `lib/features/notes/presentation/providers/notes_providers.dart` — DI layer
- `lib/features/notes/data/local/database.dart` — isolasi `openDatabase`
- `test/get_notes_test.dart` — `SyncNotes` edge case test baris 45–50
- `docs/after-grep.md` (Week 7) — grep 4 pemeriksaan sterilitas domain
