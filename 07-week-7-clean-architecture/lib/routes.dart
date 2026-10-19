import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/format.dart';
import 'features/notes/presentation/pages/note_detail_page.dart';
import 'pages/home_page.dart';

/// Konstanta rute aplikasi.
class AppRoutes {
  const AppRoutes._();

  static const home = '/';
  static const noteDetail = '/note/:id';

  static String noteDetailPath(int id) => '/note/$id';
}

/// Router aplikasi (GoRouter) sebagai provider agar bisa di-override saat test.
final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    routes: [
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const HomePage(),
      ),
      GoRoute(
        path: AppRoutes.noteDetail,
        builder: (context, state) {
          final id = parseNoteId(state.pathParameters['id']);
          return NoteDetailPage(noteId: id ?? -1);
        },
      ),
    ],
  );
});
