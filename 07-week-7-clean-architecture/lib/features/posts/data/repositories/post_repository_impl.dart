import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:sqflite/sqflite.dart';

import '../../../../core/failures.dart';
import '../../domain/entities/post.dart';
import '../../domain/repositories/post_repository.dart';
import '../models/post_model.dart';

/// Implementasi kontrak [PostRepository] memakai Dio (jaringan) dan SQLite
/// (cache lokal).
///
/// Dio dan pembuka database disuntikkan lewat constructor agar mudah diganti
/// fake saat pengujian. Semua exception mentah (Dio/SQLite) dikonversi menjadi
/// [Failure] sebelum keluar dari layer ini.
class PostRepositoryImpl implements PostRepository {
  // Parameter bernama dipertahankan agar jelas di titik DI. Lint
  // `prefer_initializing_formals` tidak bisa diterapkan karena parameter
  // bernama tidak boleh diawali underscore.
  PostRepositoryImpl({
    required Future<Database> Function() openDb,
    required Dio dio,
    // ignore: prefer_initializing_formals
  }) : _openDb = openDb, _dio = dio;

  final Future<Database> Function() _openDb;
  final Dio _dio;

  @override
  Future<({List<Post> posts, Failure? failure})> getCachedPosts() async {
    try {
      final db = await _openDb();
      final rows = await db.query('cached_posts', orderBy: 'cached_at DESC');
      final posts = rows
          .map((row) {
            final payload = row['payload'] as String? ?? '{}';
            return PostModel.fromJson(
              jsonDecode(payload) as Map<String, dynamic>,
            ).toEntity();
          })
          .toList();
      return (posts: posts, failure: null);
    } catch (e) {
      return (
        posts: const <Post>[],
        failure: LocalFailure('Gagal membaca cache: $e'),
      );
    }
  }

  @override
  Future<({List<Post> posts, Failure? failure})> fetchRemotePosts() async {
    try {
      final response = await _dio.get<List>('/posts');
      final data = response.data ?? [];
      final posts = data
          .whereType<Map>()
          .map(
            (json) => PostModel.fromJson(
              Map<String, dynamic>.from(json),
            ).toEntity(),
          )
          .toList();
      return (posts: posts, failure: null);
    } on DioException catch (e) {
      return (
        posts: const <Post>[],
        failure: NetworkFailure('Gagal mengambil posts: ${e.message}'),
      );
    } catch (e) {
      return (
        posts: const <Post>[],
        failure: NetworkFailure('Gagal mengambil posts: $e'),
      );
    }
  }

  @override
  Future<({Failure? failure})> cachePosts(List<Post> posts) async {
    try {
      final db = await _openDb();
      final batch = db.batch();
      for (final post in posts) {
        final model = PostModel(
          userId: post.userId,
          id: post.id,
          title: post.title,
          body: post.body,
        );
        batch.insert(
          'cached_posts',
          {
            'id': model.id,
            'payload': jsonEncode(model.toJson()),
            'cached_at': DateTime.now().toIso8601String(),
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      await batch.commit(noResult: true);
      return (failure: null);
    } catch (e) {
      return (failure: LocalFailure('Gagal menulis cache: $e'));
    }
  }
}
