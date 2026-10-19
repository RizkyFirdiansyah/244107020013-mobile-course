/// Entity bisnis murni untuk sebuah post.
///
/// Hidup di layer `domain`: tanpa import Flutter/Dio/SQLite dan **tanpa**
/// mapping JSON (`fromJson`/`toJson`). Parsing JSON adalah tanggung jawab
/// model di layer `data`.
class Post {
  const Post({
    required this.userId,
    required this.id,
    required this.title,
    required this.body,
  });

  final int userId;
  final int id;
  final String title;
  final String body;
}
