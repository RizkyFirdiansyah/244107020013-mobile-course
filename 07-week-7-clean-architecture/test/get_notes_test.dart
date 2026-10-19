import 'package:flutter_test/flutter_test.dart';
import 'package:week5_offline_notes/core/failures.dart';
import 'package:week5_offline_notes/features/notes/domain/entities/note.dart';
import 'package:week5_offline_notes/features/notes/domain/repositories/note_repository.dart';
import 'package:week5_offline_notes/features/notes/domain/usecases/get_notes.dart';
import 'package:week5_offline_notes/features/notes/domain/usecases/sync_notes.dart';

/// Repository palsu untuk menguji use case domain secara murni: tanpa SQLite,
/// tanpa Dio, tanpa Firebase.
class FakeNoteRepository implements NoteRepository {
  FakeNoteRepository({this.items = const [], this.fail = false});

  final List<Note> items;
  final bool fail;
  int pushCount = 0;

  @override
  Future<({List<Note> notes, Failure? failure})> fetchNotes() async {
    if (fail) {
      return (
        notes: const <Note>[],
        failure: const LocalFailure('db locked (simulasi)'),
      );
    }
    return (notes: items, failure: null);
  }

  @override
  Future<({Note? note, Failure? failure})> fetchNoteById(int id) async {
    for (final note in items) {
      if (note.id == id) return (note: note, failure: null);
    }
    return (note: null, failure: null);
  }

  @override
  Future<({Note? note, Failure? failure})> addNote({
    required String title,
    String body = '',
  }) async => throw UnimplementedError();

  @override
  Future<({Failure? failure})> deleteNote(int id) async =>
      throw UnimplementedError();

  @override
  Future<({int count, Failure? failure})> countDirty() async => (
    count: items.where((note) => note.dirty).length,
    failure: fail ? const LocalFailure('db locked (simulasi)') : null,
  );

  @override
  Future<({int synced, Failure? failure})> pushDirtyNotes() async {
    pushCount++;
    return (synced: items.where((note) => note.dirty).length, failure: null);
  }
}

void main() {
  group('GetNotes', () {
    test('meneruskan daftar dari repository', () async {
      final repo = FakeNoteRepository(
        items: [Note(title: 'A', updatedAt: DateTime(2026, 9, 27))],
      );
      final result = await GetNotes(repo).call();
      expect(result.failure, isNull);
      expect(result.notes.length, 1);
      expect(result.notes.first.title, 'A');
    });

    test('meneruskan failure tanpa melempar', () async {
      final repo = FakeNoteRepository(fail: true);
      final result = await GetNotes(repo).call();
      expect(result.failure, isA<LocalFailure>());
      expect(result.notes, isEmpty);
    });
  });

  group('SyncNotes', () {
    test('melewati upload bila tidak ada catatan dirty', () async {
      final repo = FakeNoteRepository(
        items: [Note(title: 'A', updatedAt: DateTime(2026, 9, 27))],
      );
      final result = await SyncNotes(repo).call();
      expect(result.synced, 0);
      expect(repo.pushCount, 0); // aturan bisnis: tidak memanggil push
    });

    test('mengirim catatan dirty dan melaporkan jumlahnya', () async {
      final repo = FakeNoteRepository(
        items: [
          Note(title: 'A', updatedAt: DateTime(2026, 9, 27), dirty: true),
          Note(title: 'B', updatedAt: DateTime(2026, 9, 27), dirty: true),
        ],
      );
      final result = await SyncNotes(repo).call();
      expect(result.synced, 2);
      expect(repo.pushCount, 1);
    });
  });
}
