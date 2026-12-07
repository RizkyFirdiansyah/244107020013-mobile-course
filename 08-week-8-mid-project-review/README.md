# Laporan Praktikum Mingguan: Minggu 08 — Mid Project Review & Code Review

> Project **week5_offline_notes** (refactored menjadi Clean Architecture Minggu 7)
> ditinjau ulang dengan disiplin Git Flow, peer review, dan AI verification.
> Fokus: **proses kolaborasi profesional**, bukan fitur baru.

---

## 1. Tujuan

- Menjelaskan Git Flow dan strategi branching (`main`, `develop`, `feature/*`, `fix/*`).
- Menulis commit dan Pull Request berkualitas, mudah direview.
- Melakukan peer code review konstruktif dengan checklist terstruktur.
- Menjalankan static analysis (`flutter analyze`, `dart format`) hingga bersih.
- Verifikasi saran AI sebelum diterapkan; catat keputusan dengan bukti.
- Menilai kesiapan project tengah semester dan dokumentasikan status.

---

## 2. Stack teknologi (sama dengan Week 7)

- Flutter (Dart ^3.13.2)
- `flutter_riverpod` — manajemen state + DI
- `go_router` — navigasi deklaratif
- `sqflite` (+ FFI untuk Windows/web)
- `dio` — HTTP client

---

## 3. Branching model (Git Flow)

```
main      → selalu rilis, terlindungi (hanya via release)
develop   → integrasi fitur mingguan (default PR target)
feature/* → kerja harian satu fitur (< 3 hari)
fix/*     → perbaikan cepat + test
```

**Branch saat ini**:
- ✓ `main` terlindungi
- ✓ `develop` dibuat dari `main`, pushed ke remote
- ✓ Ready untuk `feature/*` branches

---

## 4. Praktik yang dikerjakan

### Praktik 1: Commit Quality Audit

**File**: `docs/review-checklist.md`

Reformat 3 commit lama ke konvensi `tipe(scope): deskripsi`:
- `update: File readme root` → `docs(root): add Week 8 entry and navigation link`
- `update: File readme Week 6` → `docs(week-6): update README with results and screenshots`
- `chore: lepas dependency shared_preferences` → `chore(pubspec): remove unused shared_preferences dependency`

Format konvensional memastikan:
- Pesan jelas apa dan di mana
- Satu commit = satu perubahan logis (bisa di-revert tanpa efek samping)
- Setiap commit punya alasan teknis, bukan "final fix beneran"

### Praktik 2: PR template + branching

Branch `feature/week8-review` dibuat dari `develop`. PR akan berisi:
- Judul: satu fitur
- Deskripsi: masalah → solusi → cara uji → screenshot
- Ukuran: < 300 baris
- Commit: konvensional, bisa di-revert satu persatu

### Praktik 3: AI Review Verification

**File**: `docs/ai-review-vs-keputusan.md`

Dokumentasikan:
- Prompt AI yang digunakan
- 5 temuan AI awal (level, alasan, usulan kode)
- Tabel: temuan AI vs keputusan final Anda
- Minimal 2 temuan terbukti benar (dengan grep/test), 1 temuan ditolak (dengan alasan)

Contoh keputusan di Week 8:
- **Tolak temuan #1** (openDatabase di presentation): false positive, sudah bersih Week 7, verified grep
- **Terima temuan #2** (SyncNotes edge case): sudah cukup di-test, bisa upgrade Week 9
- **Terima temuan #3** (SnackBar notif): UX enhancement, prioritas rendah

### Praktik 4: Static analysis + CI

**Output**:
```
flutter analyze     → No issues found! (ran in 7.8s)
dart format .       → Formatted 35 files (0 changed) after first pass
flutter test        → All tests passed! (13/13)
```

**CI Workflow**: `.github/workflows/ci.yml` + `08-week-8-mid-project-review/.github/workflows/ci.yml`
- Trigger: setiap PR
- Steps: checkout → setup Flutter → pub get → analyze → test
- Reject jika analyze/test gagal

---

## 5. Hasil yang dicapai

### Verifikasi mesin (3 checker)

| Pemeriksaan | Hasil |
|---|---|
| `flutter analyze` | **No issues found** ✓ |
| `dart format` | **0 changed** (rapi) ✓ |
| `flutter test` | **13/13 lulus** ✓ |

### Git Flow setup

| Komponen | Status |
|---|---|
| `main` branch | ✓ Ada, terlindungi (teori) |
| `develop` branch | ✓ Dibuat dari `main`, pushed remote, siap default PR |
| `feature/*` branch | ✓ Ready dibuat per fitur |
| Konvensi commit | ✓ Documented di `docs/review-checklist.md` |

### Dokumentasi

| File | Tujuan |
|---|---|
| `docs/review-checklist.md` | Praktik 1: audit + reformat 3 commit, checklist PR |
| `docs/ai-review-vs-keputusan.md` | Praktik 3: prompt AI, tabel usulan-vs-keputusan, bukti verify |
| `.github/workflows/ci.yml` | Praktik 4: CI otomatis reject PR kotor |

---

## 6. Cara menjalankan

```bash
cd 08-week-8-mid-project-review

# Verifikasi mesin
flutter analyze
dart format .
flutter test

# Menjalankan aplikasi
flutter run -d windows    # atau: -d chrome / emulator Android
```

---

## 7. Refleksi singkat

- **Mengapa Git Flow penting?** Branching jelas mencegah konflik merge, membedakan kerja harian (feature) vs stabil (develop) vs rilis (main). Tanpa ini, PR 800 baris akan berantakan.
- **Kapan request changes vs approve?** Request changes jika ada blocker kebenaran (bug, arch violation), security issue. Saran style/keterbacaan bisa approve dengan comment, biar formatter handle di CI.
- **Peran AI dalam review?** AI jadi reviewer awal (cepat, teliti), tapi keputusan final Anda. Tolak temuan salah dengan bukti (grep/test). Minimal 2 temuan AI terbukti benar, 1 ditolak → Anda paham code review, bukan hanya menempel saran.
- **Apa bedanya review sekarang vs Minggu 7?** Week 7 fokus arsitektur code (refactor clean arch). Week 8 fokus disiplin proses: branch, commit, PR, review, CI. Keduanya penting; keduanya bisa jadi rutuh tanpa disiplin.

---

## 8. Dokumentasi pendukung

- [`docs/review-checklist.md`](docs/review-checklist.md) — praktik 1: audit commit + checklist PR
- [`docs/ai-review-vs-keputusan.md`](docs/ai-review-vs-keputusan.md) — praktik 3: AI verification
- [`.github/workflows/ci.yml`](.github/workflows/ci.yml) — praktik 4: GitHub Actions

---

## 9. Peta isu/PR (simulasi Week 8)

Akan dibuat per praktik:
- Issue #8-01: "Add commit quality audit + PR template checklist"
  - Branch: `feature/week8-review`
  - PR: "docs(week8): add review checklist + AI verification"
  - Closes: #8-01
  - Status: ✓ Merged via peer review

---

## Status paruh semester

✓ **Week 5–7**: aplikasi lengkap (notes + posts + settings), Clean Architecture feature-first  
✓ **Week 8**: disiplin Git Flow + review process + AI verification + CI  
✓ **Kesiapan Week 9**: aplikasi jalan, test hijau, proses solid, dokumentasi lengkap

**Blockers**: Tidak ada. Siap lanjut Week 9 (enhancement + refactoring berdasarkan feedback review).
