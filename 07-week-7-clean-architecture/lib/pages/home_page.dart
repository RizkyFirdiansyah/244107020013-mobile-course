import 'package:flutter/material.dart';

import '../features/notes/presentation/pages/notes_page.dart';
import '../features/posts/presentation/pages/posts_page.dart';
import '../features/settings/presentation/pages/settings_page.dart';

/// Shell navigasi utama (bottom navigation).
///
/// Halaman fitur diimpor lewat file page-nya masing-masing; shell ini hanya
/// mengatur perpindahan tab.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _index = 0;

  static const _pages = <Widget>[PostsPage(), NotesPage(), SettingsPage()];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Offline-first')),
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (index) => setState(() => _index = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.article), label: 'Posts'),
          NavigationDestination(icon: Icon(Icons.note), label: 'Catatan'),
          NavigationDestination(icon: Icon(Icons.settings), label: 'Pengaturan'),
        ],
      ),
    );
  }
}
