import '../../../../core/failures.dart';
import '../repositories/note_repository.dart';

/// Use case: menyinkronkan catatan yang belum tersinkronisasi.
///
/// Aturan bisnis di sini: sinkronisasi **hanya** dijalankan bila memang ada
/// catatan `dirty`. Detail "upload" (delay simulasi/jaringan) adalah tanggung
/// jawab layer `data` melalui `pushDirtyNotes()`, sehingga domain tetap bebas
/// dari detail infrastruktur.
class SyncNotes {
  const SyncNotes(this._repository);

  final NoteRepository _repository;

  Future<({int synced, Failure? failure})> call() async {
    final check = await _repository.countDirty();
    if (check.failure != null) {
      return (synced: 0, failure: check.failure);
    }
    if (check.count == 0) {
      return (synced: 0, failure: null);
    }
    return _repository.pushDirtyNotes();
  }
}
