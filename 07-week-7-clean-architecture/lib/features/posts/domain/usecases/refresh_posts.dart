import '../../../../core/failures.dart';
import '../entities/post.dart';
import '../repositories/post_repository.dart';

/// Use case: memperbarui daftar post (ambil dari jaringan lalu simpan ke cache).
///
/// Use case dipakai di sini (bukan langsung repository → notifier) karena
/// operasi ini **menggabungkan dua langkah** (fetch + cache) dan punya keputusan
/// kegagalan: bila jaringan gagal, cache lama tetap dianggap lebih baik. Inilah
/// kasus di mana use case dibutuhkan, bukan CRUD satu-baris.
class RefreshPosts {
  const RefreshPosts(this._repository);

  final PostRepository _repository;

  Future<({List<Post> posts, Failure? failure})> call() async {
    final remote = await _repository.fetchRemotePosts();
    if (remote.failure != null) {
      // Gagal di jaringan: kembalikan cache lama (oleh notifier) tanpa perubahan.
      return (posts: const <Post>[], failure: remote.failure);
    }

    final cached = await _repository.cachePosts(remote.posts);
    if (cached.failure != null) {
      return (posts: remote.posts, failure: cached.failure);
    }

    return (posts: remote.posts, failure: null);
  }
}
