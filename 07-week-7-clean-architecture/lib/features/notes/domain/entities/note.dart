/// Entity bisnis murni untuk sebuah catatan.
///
/// Hidup di layer `domain`: tidak ada import Flutter/Dio/SQLite dan **tidak ada**
/// mapping (`toMap`/`fromMap`/`toJson`). Mapping adalah tanggung jawab model di
/// layer `data`.
class Note {
  const Note({
    this.id,
    required this.title,
    this.body = '',
    required this.updatedAt,
    this.dirty = false,
  });

  final int? id;
  final String title;
  final String body;
  final DateTime updatedAt;
  final bool dirty;
}
