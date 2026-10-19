import 'package:sqflite/sqflite.dart';

import '../../../../core/failures.dart';
import '../../domain/entities/note.dart';
import '../../domain/repositories/note_repository.dart';
import '../models/note_model.dart';

/// Implementasi kontrak [NoteRepository] memakai SQLite (`sqflite`).
///
/// Opener database disuntikkan lewat constructor agar mudah diganti database
/// in-memory/fake saat pengujian. Semua exception mentah ditangkap dan diubah
/// menjadi [Failure] yang ramah pengguna sebelum keluar dari layer ini.
class NoteRepositoryImpl implements NoteRepository {
  // Parameter bernama `openDb` dipertahankan agar jelas di titik DI. Lint
  // `prefer_initializing_formals` tidak bisa diterapkan karena parameter
  // bernama tidak boleh diawali underscore.
  NoteRepositoryImpl({required Future<Database> Function() openDb})
    // ignore: prefer_initializing_formals
    : _openDb = openDb;

  final Future<Database> Function() _openDb;

  @override
  Future<({List<Note> notes, Failure? failure})> fetchNotes() async {
    try {
      final db = await _openDb();
      final rows = await db.query('notes', orderBy: 'updated_at DESC');
      final notes = rows.map((row) => NoteModel.fromMap(row).toEntity()).toList();
      return (notes: notes, failure: null);
    } catch (e) {
      return (
        notes: const <Note>[],
        failure: LocalFailure('Gagal membaca catatan: $e'),
      );
    }
  }

  @override
  Future<({Note? note, Failure? failure})> fetchNoteById(int id) async {
    try {
      final db = await _openDb();
      final rows = await db.query('notes', where: 'id = ?', whereArgs: [id]);
      if (rows.isEmpty) {
        return (note: null, failure: null);
      }
      return (note: NoteModel.fromMap(rows.first).toEntity(), failure: null);
    } catch (e) {
      return (note: null, failure: LocalFailure('Gagal membaca catatan: $e'));
    }
  }

  @override
  Future<({Note? note, Failure? failure})> addNote({
    required String title,
    String body = '',
  }) async {
    try {
      final db = await _openDb();
      final now = DateTime.now();
      final id = await db.insert(
        'notes',
        NoteModel(
          title: title,
          body: body,
          updatedAt: now,
          dirty: true,
        ).toMap(),
      );
      return (
        note: Note(
          id: id,
          title: title,
          body: body,
          updatedAt: now,
          dirty: true,
        ),
        failure: null,
      );
    } catch (e) {
      return (note: null, failure: LocalFailure('Gagal menyimpan catatan: $e'));
    }
  }

  @override
  Future<({Failure? failure})> deleteNote(int id) async {
    try {
      final db = await _openDb();
      await db.delete('notes', where: 'id = ?', whereArgs: [id]);
      return (failure: null);
    } catch (e) {
      return (failure: LocalFailure('Gagal menghapus catatan: $e'));
    }
  }

  @override
  Future<({int count, Failure? failure})> countDirty() async {
    try {
      final db = await _openDb();
      final rows = await db.rawQuery(
        'SELECT COUNT(*) AS c FROM notes WHERE dirty = 1',
      );
      return (
        count: (rows.first['c'] as num?)?.toInt() ?? 0,
        failure: null,
      );
    } catch (e) {
      return (count: 0, failure: LocalFailure('Gagal menghitung antrean: $e'));
    }
  }

  @override
  Future<({int synced, Failure? failure})> pushDirtyNotes() async {
    try {
      final db = await _openDb();
      final rows = await db.rawQuery(
        'SELECT COUNT(*) AS c FROM notes WHERE dirty = 1',
      );
      final dirty = (rows.first['c'] as num?)?.toInt() ?? 0;
      if (dirty == 0) {
        return (synced: 0, failure: null);
      }
      // Simulasi upload: pada backend nyata, kirim tiap catatan dirty ke REST
      // API di sini dan tandai bersih hanya setelah respons HTTP 2xx.
      await Future<void>.delayed(const Duration(seconds: 1));
      await db.update('notes', {'dirty': 0}, where: 'dirty = 1');
      return (synced: dirty, failure: null);
    } catch (e) {
      return (synced: 0, failure: LocalFailure('Gagal menyinkronkan: $e'));
    }
  }
}
