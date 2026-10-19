import '../../domain/entities/post.dart';

/// Model: representasi data luar (JSON API & baris SQLite `cached_posts`)
/// + mapping ke entity.
///
/// `fromJson`/`toJson` hanya hidup di sini, bukan di entity.
class PostModel extends Post {
  const PostModel({
    required super.userId,
    required super.id,
    required super.title,
    required super.body,
  });

  factory PostModel.fromJson(Map<String, dynamic> json) {
    return PostModel(
      userId: (json['userId'] as num?)?.toInt() ?? 0,
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: json['title'] as String? ?? '',
      body: json['body'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'userId': userId,
    'id': id,
    'title': title,
    'body': body,
  };

  /// Konversi eksplisit model → entity di batas data → domain.
  Post toEntity() =>
      Post(userId: userId, id: id, title: title, body: body);
}
