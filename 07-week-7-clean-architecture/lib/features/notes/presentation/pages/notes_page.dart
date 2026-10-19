import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/note.dart';
import '../providers/notes_providers.dart';
import '../widgets/note_tile.dart';

/// Halaman daftar catatan. Bersih dari SQL, Dio, JSON, formatting tanggal
/// mentah, dan instansiasi repository — semua lewat provider.
class NotesPage extends ConsumerWidget {
  const NotesPage({super.key});

  Future<void> _addNote(BuildContext context, WidgetRef ref) async {
    final title = await showDialog<String>(
      context: context,
      builder: (context) => const _AddNoteDialog(),
    );
    if (title == null || title.trim().isEmpty) return;

    // CRUD satu-baris: cukup repository → notifier (tanpa use case), sesuai
    // keputusan "use case minimal" yang didokumentasikan di docs/.
    final result = await ref
        .read(noteRepositoryProvider)
        .addNote(title: title.trim());
    ref.invalidate(notesProvider);
    ref.invalidate(dirtyNotesCountProvider);
    if (result.failure != null && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(result.failure!.message)));
    }
  }

  Future<void> _sync(BuildContext context, WidgetRef ref) async {
    final result = await ref.read(syncNotesProvider).call();
    ref.invalidate(notesProvider);
    ref.invalidate(dirtyNotesCountProvider);
    if (!context.mounted) return;
    final message = result.failure != null
        ? result.failure!.message
        : result.synced == 0
        ? 'Tidak ada catatan dirty.'
        : '${result.synced} catatan berhasil disinkronkan.';
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _deleteNote(
    BuildContext context,
    WidgetRef ref,
    Note note,
  ) async {
    if (note.id == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus catatan?'),
        content: Text('Catatan "${note.title}" akan dihapus dari perangkat.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final result = await ref
        .read(noteRepositoryProvider)
        .deleteNote(note.id!);
    ref.invalidate(notesProvider);
    ref.invalidate(dirtyNotesCountProvider);
    if (result.failure != null && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(result.failure!.message)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notes = ref.watch(notesProvider);
    final dirtyCount = ref.watch(dirtyNotesCountProvider).value ?? 0;
    return Scaffold(
      body: notes.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) =>
            Center(child: Text('Gagal membaca catatan: $error')),
        data: (items) => items.isEmpty
            ? const Center(child: Text('Belum ada catatan.'))
            : ListView.builder(
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final note = items[index];
                  return NoteTile(
                    note: note,
                    onDelete: () => _deleteNote(context, ref, note),
                  );
                },
              ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addNote(context, ref),
        tooltip: 'Tambah catatan',
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(12),
        child: Badge(
          isLabelVisible: dirtyCount > 0,
          label: Text('$dirtyCount'),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => _sync(context, ref),
              icon: const Icon(Icons.sync),
              label: const Text('Sinkronkan catatan'),
            ),
          ),
        ),
      ),
    );
  }
}

/// Dialog tambah catatan sebagai StatefulWidget agar `TextEditingController`
/// dibuang setelah animasi keluar selesai (menghindari "used after disposed").
class _AddNoteDialog extends StatefulWidget {
  const _AddNoteDialog();

  @override
  State<_AddNoteDialog> createState() => _AddNoteDialogState();
}

class _AddNoteDialogState extends State<_AddNoteDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Tambah catatan'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        decoration: const InputDecoration(labelText: 'Judul'),
        onSubmitted: (value) => Navigator.pop(context, value),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _controller.text),
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}
