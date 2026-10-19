import '../../../../core/failures.dart';
import '../entities/post.dart';

/// Kontrak yang dibutuhkan layer `domain` untuk mengelola data post.
///
/// Operasi disusun dari sudut pandang domain, bukan sudut pandang teknis:
/// membaca cache, mengambil dari sumber jauh, dan menulis cache.
abstract class PostRepository {
  /// Membaca post dari cache lokal.
  Future<({List<Post> posts, Failure? failure})> getCachedPosts();

  /// Mengambil post dari sumber jaringan.
  Future<({List<Post> posts, Failure? failure})> fetchRemotePosts();

  /// Menyimpan post ke cache lokal agar bisa dibaca offline.
  Future<({Failure? failure})> cachePosts(List<Post> posts);
}
