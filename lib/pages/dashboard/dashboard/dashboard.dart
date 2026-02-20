import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:digimag/main.dart';
import 'package:digimag/pages/dashboard/dashboard/categories.dart';
import 'package:digimag/pages/dashboard/dashboard/home.dart';
import 'package:digimag/pages/dashboard/dashboard/search.dart';
import 'package:digimag/pages/dashboard/drawer/drawer.dart';
import 'package:digimag/utils/providers/bookmark_provider.dart';
import 'package:digimag/utils/providers/category_provider.dart';
import 'package:digimag/widgets/masthead.dart';
import 'package:digimag/widgets/themes.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key, this.initialPage = 0});

  final int initialPage;

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  late int _page = widget.initialPage;

  @override
  void initState() {
    super.initState();
    // The providers are created before sign-in, so load this reader's
    // sections and bookmarks once the dashboard opens.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<CategoryProvider>().load();
      context.read<BookmarkProvider>().loadBookmarks();
    });
  }

  @override
  Widget build(BuildContext context) {
    final themeModel = context.watch<ThemeModel>();
    final isDark = themeModel.isDark(context);
    final palette = NewsPalette.of(context);

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Masthead(size: 28),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: palette.rule),
        ),
        actions: [
          IconButton(
            tooltip: isDark ? 'Switch to light mode' : 'Switch to dark mode',
            onPressed: () => themeModel.toggleTheme(context),
            icon: Icon(
                isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
          ),
        ],
      ),
      drawer: const DrawerPage(),
      body: IndexedStack(
        index: _page,
        children: [
          HomePage(onBrowseSections: () => setState(() => _page = 2)),
          const SearchPage(),
          const CategoriesPage(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _page,
        onDestinationSelected: (index) => setState(() => _page = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.newspaper_outlined),
            selectedIcon: Icon(Icons.newspaper),
            label: 'Today',
          ),
          NavigationDestination(
            icon: Icon(Icons.search_outlined),
            selectedIcon: Icon(Icons.search),
            label: 'Search',
          ),
          NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view_rounded),
            label: 'Sections',
          ),
        ],
      ),
    );
  }
}
