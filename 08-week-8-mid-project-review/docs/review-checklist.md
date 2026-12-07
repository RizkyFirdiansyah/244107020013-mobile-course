# Review Checklist — Praktik 1: Commit Quality Audit

## Tabel reformat commit lama ke konvensi

Contoh 3 commit dari riwayat Week 5–7 yang di-reformat ke `tipe(scope): deskripsi singkat`:

| Commit lama | Hash | Tujuan perubahan | Commit baru (Konvensi) | Alasan |
|---|---|---|---|---|
| `update: File readme root` | cd96103 | Menambah entry Week 8 ke README root | `docs(root): add Week 8 entry and navigation link` | Jelas tujuan (docs update), scope (root README), dan perubahan (tambah entry Week 8) |
| `update: File readme Week 6` | a6a0b67 | Memperbarui dokumentasi hasil praktikum Week 6 | `docs(week-6): update README with results and screenshots` | Spesifik bahwa ini docs update untuk Week 6, menjelaskan apa yang diupdate (results & screenshots) |
| `chore: lepas dependency shared_preferences yang tak lagi dipakai` | 84bf3e1 | Menghapus dependency yang sudah tidak digunakan setelah refactor | `chore(pubspec): remove unused shared_preferences dependency` | Sudah konvensional, tapi lebih spesifik scope (pubspec.yaml yang berubah) |

---

## Prinsip konvensi yang diterapkan

1. **Format**: `tipe(scope): deskripsi singkat`
   - `tipe`: `feat`, `fix`, `refactor`, `test`, `docs`, `chore`
   - `scope`: area yang terpengaruh (notes, posts, root, pubspec, dll)
   - `deskripsi`: present tense, imperative mood ("add", bukan "added")

2. **Satu commit = satu perubahan logis** yang bisa di-revert tanpa efek samping

3. **Deskripsi konkret**: jelaskan *apa* dan *mengapa*, bukan *berapa banyak* atau *final fix*

---

## Checklist PR sebelum minta review

- [ ] Branch dari `develop`, nama `feature/*` atau `fix/*`
- [ ] Ukuran PR \< 300 baris perubahan
- [ ] Commit message konvensional, bisa di-revert satu persatu
- [ ] `flutter analyze` bersih (0 issues)
- [ ] `dart format .` rapi (tidak ada perubahan)
- [ ] `flutter test` hijau (semua lulus)
- [ ] PR title satu fitur, deskripsi lengkap (masalah → solusi → cara uji)
- [ ] Screenshot langkah manual tercantum

---

## Referensi

- [Conventional Commits](https://www.conventionalcommits.org/en/v1.0.0/)
- [How to Write Better Commit Messages](https://www.freecodecamp.org/news/how-to-write-better-git-commit-messages/)
