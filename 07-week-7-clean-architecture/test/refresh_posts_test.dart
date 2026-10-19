import 'package:flutter_test/flutter_test.dart';
import 'package:week5_offline_notes/core/failures.dart';
import 'package:week5_offline_notes/features/posts/domain/entities/post.dart';
import 'package:week5_offline_notes/features/posts/domain/repositories/post_repository.dart';
import 'package:week5_offline_notes/features/posts/domain/usecases/refresh_posts.dart';

/// Repository palsu untuk menguji use case `RefreshPosts` secara murni:
/// tanpa Dio, tanpa SQLite.
class FakePostRepository implements PostRepository {
  FakePostRepository({this.remote = const [], this.remoteFailure});

  final List<Post> remote;
  final Failure? remoteFailure;

  /// Menirukan isi cache lokal.
  final List<Post> cached = [];

  int cacheWriteCount = 0;

  @override
  Future<({List<Post> posts, Failure? failure})> getCachedPosts() async =>
      (posts: List<Post>.unmodifiable(cached), failure: null);

  @override
  Future<({List<Post> posts, Failure? failure})> fetchRemotePosts() async => (
    posts: remote,
    failure: remoteFailure,
  );

  @override
  Future<({Failure? failure})> cachePosts(List<Post> posts) async {
    cacheWriteCount++;
    cached
      ..clear()
      ..addAll(posts);
    return (failure: null);
  }
}

Post _post(int id) =>
    Post(userId: 1, id: id, title: 'Post $id', body: 'isi $id');

void main() {
  test('RefreshPosts mengambil dari jaringan lalu menyimpan ke cache', () async {
    final repo = FakePostRepository(remote: [_post(1), _post(2)]);

    final result = await RefreshPosts(repo).call();

    expect(result.failure, isNull);
    expect(result.posts.length, 2);
    expect(repo.cacheWriteCount, 1);
    expect(repo.cached.length, 2);
  });

  test('RefreshPosts meneruskan failure jaringan tanpa menulis cache', () async {
    final repo = FakePostRepository(
      remoteFailure: const NetworkFailure('offline (simulasi)'),
    );

    final result = await RefreshPosts(repo).call();

    expect(result.failure, isA<NetworkFailure>());
    expect(result.posts, isEmpty);
    expect(repo.cacheWriteCount, 0);
    expect(repo.cached, isEmpty);
  });
}
