import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../data/local/db.dart';
import '../../data/api_client.dart';
import '../../data/repositories/post_repository_impl.dart';
import '../../domain/entities/post.dart';
import '../../domain/repositories/post_repository.dart';
import '../../domain/usecases/refresh_posts.dart';

/// Satu-satunya tempat wiring dependency fitur posts.
///
/// Toggle offline disuntikkan lewat notifier (deterministik untuk demo),
/// bukan di-check di domain, sehingga domain tetap bebas state UI.

/// Toggle simulasi offline yang deterministik, agar demo dan testing tidak
/// bergantung pada kondisi jaringan sungguhan.
class ForceOfflineNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void toggle() => state = !state;
}

final forceOfflineProvider = NotifierProvider<ForceOfflineNotifier, bool>(
  ForceOfflineNotifier.new,
);

final dioProvider = Provider<Dio>((ref) => createPostsClient());

/// Layer data: implementasi kontrak `PostRepository`.
final postRepositoryProvider = Provider<PostRepository>(
  (ref) => PostRepositoryImpl(
    openDb: openNotesDb,
    dio: ref.watch(dioProvider),
  ),
);

/// Layer domain: use case menerima abstraksi, bukan implementasi.
final refreshPostsProvider = Provider<RefreshPosts>(
  (ref) => RefreshPosts(ref.watch(postRepositoryProvider)),
);

/// Layer presentation: state untuk UI (alur cache-first).
class PostsCacheNotifier extends AsyncNotifier<List<Post>> {
  @override
  Future<List<Post>> build() => loadPostsCacheFirst();

  /// Kembalikan cache lokal seketika agar UI tidak blank saat offline, lalu
  /// refresh dari jaringan di background.
  Future<List<Post>> loadPostsCacheFirst() async {
    final cached = await ref.watch(postRepositoryProvider).getCachedPosts();
    if (cached.failure != null) {
      throw Exception(cached.failure!.message);
    }
    unawaited(refreshPostsInBackground());
    return cached.posts;
  }

  Future<void> refreshPostsInBackground() async {
    if (ref.read(forceOfflineProvider)) return;

    final result = await ref.read(refreshPostsProvider).call();
    if (result.failure != null) {
      // Offline/gagal: biarkan cache lama tetap tampil.
      return;
    }
    state = AsyncData(result.posts);
  }
}

final postsCacheProvider =
    AsyncNotifierProvider<PostsCacheNotifier, List<Post>>(
      PostsCacheNotifier.new,
      retry: (retryCount, error) => null,
    );
