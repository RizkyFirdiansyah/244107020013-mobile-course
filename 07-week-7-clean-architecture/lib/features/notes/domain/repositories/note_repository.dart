import '../../../../core/failures.dart';
import '../entities/note.dart';

/// Kontrak yang dibutuhkan layer `domain` untuk mengelola catatan.
///
/// Interface tinggal di `domain`, implementasinya di `data`. Tiap operasi
/// mengembalikan *record* `({hasil, failure})` agar sukses/gagal eksplisit dan
/// exception mentah tidak bocor ke presentation.
abstract class NoteRepository {
  Future<({List<Note> notes, Failure? failure})> fetchNotes();

  Future<({Note? note, Failure? failure})> fetchNoteById(int id);

  Future<({Note? note, Failure? failure})> addNote({
    required String title,
    String body = '',
  });

  Future<({Failure? failure})> deleteNote(int id);

  /// Menghitung catatan yang belum tersinkronisasi (`dirty = 1`).
  Future<({int count, Failure? failure})> countDirty();

  /// Mengirim semua catatan `dirty` ke tujuan sinkronisasi dan menandainya
  /// bersih. Detail transport (jaringan/delay simulasi) berada di layer `data`.
  Future<({int synced, Failure? failure})> pushDirtyNotes();
}
