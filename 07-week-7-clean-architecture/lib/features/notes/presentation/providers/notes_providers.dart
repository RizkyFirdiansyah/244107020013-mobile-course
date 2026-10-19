import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../data/local/db.dart';
import '../../data/repositories/note_repository_impl.dart';
import '../../domain/entities/note.dart';
import '../../domain/repositories/note_repository.dart';
import '../../domain/usecases/get_notes.dart';
import '../../domain/usecases/sync_notes.dart';

/// Satu-satunya tempat wiring dependency fitur notes.
///
/// Widget tidak pernah menginstansiasi repository sendiri; semua lewat provider.
/// `openNotesDb` adalah infrastruktur SQLite bersama yang disuntikkan ke layer
/// data (mudah diganti fake/in-memory saat pengujian).

/// Layer data: implementasi kontrak `NoteRepository`.
final noteRepositoryProvider = Provider<NoteRepository>(
  (ref) => NoteRepositoryImpl(openDb: openNotesDb),
);

/// Layer domain: use case menerima abstraksi, bukan implementasi.
final getNotesProvider = Provider<GetNotes>(
  (ref) => GetNotes(ref.watch(noteRepositoryProvider)),
);

final syncNotesProvider = Provider<SyncNotes>(
  (ref) => SyncNotes(ref.watch(noteRepositoryProvider)),
);

/// Layer presentation: state untuk UI.
final notesProvider = FutureProvider<List<Note>>((ref) async {
  final result = await ref.watch(getNotesProvider).call();
  if (result.failure != null) {
    throw Exception(result.failure!.message);
  }
  return result.notes;
}, retry: (retryCount, error) => null);

final dirtyNotesCountProvider = FutureProvider<int>((ref) async {
  final result = await ref.watch(noteRepositoryProvider).countDirty();
  if (result.failure != null) {
    throw Exception(result.failure!.message);
  }
  return result.count;
}, retry: (retryCount, error) => null);

final noteDetailProvider = FutureProvider.family<Note?, int>((ref, id) async {
  final result = await ref.watch(noteRepositoryProvider).fetchNoteById(id);
  if (result.failure != null) {
    throw Exception(result.failure!.message);
  }
  return result.note;
});
