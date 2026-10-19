import '../../../../core/failures.dart';
import '../entities/note.dart';
import '../repositories/note_repository.dart';

/// Use case: mengambil seluruh catatan.
///
/// Dipertahankan sebagai use case (bukan langsung repository → notifier) karena
/// menjadi subjek pengujian wajib codelab: `GetNotes` dapat diuji dengan
/// repository palsu tanpa menyentuh SQLite.
class GetNotes {
  const GetNotes(this._repository);

  final NoteRepository _repository;

  Future<({List<Note> notes, Failure? failure})> call() {
    return _repository.fetchNotes();
  }
}
